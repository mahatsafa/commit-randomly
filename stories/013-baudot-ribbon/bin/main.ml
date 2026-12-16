open Printf

let render_char c ink =
  if ink >= 0.9 then Printf.printf "%c%!" c
  else if ink >= 0.7 then Printf.printf "\027[1m%c\027[0m%!" c      (* bold *)
  else if ink >= 0.45 then Printf.printf "\027[2m%c\027[0m%!" c     (* faint *)
  else if ink >= 0.20 then Printf.printf "\027[90m%c\027[0m%!" c    (* grey *)
  else Printf.printf " %!"           (* too faded *)

let bell () =
  Printf.printf "\007%!";  (* ASCII BELL *)
  flush stdout

let sleepf secs =
  let _ = Unix.select [] [] [] secs in ()

let delay_for = function
  | Baudot_teleprinter.Output_char _ -> sleepf 0.025
  | Baudot_teleprinter.Output_control Baudot.Cr -> sleepf 0.005
  | Baudot_teleprinter.Output_control Baudot.Lf -> sleepf 0.010
  | Baudot_teleprinter.Output_control _ -> sleepf 0.004
  | Baudot_teleprinter.Output_wrap -> sleepf 0.013
  | Baudot_teleprinter.Output_bell -> sleepf 0.004
  | Baudot_teleprinter.Output_ribbon_replace -> sleepf 0.20

let control_str = function
  | Baudot.Lf -> "LF"
  | Baudot.Cr -> "CR"
  | Baudot.Space -> "SPACE"
  | Baudot.Shift_ltrs -> "LTRS"
  | Baudot.Shift_figs -> "FIGS"
  | Baudot.Null -> "NULL"
  | Baudot.Bell -> "BELL"

let print_event = function
  | Baudot_teleprinter.Output_char (c, ink) -> render_char c ink
  | Baudot_teleprinter.Output_control ctrl ->
      Printf.printf "[%s]%!" (control_str ctrl)
  | Baudot_teleprinter.Output_wrap ->
      print_newline (); flush stdout
  | Baudot_teleprinter.Output_bell -> bell ()
  | Baudot_teleprinter.Output_ribbon_replace ->
      Printf.printf "\n[*** RIBBON REPLACED ***]\n%!"; sleepf 0.06

let read_file filename =
  let ic = open_in filename in
  let buf = Buffer.create 4096 in
  (try while true do Buffer.add_channel buf ic 4096 done
   with End_of_file -> ());
  close_in ic;
  Buffer.contents buf

let usage () =
  Printf.eprintf "Usage: baudot_ribbon PAPER_TAPE_FILE [-w WIDTH] [--bell=N]\n";
  Printf.eprintf "Simulates a 1960s teleprinter from a 5-hole tape file.\n";
  exit 1

let () =
  let tape_file = ref None in
  let width = ref 72 in
  let bell_col = ref None in
  let args = ref [] in
  let bell_parse s =
    try Some (int_of_string s)
    with _ -> usage ()
  in
  let rec parse = function
    | [] -> ()
    | ("-w" | "--width") :: n :: tl ->
        (try width := int_of_string n with _ -> usage ());
        parse tl
    | "--bell" :: n :: tl ->
        bell_col := bell_parse n;
        parse tl
    | arg :: tl when !tape_file = None ->
        tape_file := Some arg; parse tl
    | _ -> usage ()
  in
  Arg.parse [] (fun s -> args := s :: !args) "";
  let argv = List.rev !args in
  parse argv;

  let file =
    match !tape_file with
    | Some f -> f
    | None -> usage ()
  in
  let tape_data = read_file file in
  let codes = Baudot.parse_tape tape_data in
  if codes = [] then (
    prerr_endline "Error: input has no valid tape patterns.";
    exit 2
  );
  let events = Baudot_stream.decode_stream codes in
  let out =
    Baudot_teleprinter.simulate
      ~width:!width
      ?bell_col:!bell_col
      events
  in
  List.iter (fun ev ->
    print_event ev;
    delay_for ev
  ) out;
  print_newline ()
