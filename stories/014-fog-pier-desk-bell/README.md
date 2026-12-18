# Fog Pier Desk Bell

On a made-up fog pier, the night clerk used to keep six buoy flash codes in a pencil tin. This repo is that tin as a tiny Verilog desk: a serial-shaped command line you drive in simulation, and a flash-word engine that answers with timed on/off marks for invented buoys. It is a practice design for Icarus Verilog, not a real aid to navigation.

**Language:** Verilog

**Run:** iverilog -g2012 -o desk src/*.v tb/cli_tb.v && vvp desk cmds.txt

## Progress log

- 2026-12-17 18:33 — feat: add 8N1 UART receiver with one-byte bench
- 2026-12-17 20:23 — feat: latch incoming bytes into line buffer on CR
- 2026-12-18 08:05 — feat: split input line into verb and argument fields, wire testbench
- 2026-12-18 10:56 — feat: decode HELP, FLASH, LIST verbs and flag bad verb in verb_decoder
- 2026-12-18 12:14 — feat: add small ROM for six invented buoy flash codes and names
- 2026-12-18 13:50 — feat: add flash sequencer to emit on/off marks for buoy flash strings
- 2026-12-18 14:47 — feat: add tick divider for proportional mark timing in flash_word_engine
- 2026-12-18 17:40 — feat: add flash_word_lookup: accept buoy name, emit flash or miss pulse
