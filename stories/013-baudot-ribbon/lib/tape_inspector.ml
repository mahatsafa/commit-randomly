open Baudot

type line_status =
  | Valid of int
  | Error_invalid_char of char * int
  | Error_bit_count of int

type line_inspection = {
  line_number : int;
  raw_text : string;
  status : line_status;
  code : int option;
}

type diagnostic_report = {
  total_lines : int;
  valid_lines : int;
  error_lines : int;
  inspections : line_inspection list;
}

let inspect_line (line_number : int) (raw_text : string) : line_inspection =
  let bits = ref [] in
  let err_char = ref None in
  String.iteri (fun idx c ->
    match c with
    | 'o' | 'O' | '1' | '*' -> bits := 1 :: !bits
    | '.' | '0' | ' ' -> bits := 0 :: !bits
    | '-' | '|' | '\r' -> ()
    | _ ->
      if !err_char = None then err_char := Some (c, idx + 1)
  ) raw_text;
  let raw_bits = List.rev !bits in
  let bit_count = List.length raw_bits in
  match !err_char with
  | Some (c, pos) ->
    { line_number; raw_text; status = Error_invalid_char (c, pos); code = None }
  | None ->
    if bit_count <> 5 then
      { line_number; raw_text; status = Error_bit_count bit_count; code = None }
    else
      let code = List.fold_left (fun acc b -> (acc lsl 1) lor b) 0 raw_bits in
      { line_number; raw_text; status = Valid code; code = Some code }

let inspect_tape (content : string) : diagnostic_report =
  let raw_lines = String.split_on_char '\n' content in
  let lines =
    match List.rev raw_lines with
    | "" :: rest -> List.rev rest
    | _ -> raw_lines
  in
  let inspections = List.mapi (fun idx line -> inspect_line (idx + 1) line) lines in
  let valid_lines =
    List.length (List.filter (fun i -> match i.status with Valid _ -> true | _ -> false) inspections)
  in
  let total_lines = List.length lines in
  let error_lines = total_lines - valid_lines in
  { total_lines; valid_lines; error_lines; inspections }

let char_desc = function
  | Print c -> String.make 1 c
  | Control Null -> "NULL"
  | Control Lf -> "LF"
  | Control Cr -> "CR"
  | Control Space -> "SP"
  | Control Shift_ltrs -> "LTRS"
  | Control Shift_figs -> "FIGS"
  | Control Bell -> "BELL"
  | Unmapped -> "???"

let format_preview (insp : line_inspection) : string =
  let ltr_desc code = char_desc (decode_code Ltrs code) in
  let fig_desc code = char_desc (decode_code Figs code) in
  let pattern_of_code code =
    let b i = if (code lsr (4 - i)) land 1 = 1 then 'o' else '.' in
    Printf.sprintf "%c%c.%c%c%c" (b 0) (b 1) (b 2) (b 3) (b 4)
  in
  match insp.status with
  | Valid code ->
    Printf.sprintf "[%04d]  %s  (0x%02X)  LTRS: %-4s | FIGS: %-4s  OK"
      insp.line_number (pattern_of_code code) code (ltr_desc code) (fig_desc code)
  | Error_invalid_char (c, pos) ->
    Printf.sprintf "[%04d]  %-10s  ERR: Unexpected char '%c' at col %d"
      insp.line_number insp.raw_text c pos
  | Error_bit_count count ->
    Printf.sprintf "[%04d]  %-10s  ERR: Hole count mismatch (found %d, expected 5)"
      insp.line_number insp.raw_text count
