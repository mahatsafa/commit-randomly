type shift_mode = Ltrs | Figs

type control_code =
  | Null
  | Lf
  | Cr
  | Space
  | Shift_ltrs
  | Shift_figs
  | Bell

type decoded_char =
  | Control of control_code
  | Print of char
  | Unmapped

val ltrs_map : decoded_char array
val figs_map : decoded_char array
val decode_code : shift_mode -> int -> decoded_char
val parse_pattern : string -> int option
val parse_tape : string -> int list
