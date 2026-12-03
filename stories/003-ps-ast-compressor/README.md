# PowerShell AST Dictionary Compressor

Standard byte-level compression algorithms ignore script structure and syntax patterns. This experiment leverages the PowerShell Abstract Syntax Tree (AST) to analyze script structures and build dynamic token dictionaries. The result is a compact byte payload attached to a self-extracting inline script block bootstrap.

**Language:** PowerShell

**Run:** powershell.exe -ExecutionPolicy Bypass -File .\Invoke-AstCompressor.ps1 -InputScript .\Examples\Demo.ps1

## Progress log

- 2026-12-02 18:19 — feat: add AST tokenization and dictionary generation logic
- 2026-12-02 22:04 — feat: implement AST token dictionary encoding and decoding core logic
- 2026-12-03 12:15 — feat: add self-extracting launcher and demo with inline bootstrap
