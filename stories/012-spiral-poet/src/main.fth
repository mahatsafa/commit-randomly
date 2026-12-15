\ Main entry point for Spiral Poet

include src/grid.fth
include src/spiral.fth

\ Parse the first command-line argument as the symbol set index.
: get-symbol-set-arg ( -- n|0 )
  argc @ 2 < if 0 exit then
  1 argv @ count >number 2drop drop
  d>s ;

: main ( -- )
  get-symbol-set-arg set-spiral-symbol-set
  init-grid
  plot-center-core
  4 set-spiral-arms
  draw-spiral
  print-grid ;

main
bye
