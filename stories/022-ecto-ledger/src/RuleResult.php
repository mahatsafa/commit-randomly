<?php

namespace EctoLedger;

class RuleResult
{
    /**
     * @param array<int, string> $violations
     */
    public function __construct(
        private string $ruleName,
        private bool $passed,
        private array $violations = []
    ) {}

    public function getRuleName(): string
    {
        return $this->ruleName;
    }

    public function isPassed(): bool
    {
        return $this->passed;
    }

    /**
     * @return array<int, string>
     */
    public function getViolations(): array
    {
        return $this->violations;
    }
}
