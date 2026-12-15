\ Archimedean spiral generation routines

variable spiral-arms
4 spiral-arms !

create spiral-symbols
  char @ c,
  char * c,
  char + c,
  char ~ c,
  char # c,
  char o c,
  char . c,

7 constant NUM-SPIRAL-SYMBOLS

: get-spiral-symbol ( n -- char )
  NUM-SPIRAL-SYMBOLS mod spiral-symbols + c@ ;

: set-spiral-arms ( n -- )
  1 max spiral-arms ! ;

: calc-arm-offset ( arm -- ) ( FP: -- offset )
  s>f 6.283185307179586e0 f* spiral-arms @ s>f f/ ;

: plot-spiral-arm-point ( step arm -- )
  over >r
  calc-arm-offset
  s>f 12.0e0 f/
  fdup 0.40e0 f*
  fswap frot
  fadd
  fdup fcos
  frot fdup frot
  f* 2.0e0 f* 20.0e0 f+ f>s
  fswap fsin f*
  10.0e0 f+ f>s
  r> get-spiral-symbol plot-at ;

: draw-spiral ( -- )
  200 1 do
    spiral-arms @ 0 do
      j i plot-spiral-arm-point
    loop
  loop ;
