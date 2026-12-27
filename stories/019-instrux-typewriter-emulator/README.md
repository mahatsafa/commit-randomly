# Instrux Typewriter: Nim Virtual Handwriting Emulator

Explore building an emulator for an imaginary 'Instrux' typewriter, a quirky 80s device invented for teaching calligraphy with typed commands. Each command yields stylized virtual handwriting output as ASCII art, including surprises like simulating jammed keys and special ink patterns. This project gently guides you through emulation, command parsing, quirky output, and more.

**Language:** Nim

**Run:** nimble c -r instrux_typewriter.nim

## Progress log

- 2026-12-27 13:19 — feat: implement basic Instrux emulator loop and command parsing
- 2026-12-27 14:57 — feat: add 'printwavy' command with ASCII wavy text output
- 2026-12-27 15:07 — feat: simulate key jams and unjam command
- 2026-12-27 15:29 — feat: add inky-smear command for smudged typewriter output
- 2026-12-27 18:09 — feat: support combinatorial modifiers for print commands
- 2026-12-27 22:56 — feat: add hidden 'GHOST' mode for cryptic handwriting
