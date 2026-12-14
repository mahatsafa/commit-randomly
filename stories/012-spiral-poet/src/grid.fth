\ Grid buffer definition and rendering routines

41 constant GRID-WIDTH
21 constant GRID-HEIGHT

GRID-WIDTH GRID-HEIGHT * constant GRID-SIZE
create grid-buf GRID-SIZE allot

: init-grid ( -- )
  grid-buf GRID-SIZE 32 fill ;

: print-grid ( -- )
  GRID-HEIGHT 0 do
    GRID-WIDTH 0 do
      grid-buf j GRID-WIDTH * i + + c@ emit
    loop
    cr
  loop ;
