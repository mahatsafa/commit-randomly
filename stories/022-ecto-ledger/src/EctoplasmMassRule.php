<?php

namespace EctoLedger;

class EctoplasmMassRule implements ConservationRule
{
    public function __construct(
        private float $toleranceGrams = 0.05,
        private float $maxEctoplasmYieldRatio = 1.0
    ) {}

    public function getName(): string
    {
        return 'Ectoplasm Mass Conservation Rule';
    }

    public function evaluate(Ledger $ledger): RuleResult
    {
        $mediumLoss = abs($ledger->getTotalBalanceByType(AccountType::PHYSICAL_MEDIUM));
        $ectoplasmGain = abs($ledger->getTotalBalanceByType(AccountType::ECTOPLASM_RESIDUE));

        $violations = [];

        if ($ectoplasmGain > ($mediumLoss * $this->maxEctoplasmYieldRatio) + $this->toleranceGrams) {
            $violations[] = sprintf(
                'Ectoplasm mass generated (%.2fg) exceeds physical medium mass loss (%.2fg) beyond tolerance (%.2fg). Potential materialization fraud detected.',
                $ectoplasmGain,
                $mediumLoss,
                $this->toleranceGrams
            );
        }

        return new RuleResult(
            $this->getName(),
            count($violations) === 0,
            $violations
        );
    }
}
