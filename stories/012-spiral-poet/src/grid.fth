\ Grid buffer definition and rendering routines

41 constant GRID-WIDTH
21 constant GRID-HEIGHT

GRID-WIDTH GRID-HEIGHT * constant GRID-SIZE
create grid-buf GRID-SIZE allot

: init-grid ( -- )
  grid-buf GRID-SIZE 32 fill ;

: grid-xy>index ( x y -- index )
  GRID-WIDTH * + ;

: in-bounds? ( x y -- flag )
  swap dup 0 >= swap GRID-WIDTH < and
  swap dup 0 >= swap GRID-HEIGHT < and and ;

: plot-at ( x y char -- )
  >r 2dup in-bounds? if
    grid-xy>index grid-buf + r> swap c!
  else
    2drop r> drop
  then ;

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
