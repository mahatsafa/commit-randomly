\ Main entry point for Spiral Poet

include src/grid.fth
include src/spiral.fth

: main ( -- )
  init-grid
  plot-center-core
  4 set-spiral-arms
  draw-spiral
  print-grid ;

main
bye
