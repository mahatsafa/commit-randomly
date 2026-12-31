<?php

namespace EctoLedger;

/**
 * Converts a historical JSON séance recording into ledger accounts and transactions.
 *
 * Both conservation rules read abs() of each account-type total. They fail only
 * when ectoplasm outruns physical-medium loss, or when displaced humidity outruns
 * its allowed share of that ectoplasm. opening_grams is included in the total,
 * so it must be a prior transfer delta (normally 0), not a sitter's standing weight.
 * A 60kg physical opening inflates medium loss and lets surplus residue pass;
 * it does not flag an honest sitting.
 *
 * Document shape:
 * {
 *   "session_id": "optional string",
 *   "medium_name": "optional string",
 *   "location": "optional string",
 *   "accounts": [
 *     {"id": "medium-1", "name": "Medium body", "type": "physical_medium", "opening_grams": 0}
 *   ],
 *   "transactions": [
 *     {
 *       "id": "tx-1",
 *       "timestamp": "1894-07-12T21:40:00+00:00",
 *       "description": "optional",
 *       "entries": [
 *         {"account_id": "medium-1", "side": "debit", "amount_grams": 11.5}
 *       ]
 *     }
 *   ]
 * }
 *
 * session_id, medium_name, and location are type-checked only. Ledger has no header slot yet.
 * "events" may replace "transactions", not accompany it.
 * Account type is physical_medium, ectoplasm_residue, or ambient_humidity.
 * side is debit or credit; the key "type" is accepted as an alias.
 * Recommended posting: debit physical mass loss, credit ectoplasm generated,
 * debit ambient humidity displaced.
 */
class SeanceLogParser
{
    public function parse(string $json): Ledger
    {
        return $this->buildLedger($this->decode($json));
    }

    public function parseFile(string $path): Ledger
    {
        if (!is_file($path) || !is_readable($path)) {
            throw new \InvalidArgumentException("Séance log is not a readable file: {$path}");
        }

        $json = file_get_contents($path);
        if ($json === false) {
            throw new \RuntimeException("Failed to read séance log: {$path}");
        }

        return $this->parse($json);
    }

    /**
     * @return array<string, mixed>
     */
    private function decode(string $json): array
    {
        try {
            $data = json_decode($json, true, 512, JSON_THROW_ON_ERROR);
        } catch (\JsonException $e) {
            throw new \InvalidArgumentException(
                'Séance log is not valid JSON: ' . $e->getMessage(),
                0,
                $e
            );
        }

        if (!is_array($data) || array_is_list($data)) {
            throw new \InvalidArgumentException('Séance log must be a JSON object.');
        }

        return $data;
    }

    /**
     * @param array<string, mixed> $data
     */
    private function buildLedger(array $data): Ledger
    {
        foreach (['session_id', 'medium_name', 'location'] as $key) {
            if (array_key_exists($key, $data) && $data[$key] !== null && !is_string($data[$key])) {
                throw new \InvalidArgumentException("{$key} must be a string when present.");
            }
        }

        $accounts = $this->readAccounts($data);
        $transactions = $this->readTransactions($data, $accounts);

        $ledger = new Ledger();
        foreach ($accounts as $account) {
            $ledger->addAccount($account);
        }

        foreach ($transactions as $spec) {
            $tx = new Transaction($spec['id'], $spec['timestamp'], $spec['description']);
            foreach ($spec['entries'] as $entry) {
                $account = $ledger->getAccount($entry['account_id']);
                if ($account === null) {
                    throw new \InvalidArgumentException(
                        "Transaction {$spec['id']} references unknown account {$entry['account_id']}."
                    );
                }
                if ($entry['side'] === 'debit') {
                    $tx->addDebit($account, $entry['amount_grams']);
                } else {
                    $tx->addCredit($account, $entry['amount_grams']);
                }
            }
            $ledger->recordTransaction($tx);
        }

        return $ledger;
    }

    /**
     * @param array<string, mixed> $data
     * @return array<string, Account>
     */
    private function readAccounts(array $data): array
    {
        if (!array_key_exists('accounts', $data)) {
            throw new \InvalidArgumentException('Séance log is missing "accounts".');
        }

        $rows = $this->requireList($data['accounts'], 'accounts');
        if ($rows === []) {
            throw new \InvalidArgumentException('Séance log must include at least one account.');
        }

        $accounts = [];
        foreach ($rows as $index => $raw) {
            $path = "accounts[{$index}]";
            $raw = $this->requireObject($raw, $path);

            $id = $this->requireString($raw['id'] ?? null, "{$path}.id");
            if (isset($accounts[$id])) {
                throw new \InvalidArgumentException("Duplicate account id: {$id}");
            }

            $name = $this->requireString($raw['name'] ?? null, "{$path}.name");
            $typeRaw = $this->requireString($raw['type'] ?? null, "{$path}.type");
            $type = AccountType::tryFrom($typeRaw);
            if ($type === null) {
                throw new \InvalidArgumentException(
                    "{$path}.type must be physical_medium, ectoplasm_residue, or ambient_humidity."
                );
            }

            if (!array_key_exists('opening_grams', $raw)) {
                $opening = 0.0;
            } else {
                $opening = $this->requireFiniteNumber($raw['opening_grams'], "{$path}.opening_grams");
            }

            $accounts[$id] = new Account($id, $name, $type, $opening);
        }

        return $accounts;
    }

