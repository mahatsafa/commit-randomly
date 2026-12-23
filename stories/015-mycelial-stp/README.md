# Mycelial STP: Spanning Tree Protocol for Fungal Networks

A subterranean fungal network simulator built in Zig to explore the IEEE 802.1D Spanning Tree Protocol. Spore nodes pass synthetic Bridge Protocol Data Units (BPDUs) through hyphae links to discover the network topology, elect root nodes, and block redundant loops to prevent nutrient broadcast storms.

**Language:** Zig

**Run:** zig build run

## Progress log

- 2026-12-19 22:31 — fix: prevent integer overflow panic during CRC8 bit shifts
- 2026-12-20 12:18 — feat: implement BPDU frame serialization and deserialization
- 2026-12-20 16:40 — feat: implement in-memory HyphaChannel for delayed frame transport
- 2026-12-21 21:39 — feat: implement root bridge election logic for fungal STP nodes
- 2026-12-22 13:02 — feat: implement STP port state machine with timers and transitions
- 2026-12-22 20:34 — feat: detect link break and propagate Topology Change Notification BPDU
- 2026-12-23 14:07 — feat: nutrient flood router demo for broadcast storm with/without STP
- 2026-12-23 19:53 — feat: add static ASCII visualizer for 6-node mesh topology
