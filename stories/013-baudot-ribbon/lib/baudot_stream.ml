type stream_event =
  | SE_Print of char
  | SE_Control of Baudot.control_code
  | SE_Unmapped of int

let decode_stream codes =
  let open Baudot in
  let rec step mode acc = function
    | [] -> List.rev acc
    | code :: rest ->
      let decoded = decode_code mode code in
      match decoded with
      | Control Shift_ltrs ->
          step Ltrs (SE_Control Shift_ltrs :: acc) rest
      | Control Shift_figs ->
          step Figs (SE_Control Shift_figs :: acc) rest
      | Control ctrl ->
          step mode (SE_Control ctrl :: acc) rest
      | Print c ->
          step mode (SE_Print c :: acc) rest
      | Unmapped ->
          step mode (SE_Unmapped code :: acc) rest
  in
  step Baudot.Ltrs [] codes
