let () =
  let sample_tape = ".o..o\no..o.\n" in
  let codes = Baudot.parse_tape sample_tape in
  List.iter (fun code ->
    match Baudot.decode_code Baudot.Ltrs code with
    | Baudot.Print c -> print_char c
    | Baudot.Control _ -> print_string "[CTRL]"
    | Baudot.Unmapped -> print_string "[ERR]"
  ) codes;
  print_newline ()
