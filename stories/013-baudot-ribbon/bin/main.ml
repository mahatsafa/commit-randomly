let render_char c ink =
  if ink >= 0.9 then Printf.printf "%c" c
  else if ink >= 0.7 then Printf.printf "\027[1m%c\027[0m" c      (* bold *)
  else if ink >= 0.45 then Printf.printf "\027[2m%c\027[0m" c     (* faint *)
  else if ink >= 0.20 then Printf.printf "\027[90m%c\027[0m" c    (* grey *)
  else Printf.printf " "           (* too faded *)

let () =
  let sample_tape = ".o..o\no..o.\n" in
  let codes = Baudot.parse_tape sample_tape in
  let events = Baudot_stream.decode_stream codes in
  let out =
    Baudot_teleprinter.simulate events
  in
  List.iter (function
    | Baudot_teleprinter.Output_char (c, ink) -> render_char c ink
    | Baudot_teleprinter.Output_control ctrl ->
      Printf.printf "[CTRL:%s]"
        (match ctrl with
         | Baudot.Lf -> "LF"
         | Baudot.Cr -> "CR"
         | Baudot.Space -> "SPACE"
         | Baudot.Shift_ltrs -> "LTRS"
         | Baudot.Shift_figs -> "FIGS"
         | Baudot.Null -> "NULL"
         | Baudot.Bell -> "BELL")
    | Baudot_teleprinter.Output_wrap ->
        print_newline ()
    | Baudot_teleprinter.Output_bell ->
        Printf.printf "[BELL]"
    | Baudot_teleprinter.Output_ribbon_replace ->
        Printf.printf "\n[*** RIBBON REPLACED ***]\n"
  ) out;
  print_newline ()
