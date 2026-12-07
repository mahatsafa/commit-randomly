# ANSI Animation RLE Streamer

Standard run-length encoding performs poorly on terminal graphics because ANSI escape codes break repeating character runs. This project implements a lightweight x86-64 NASM tool that parses terminal frame dumps, isolates ANSI SGR commands, compresses printable character runs into custom packed bytes, and streams playback directly via Linux system calls.

**Language:** x86-64 Assembly (NASM)

**Run:** make && ./ansi-rle -c < input.ans > output.arz && ./ansi-rle -d < output.arz

## Progress log

- 2026-12-05 22:55 — feat: initialize assembly entry point and buffer streamer
- 2026-12-06 08:03 — feat: add core RLE byte repetition scan loop in encoder.asm
- 2026-12-06 08:10 — feat: add ARZ header output and output buffer size checks
- 2026-12-06 10:08 — feat: add ANSI escape sequence matcher and passthrough logic
- 2026-12-06 22:38 — fix: correct ANSI header and payload buffer offsets in encoder
- 2026-12-07 11:13 — feat: implement streaming ARZ decoder with ANSI passthrough (syscalls)
- 2026-12-07 11:53 — feat: implement frame delimiter handling and nanosleep in decoder
- 2026-12-07 17:58 — feat: add telemetry module and stream compression diagnostics