    /**
     * @param array<string, mixed> $data
     * @param array<string, Account> $accounts
     * @return array<int, array{id: string, timestamp: \DateTimeImmutable, description: string, entries: array<int, array{account_id: string, side: string, amount_grams: float}>}>
     */
    private function readTransactions(array $data, array $accounts): array
    {
        $hasTransactions = array_key_exists('transactions', $data);
        $hasEvents = array_key_exists('events', $data);
        if ($hasTransactions && $hasEvents) {
            throw new \InvalidArgumentException('Séance log must not include both "transactions" and "events".');
        }
        if (!$hasTransactions && !$hasEvents) {
            throw new \InvalidArgumentException('Séance log is missing "transactions".');
        }

        $label = $hasTransactions ? 'transactions' : 'events';
        $rows = $this->requireList($data[$label], $label);

        $transactions = [];
        $seenIds = [];
        foreach ($rows as $index => $raw) {
            $path = "{$label}[{$index}]";
            $raw = $this->requireObject($raw, $path);

            $id = $this->requireString($raw['id'] ?? null, "{$path}.id");
            if (isset($seenIds[$id])) {
                throw new \InvalidArgumentException("Duplicate transaction id: {$id}");
            }
            $seenIds[$id] = true;

            $timestampRaw = $this->requireString($raw['timestamp'] ?? null, "{$path}.timestamp");
            try {
                $timestamp = new \DateTimeImmutable($timestampRaw);
            } catch (\Exception $e) {
                throw new \InvalidArgumentException(
                    "{$path}.timestamp is not a valid date: {$timestampRaw}",
                    0,
                    $e
                );
            }

            if (!array_key_exists('description', $raw)) {
                $description = '';
            } elseif (!is_string($raw['description'])) {
                throw new \InvalidArgumentException("{$path}.description must be a string.");
            } else {
                $description = $raw['description'];
            }

            if (!array_key_exists('entries', $raw)) {
                throw new \InvalidArgumentException("{$path} is missing \"entries\".");
            }
            $entryRows = $this->requireList($raw['entries'], "{$path}.entries");
            if ($entryRows === []) {
                throw new \InvalidArgumentException("{$path}.entries must contain at least one posting.");
            }

            $entries = [];
            foreach ($entryRows as $entryIndex => $entryRaw) {
                $entryPath = "{$path}.entries[{$entryIndex}]";
                $entryRaw = $this->requireObject($entryRaw, $entryPath);

                $accountId = $this->requireString($entryRaw['account_id'] ?? null, "{$entryPath}.account_id");
                if (!isset($accounts[$accountId])) {
                    throw new \InvalidArgumentException(
                        "{$entryPath}.account_id does not match an account: {$accountId}"
                    );
                }

                if (array_key_exists('side', $entryRaw)) {
                    $sideRaw = $entryRaw['side'];
                } elseif (array_key_exists('type', $entryRaw)) {
                    $sideRaw = $entryRaw['type'];
                } else {
                    throw new \InvalidArgumentException("{$entryPath} is missing \"side\".");
                }
                if (!is_string($sideRaw)) {
                    throw new \InvalidArgumentException("{$entryPath}.side must be debit or credit.");
                }
                $side = strtolower($sideRaw);
                if ($side !== 'debit' && $side !== 'credit') {
                    throw new \InvalidArgumentException("{$entryPath}.side must be debit or credit.");
                }

                if (!array_key_exists('amount_grams', $entryRaw)) {
                    throw new \InvalidArgumentException("{$entryPath} is missing \"amount_grams\".");
                }
                $amount = $this->requireFiniteNumber($entryRaw['amount_grams'], "{$entryPath}.amount_grams");
                if ($amount <= 0) {
                    throw new \InvalidArgumentException("{$entryPath}.amount_grams must be greater than zero.");
                }

                $entries[] = [
                    'account_id' => $accountId,
                    'side' => $side,
                    'amount_grams' => $amount,
                ];
            }

            $transactions[] = [
                'id' => $id,
                'timestamp' => $timestamp,
                'description' => $description,
                'entries' => $entries,
            ];
        }

        return $transactions;
    }

    /**
     * @return array<int, mixed>
     */
    private function requireList(mixed $value, string $path): array
    {
        if (!is_array($value) || !array_is_list($value)) {
            throw new \InvalidArgumentException("{$path} must be a JSON array.");
        }

        return $value;
    }

    /**
     * @return array<string, mixed>
     */
    private function requireObject(mixed $value, string $path): array
    {
        if (!is_array($value) || array_is_list($value)) {
            throw new \InvalidArgumentException("{$path} must be a JSON object.");
        }

        return $value;
    }

    private function requireString(mixed $value, string $path): string
    {
        if (!is_string($value) || trim($value) === '') {
            throw new \InvalidArgumentException("{$path} must be a non-empty string.");
        }

        return $value;
    }

    private function requireFiniteNumber(mixed $value, string $path): float
    {
        if (is_string($value) && is_numeric($value)) {
            $value = 0 + $value;
        }
        if (is_int($value)) {
            $value = (float) $value;
        }
        if (!is_float($value) || !is_finite($value)) {
            throw new \InvalidArgumentException("{$path} must be a finite number.");
        }

        return $value;
    }
}
