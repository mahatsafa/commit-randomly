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

val inspect_line : int -> string -> line_inspection
val inspect_tape : string -> diagnostic_report
val format_preview : line_inspection -> string
