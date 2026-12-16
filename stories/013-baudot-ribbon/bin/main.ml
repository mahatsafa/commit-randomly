let () =
  let sample_tape = ".o..o\no..o.\n" in
  let codes = Baudot.parse_tape sample_tape in
  let events = Baudot_stream.decode_stream codes in
  List.iter (function
    | Baudot_stream.SE_Print c -> print_char c
    | Baudot_stream.SE_Control ctrl ->
      Printf.printf "[CTRL:%s]"
        (match ctrl with
         | Baudot.Lf -> "LF"
         | Baudot.Cr -> "CR"
         | Baudot.Space -> "SPACE"
         | Baudot.Shift_ltrs -> "LTRS"
         | Baudot.Shift_figs -> "FIGS"
         | Baudot.Null -> "NULL"
         | Baudot.Bell -> "BELL")
    | Baudot_stream.SE_Unmapped i ->
      Printf.printf "[ERR:%d]" i
  ) events;
  print_newline ()
