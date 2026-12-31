<?php

namespace EctoLedger;

class Reporter
{
    /** @var array<int, ConservationRule> */
    private array $rules;

    public function __construct(array $rules)
    {
        $this->rules = $rules;
    }

    public function audit(Ledger $ledger): array
    {
        $results = [];
        foreach ($this->rules as $rule) {
            $results[] = $rule->evaluate($ledger);
        }
        return $results;
    }

    public function printReport(Ledger $ledger): void
    {
        $results = $this->audit($ledger);
        foreach ($results as $result) {
            echo "Rule: " . $result->getRuleName() . "\n";
            if ($result->isPassed()) {
                echo "  Passed.\n";
            } else {
                foreach ($result->getViolations() as $v) {
                    echo "  Violation: $v\n";
                }
            }
        }
    }
}
