<?php

require __DIR__ . '/../src/autoload.php';

use EctoLedger\AccountType;
use EctoLedger\EctoplasmMassRule;
use EctoLedger\HumidityDisplacementRule;
use EctoLedger\SeanceLogParser;

function fail(string $message): void
{
    fwrite(STDERR, $message . "\n");
    exit(1);
}

function assertClose(float $actual, float $expected, string $label): void
{
    if (abs($actual - $expected) > 0.0001) {
        fail("{$label}: expected {$expected}, got {$actual}");
    }
}

$parser = new SeanceLogParser();
$ledger = $parser->parseFile(__DIR__ . '/../fixtures/sample-seance.json');

assertClose($ledger->getTotalBalanceByType(AccountType::PHYSICAL_MEDIUM), 11.5, 'sample medium delta');
assertClose($ledger->getTotalBalanceByType(AccountType::ECTOPLASM_RESIDUE), -11.5, 'sample ectoplasm delta');
assertClose($ledger->getTotalBalanceByType(AccountType::AMBIENT_HUMIDITY), 0.0, 'sample humidity delta');

if (count($ledger->getTransactions()) !== 2) {
    fail('sample sitting should post two transactions');
}

$rules = [new EctoplasmMassRule(), new HumidityDisplacementRule()];
foreach ($rules as $rule) {
    $result = $rule->evaluate($ledger);
    if (!$result->isPassed()) {
        fail($result->getRuleName() . ' failed on the matched sample: ' . implode('; ', $result->getViolations()));
    }
}

$heavyJson = <<<'JSON'
{
  "accounts": [
    {"id": "medium-vane", "name": "Isolde Vane (body)", "type": "physical_medium", "opening_grams": 62000},
    {"id": "residue-cabinet", "name": "Cabinet residue tray", "type": "ectoplasm_residue", "opening_grams": 0},
    {"id": "room-humidity", "name": "Parlour ambient moisture", "type": "ambient_humidity", "opening_grams": 0}
  ],
  "transactions": [
    {
      "id": "tx-weight",
      "timestamp": "1894-07-12T21:40:00+00:00",
      "description": "Same 11.5g transfer posted on top of standing weight",
      "entries": [
        {"account_id": "medium-vane", "side": "debit", "amount_grams": 11.5},
        {"account_id": "residue-cabinet", "side": "credit", "amount_grams": 11.5}
      ]
    }
  ]
}
JSON;

$heavy = $parser->parse($heavyJson);
$heavyMedium = $heavy->getTotalBalanceByType(AccountType::PHYSICAL_MEDIUM);
if ($heavyMedium < 60000) {
    fail("standing weight was not kept on the physical account: {$heavyMedium}");
}

foreach ($rules as $rule) {
    $result = $rule->evaluate($heavy);
    if (!$result->isPassed()) {
        fail($result->getRuleName() . ' flagged an honest sitting that also carried standing weight: ' . implode('; ', $result->getViolations()));
    }
}

echo "Sample séance parsed; matched transfer passed both rules, and a 62000g physical opening did not flag it.\n";
