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

let ltrs_map = [|
  Control Null; Print 'E'; Control Lf; Print 'A'; Control Space; Print 'S'; Print 'I'; Print 'U';
  Control Cr; Print 'D'; Print 'R'; Print 'J'; Print 'N'; Print 'F'; Print 'C'; Print 'K';
  Print 'T'; Print 'Z'; Print 'L'; Print 'W'; Print 'H'; Print 'Y'; Print 'P'; Print 'Q';
  Print 'O'; Print 'B'; Print 'G'; Control Shift_figs; Print 'M'; Print 'X'; Print 'V'; Control Shift_ltrs
|]

let figs_map = [|
  Control Null; Print '3'; Control Lf; Print '-'; Control Space; Control Bell; Print '8'; Print '7';
  Control Cr; Print '$'; Print '4'; Print '\''; Print ','; Print '!'; Print ':'; Print '(';
  Print '5'; Print '+'; Print ')'; Print '2'; Print '#'; Print '6'; Print '0'; Print '1';
  Print '9'; Print '?'; Print '&'; Control Shift_figs; Print '.'; Print '/'; Print '='; Control Shift_ltrs
|]

let decode_code (mode : shift_mode) (code : int) : decoded_char =
  if code < 0 || code > 31 then Unmapped
  else
    match mode with
    | Ltrs -> ltrs_map.(code)
    | Figs -> figs_map.(code)

let parse_pattern (s : string) : int option =
  let bits = ref [] in
  String.iter (function
    | 'o' | 'O' | '1' | '*' -> bits := 1 :: !bits
    | '.' | '0' | ' ' -> bits := 0 :: !bits
    | '-' | '|' -> ()
    | _ -> ()
  ) s;
  let raw_bits = List.rev !bits in
  if List.length raw_bits <> 5 then None
  else
    let value = List.fold_left (fun acc b -> (acc lsl 1) lor b) 0 raw_bits in
    Some value

let parse_tape (content : string) : int list =
  let lines = String.split_on_char '\n' content in
  List.filter_map parse_pattern lines
