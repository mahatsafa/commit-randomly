\ Archimedean spiral generation routines

variable spiral-arms
4 spiral-arms !

: set-spiral-arms ( n -- )
  1 max spiral-arms ! ;

: calc-arm-offset ( arm -- ) ( FP: -- offset )
  s>f 6.283185307179586e0 f* spiral-arms @ s>f f/ ;

: plot-spiral-arm-point ( step arm -- )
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
  42 plot-at ;

: draw-spiral ( -- )
  200 1 do
    spiral-arms @ 0 do
      j i plot-spiral-arm-point
    loop
  loop ;
