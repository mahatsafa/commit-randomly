\ Grid buffer definition and rendering routines

41 constant GRID-WIDTH
21 constant GRID-HEIGHT

GRID-WIDTH GRID-HEIGHT * constant GRID-SIZE
create grid-buf GRID-SIZE allot

: init-grid ( -- )
  grid-buf GRID-SIZE 32 fill ;

: grid-xy>index ( x y -- index )
  GRID-WIDTH * + ;

: plot-at ( x y char -- )
  >r                 \ char to return stack
  grid-xy>index      \ x y -> index
  grid-buf +         \ index -> address
  r> swap c! ;       \ store char

: plot-center-core ( -- )
  GRID-WIDTH 2 /    \ x = center col (integer division)
  GRID-HEIGHT 2 /   \ y = center row
  111 plot-at ;     \ ASCII 'o'

: print-grid ( -- )
  GRID-HEIGHT 0 do
    GRID-WIDTH 0 do
      grid-buf j GRID-WIDTH * i + + c@ emit
    loop
    cr
  loop ;
