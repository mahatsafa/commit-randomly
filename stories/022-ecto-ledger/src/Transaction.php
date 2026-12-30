<?php

namespace EctoLedger;

class Transaction
{
    /** @var array<int, array{account: Account, type: string, amountGrams: float}> */
    private array $entries = [];

    public function __construct(
        private string $id,
        private \DateTimeImmutable $timestamp,
        private string $description
    ) {}

    public function getId(): string
    {
        return $this->id;
    }

    public function getTimestamp(): \DateTimeImmutable
    {
        return $this->timestamp;
    }

    public function getDescription(): string
    {
        return $this->description;
    }

    public function addDebit(Account $account, float $amountGrams): self
    {
        $this->entries[] = [
            'account' => $account,
            'type' => 'debit',
            'amountGrams' => $amountGrams,
        ];
        $account->debit($amountGrams);
        return $this;
    }

    public function addCredit(Account $account, float $amountGrams): self
    {
        $this->entries[] = [
            'account' => $account,
            'type' => 'credit',
            'amountGrams' => $amountGrams,
        ];
        $account->credit($amountGrams);
        return $this;
    }

    /**
     * @return array<int, array{account: Account, type: string, amountGrams: float}>
     */
    public function getEntries(): array
    {
        return $this->entries;
    }

    public function getTotalDebits(): float
    {
        $total = 0.0;
        foreach ($this->entries as $entry) {
            if ($entry['type'] === 'debit') {
                $total += $entry['amountGrams'];
            }
        }
        return $total;
    }

    public function getTotalCredits(): float
    {
        $total = 0.0;
        foreach ($this->entries as $entry) {
            if ($entry['type'] === 'credit') {
                $total += $entry['amountGrams'];
            }
        }
        return $total;
    }

    public function isBalanced(): bool
    {
        return abs($this->getTotalDebits() - $this->getTotalCredits()) < 0.0001;
    }
}
