<?php

namespace EctoLedger;

class Reporter
{
    /** @var array<int, ConservationRule> */
    private array $rules;

    /**
     * @param array<int, ConservationRule> $rules
     */
    public function __construct(array $rules)
    {
        $this->rules = $rules;
    }

    /**
     * @return array<int, RuleResult>
     */
    public function audit(Ledger $ledger): array
    {
        $results = [];
        foreach ($this->rules as $rule) {
            $results[] = $rule->evaluate($ledger);
        }
        return $results;
    }

    /**
     * Print account deltas and a fraud warning when any rule fails.
     * Returns true only when every rule passed.
     */
    public function printReport(Ledger $ledger): bool
    {
        $results = $this->audit($ledger);

        echo "EctoLedger séance audit\n";
        echo "Accounts:\n";
        foreach ($ledger->getAccounts() as $account) {
            echo sprintf(
                "  %s  %s  %s  %.4fg\n",
                $account->getId(),
                $account->getType()->value,
                $account->getName(),
                $account->getBalanceGrams()
            );
        }

        echo sprintf(
            "Totals: physical_medium %.4fg, ectoplasm_residue %.4fg, ambient_humidity %.4fg\n",
            $ledger->getTotalBalanceByType(AccountType::PHYSICAL_MEDIUM),
            $ledger->getTotalBalanceByType(AccountType::ECTOPLASM_RESIDUE),
            $ledger->getTotalBalanceByType(AccountType::AMBIENT_HUMIDITY)
        );
        echo sprintf(
            "Net imbalance (debits - credits): %.4fg\n",
            $ledger->getNetImbalanceGrams()
        );

        $fraud = false;
        foreach ($results as $result) {
            echo "Rule: " . $result->getRuleName() . "\n";
            if ($result->isPassed()) {
                echo "  Passed.\n";
                continue;
            }

            $fraud = true;
            echo "  FRAUD WARNING\n";
            foreach ($result->getViolations() as $violation) {
                echo "  Violation: {$violation}\n";
            }
        }

        if ($fraud) {
            echo "Verdict: FRAUD WARNING — mass conservation failed for this sitting.\n";
            return false;
        }

        echo "Verdict: clear — no fraudulent manifestation detected.\n";
        return true;
    }
}
