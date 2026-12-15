\ Main entry point for Spiral Poet

include src/grid.fth

: main ( -- )
  init-grid
  plot-center-core
  print-grid ;

main
bye
