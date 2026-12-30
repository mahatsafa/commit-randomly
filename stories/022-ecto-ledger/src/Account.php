<?php

namespace EctoLedger;

enum AccountType: string
{
    case PHYSICAL_MEDIUM = 'physical_medium';
    case ECTOPLASM_RESIDUE = 'ectoplasm_residue';
    case AMBIENT_HUMIDITY = 'ambient_humidity';
}

class Account
{
    public function __construct(
        private string $id,
        private string $name,
        private AccountType $type,
        private float $balanceGrams = 0.0
    ) {}

    public function getId(): string
    {
        return $this->id;
    }

    public function getName(): string
    {
        return $this->name;
    }

    public function getType(): AccountType
    {
        return $this->type;
    }

    public function getBalanceGrams(): float
    {
        return $this->balanceGrams;
    }

    public function debit(float $amountGrams): void
    {
        $this->balanceGrams += $amountGrams;
    }

    public function credit(float $amountGrams): void
    {
        $this->balanceGrams -= $amountGrams;
    }
}
