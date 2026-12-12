# Orbital Teletext Market Feed

In 1984, a fictional Low Earth Orbit habitat broadcasted its commodity prices over a Videotex teletext stream. This learning journal explores low-level PHP binary manipulation, custom ANSI mosaic rendering, bitwise operations, and Hamming error correction by building a terminal emulator for orbital financial teletext pages.

**Language:** PHP

**Run:** php src/main.php

## Progress log

- 2026-12-11 16:32 — feat: add 7-bit parity check and attribute byte parser
- 2026-12-11 22:09 — feat: implement 40x24 teletext mosaic renderer with ANSI block graphics
- 2026-12-12 08:10 — feat: add TeletextPacketParser to unpack teletext binary page packets
- 2026-12-12 09:20 — feat: add teletext page carousel worker for auto-cycling pages 100-105
- 2026-12-12 09:25 — feat: add interactive CLI page selection in teletext terminal
- 2026-12-12 10:50 — feat: add Hamming(8,4) ECC and orbital noise for teletext page headers
