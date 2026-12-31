<?php

namespace EctoLedger;

class HumidityDisplacementRule implements ConservationRule
{
    // Allowed error margin in grams when matching mass transfers
    private float $toleranceGrams;
    // Max fraction of ectoplasm mass that may be explained by humidity
    private float $maxHumidityContributionRatio;

    public function __construct(
        float $toleranceGrams = 0.05,
        float $maxHumidityContributionRatio = 0.4 // e.g. up to 40% of ectoplasm yield
    ) {
        $this->toleranceGrams = $toleranceGrams;
        $this->maxHumidityContributionRatio = $maxHumidityContributionRatio;
    }

    public function getName(): string
    {
        return 'Ambient Humidity Displacement Rule';
    }

    public function evaluate(Ledger $ledger): RuleResult
    {
        $mediumLoss = abs($ledger->getTotalBalanceByType(AccountType::PHYSICAL_MEDIUM));
        $humidityLoss = abs($ledger->getTotalBalanceByType(AccountType::AMBIENT_HUMIDITY));
        $ectoplasmGain = abs($ledger->getTotalBalanceByType(AccountType::ECTOPLASM_RESIDUE));

        $violations = [];

        // Ectoplasm cannot be explained by medium+humidity without exceeding ratio
        $humidityCap = $ectoplasmGain * $this->maxHumidityContributionRatio;

        if ($humidityLoss > $humidityCap + $this->toleranceGrams) {
            $violations[] = sprintf(
                'More ambient humidity displaced (%.2fg) than allowed (%.2fg) to explain ectoplasm (%.2fg). Possible external vapor source or hidden apparatus.',
                $humidityLoss,
                $humidityCap,
                $ectoplasmGain
            );
        }

        // If ectoplasm gain exceeds what can be explained by both, that's a problem too
        $theoreticalYield = $mediumLoss + min($humidityLoss, $humidityCap);

        if ($ectoplasmGain > $theoreticalYield + $this->toleranceGrams) {
            $violations[] = sprintf(
                'Ectoplasm mass generated (%.2fg) exceeds loss from medium plus allowable humidity (%.2fg + %.2fg). Fraud strongly indicated.',
                $ectoplasmGain,
                $mediumLoss,
                min($humidityLoss, $humidityCap)
            );
        }

        return new RuleResult(
            $this->getName(),
            count($violations) === 0,
            $violations
        );
    }
}
