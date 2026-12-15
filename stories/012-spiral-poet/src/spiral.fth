\ Archimedean spiral generation routines

: plot-spiral-point ( step -- )
  s>f 12.0e0 f/
  fdup 0.40e0 f*
  fdup fover fcos f* 2.0e0 f*
  20.0e0 f+ f>s
  fswap fsin f*
  10.0e0 f+ f>s
  42 plot-at ;

: draw-spiral ( -- )
  200 1 do
    i plot-spiral-point
  loop ;
