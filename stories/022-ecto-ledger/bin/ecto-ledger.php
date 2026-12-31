#!/usr/bin/env php
<?php

if (PHP_SAPI !== 'cli') {
    fwrite(STDERR, "ecto-ledger.php must be run from the command line.\n");
    exit(2);
}

require dirname(__DIR__) . '/src/autoload.php';

use EctoLedger\EctoplasmMassRule;
use EctoLedger\HumidityDisplacementRule;
use EctoLedger\Reporter;
use EctoLedger\SeanceLogParser;

/**
 * @param array<int, string> $args
 */
function ectoUsage(array $args): void
{
    $script = $args[0] ?? 'bin/ecto-ledger.php';
    $text = <<<TXT
Usage: php {$script} [--tolerance=N] [--yield-ratio=N] [--humidity-ratio=N] <seance.json>

Parse a séance JSON log and print a fraud warning report.
  --tolerance=N        Gram margin for both conservation rules (default 0.05).
  --yield-ratio=N      Max ectoplasm mass per gram of medium loss (default 1).
  --humidity-ratio=N   Max share of ectoplasm explained by humidity (default 0.4).

Exit 0 when every rule passes, 1 on a fraud warning, 2 on usage or parse errors.

TXT;
    fwrite(STDOUT, $text);
}

function ectoOptionNumber(string $raw, string $name): float
{
    if (!is_numeric($raw)) {
        fwrite(STDERR, "{$name} must be a finite number greater than or equal to zero.\n");
        exit(2);
    }

    $value = (float) $raw;
    if (!is_finite($value) || $value < 0) {
        fwrite(STDERR, "{$name} must be a finite number greater than or equal to zero.\n");
        exit(2);
    }

    return $value;
}

$args = $argv ?? [];
$tolerance = 0.05;
$yieldRatio = 1.0;
$humidityRatio = 0.4;
$path = null;

foreach (array_slice($args, 1) as $arg) {
    if ($arg === '--help' || $arg === '-h') {
        ectoUsage($args);
        exit(0);
    }

    if (str_starts_with($arg, '--tolerance=')) {
        $tolerance = ectoOptionNumber(substr($arg, strlen('--tolerance=')), '--tolerance');
        continue;
    }

    if (str_starts_with($arg, '--yield-ratio=')) {
        $yieldRatio = ectoOptionNumber(substr($arg, strlen('--yield-ratio=')), '--yield-ratio');
        continue;
    }

    if (str_starts_with($arg, '--humidity-ratio=')) {
        $humidityRatio = ectoOptionNumber(substr($arg, strlen('--humidity-ratio=')), '--humidity-ratio');
        continue;
    }

    if (str_starts_with($arg, '-')) {
        fwrite(STDERR, "Unknown option: {$arg}\n");
        ectoUsage($args);
        exit(2);
    }

    if ($path !== null) {
        fwrite(STDERR, "Unexpected extra argument: {$arg}\n");
        ectoUsage($args);
        exit(2);
    }

    $path = $arg;
}

if ($path === null) {
    fwrite(STDERR, "Missing séance log path.\n");
    ectoUsage($args);
    exit(2);
}

$parser = new SeanceLogParser();
try {
    $ledger = $parser->parseFile($path);
} catch (\InvalidArgumentException | \RuntimeException $e) {
    fwrite(STDERR, $e->getMessage() . "\n");
    exit(2);
}

$reporter = new Reporter([
    new EctoplasmMassRule($tolerance, $yieldRatio),
    new HumidityDisplacementRule($tolerance, $humidityRatio),
]);

$clear = $reporter->printReport($ledger);
exit($clear ? 0 : 1);
