open Printf

let read_file filename =
  let ic = open_in filename in
  let buf = Buffer.create 4096 in
  (try while true do Buffer.add_channel buf ic 4096 done
   with End_of_file -> ());
  close_in ic;
  Buffer.contents buf

let usage () =
  eprintf "Usage: baudot_inspect FILE.tape\n";
  eprintf "Inspects 5-hole Baudot paper tape for alignment errors and previews signals.\n";
  exit 1

let () =
  let args = Array.to_list Sys.argv |> List.tl in
  let filename = match args with
    | [f] when f <> "--help" && f <> "-h" -> f
    | _ -> usage ()
  in
  let content = read_file filename in
  let report = Tape_inspector.inspect_tape content in
  printf "--- Baudot Tape Inspector Report ---\n";
  List.iter (fun insp ->
    print_endline (Tape_inspector.format_preview insp)
  ) report.inspections;
  printf "------------------------------------\n";
  printf "Total lines: %d | Valid: %d | Errors: %d\n"
    report.total_lines report.valid_lines report.error_lines;
  if report.error_lines > 0 then exit 2
