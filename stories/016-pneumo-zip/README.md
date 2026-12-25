# PneumoZip: Clojure Zipper Learning Journal for Pneumatic Tube Dispatch

Engineers at the Grand Central Pneumatic Transit Depot rely on a terminal interface to audit and refactor aging copper tube networks. This learning journal explores functional tree manipulation using clojure.zip by building a command-line inspector for tube network topographies, air-pressure balancing, and canister routing.

**Language:** Clojure

**Run:** clj -M:run --file samples/central.edn --inspect 'Junction-B'

## Progress log

- 2026-12-23 22:26 — feat: implement custom tube network zipper and navigation tests
- 2026-12-24 10:15 — feat: add junction query and traversal for isolated stations
- 2026-12-24 14:46 — feat: accumulate pressure loss along zipper paths
- 2026-12-24 17:02 — feat: add subtree mutation and node re-routing functions
- 2026-12-25 08:34 — feat: add automatic pressure balancing with booster insertion
- 2026-12-25 09:57 — feat: add CLI option parsing for EDN network and output flags
- 2026-12-25 10:45 — fix: require clojure.string for --trace parsing in CLI
- 2026-12-25 11:35 — feat: add CLI diff patch generator for structural tube network changes
