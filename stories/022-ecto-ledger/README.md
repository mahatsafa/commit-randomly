# EctoLedger: Victorian Seance Balance Sheet

Victorian mediums frequently falsified spirit manifestations, prompting psychical researchers to invent rigorous ectoplasmic double-entry bookkeeping. EctoLedger enforces strict conservation of mass between a medium's physical body weight, room humidity, and collected ectoplasmic residue. This command-line tool audits séance session logs to detect fraudulent spiritual manifestations using hydrostatic and spectral balance formulas.

**Language:** PHP

**Run:** php bin/ecto-ledger.php audit fixtures/sample_seance.json

## Progress log

- 2026-12-30 15:09 — feat: add core account and transaction models
- 2026-12-30 17:42 — feat: implement Ledger container for session transaction aggregation
- 2026-12-30 20:35 — feat: add ectoplasm mass conservation rules engine
- 2026-12-31 11:09 — feat: add HumidityDisplacementRule for ambient moisture mass tracking
- 2026-12-31 12:21 — feat: parse seance JSON into ledger transactions
- 2026-12-31 14:34 — feat: add ecto-ledger CLI fraud warning report
