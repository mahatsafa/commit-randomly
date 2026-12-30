<?php

namespace EctoLedger;

class Ledger
{
    /** @var array<string, Account> */
    private array $accounts = [];

    /** @var array<int, Transaction> */
    private array $transactions = [];

    public function addAccount(Account $account): void
    {
        $this->accounts[$account->getId()] = $account;
    }

    public function getAccount(string $id): ?Account
    {
        return $this->accounts[$id] ?? null;
    }

    /**
     * @return array<string, Account>
     */
    public function getAccounts(): array
    {
        return $this->accounts;
    }

    public function recordTransaction(Transaction $transaction): void
    {
        $this->transactions[] = $transaction;
    }

    /**
     * @return array<int, Transaction>
     */
    public function getTransactions(): array
    {
        return $this->transactions;
    }

    public function getTotalBalanceByType(AccountType $type): float
    {
        $total = 0.0;
        foreach ($this->accounts as $account) {
            if ($account->getType() === $type) {
                $total += $account->getBalanceGrams();
            }
        }
        return $total;
    }

    public function getNetImbalanceGrams(): float
    {
        $totalDebits = 0.0;
        $totalCredits = 0.0;
        foreach ($this->transactions as $tx) {
            $totalDebits += $tx->getTotalDebits();
            $totalCredits += $tx->getTotalCredits();
        }
        return $totalDebits - $totalCredits;
    }
}
