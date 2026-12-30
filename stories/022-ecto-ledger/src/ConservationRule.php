<?php

namespace EctoLedger;

interface ConservationRule
{
    public function getName(): string;

    public function evaluate(Ledger $ledger): RuleResult;
}
