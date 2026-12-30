# Babel Ping: Polyglot Packet Playground in Prolog

Prolog is challenged to model 'pings' exchanged between computers that each speak a different protocol dialect. Rather than actual network traffic, each 'packet' is a term translated and understood differently by endpoints, surfacing how miscommunications can emerge and resolve in a simulated multilingual network lab.

**Language:** Prolog

**Run:** swipl -q -s babel_ping.pl -g main -t halt

## Progress log

- 2026-12-29 13:27 — feat: model network nodes and polyglot packet terms
- 2026-12-29 22:44 — feat: add dialect translation rules for packet payloads
- 2026-12-30 08:23 — feat: simulate dialogue with translation logs and dropped packets
- 2026-12-30 10:50 — feat: add mediation via linguist node for indirect packet delivery
- 2026-12-30 14:35 — feat: add diagnostics for communication results and delivery paths
