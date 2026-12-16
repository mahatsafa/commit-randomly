\ Archimedean spiral generation routines

variable spiral-arms
4 spiral-arms !

\ Multiple built-in symbol sets. Each is a packed sequence.
create spiral-symbols-table
  \ Set 0: Simple geom
    char @ c, char * c, char + c, char ~ c, char # c, char o c, char . c,
  \ Set 1: Heavy/unicode
    0x2592 c, char # c, char % c, char & c, char $ c, 0x25cb c, 0x25cf c,
  \ Set 2: Dots and bars
    char . c, char - c, char _ c, char : c, char ' c, char | c, char , c,

3 constant NUM-SPIRAL-SETS
7 constant NUM-SPIRAL-SYMBOLS

variable spiral-symbol-set
0 spiral-symbol-set !

: set-spiral-symbol-set ( n -- )
  NUM-SPIRAL-SETS mod spiral-symbol-set ! ;

: get-spiral-symbol ( n -- char )
  spiral-symbol-set @ NUM-SPIRAL-SYMBOLS * +
  NUM-SPIRAL-SYMBOLS mod
  + spiral-symbols-table + c@ ;

: set-spiral-arms ( n -- )
  1 max spiral-arms ! ;

: calc-arm-offset ( arm -- ) ( FP: -- offset )
  s>f 6.283185307179586e0 f* spiral-arms @ s>f f/ ;

\ === User text handling ===
1024 constant MAX-USER-TEXT-LEN
create spiral-user-text-buf MAX-USER-TEXT-LEN allot
variable spiral-user-text-len

: set-spiral-user-text ( addr u -- )
  dup MAX-USER-TEXT-LEN min spiral-user-text-len !
  spiral-user-text-buf swap move ;

: get-spiral-user-char ( n -- char )
  spiral-user-text-len @ dup 0= if drop get-spiral-symbol exit then
  mod spiral-user-text-buf + c@ ;

\ --- Spiral plotting with symbol and user text alternation ---
: get-spiral-char-alt ( step -- char )
  dup 1 and if          \ Odd: user text
    2/ get-spiral-user-char
  else                  \ Even: symbol
    2/ get-spiral-symbol
  then ;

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
  r> get-spiral-char-alt plot-at ;

: draw-spiral ( -- )
  200 1 do
    spiral-arms @ 0 do
      j i plot-spiral-arm-point
    loop
  loop ;
