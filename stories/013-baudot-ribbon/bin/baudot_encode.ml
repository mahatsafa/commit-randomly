open Printf

let usage () =
  Printf.eprintf "Usage: baudot_encode [--inplace|-o FILE] [--help] FILE.txt\n";
  Printf.eprintf "Encodes plain text to 5-hole Baudot paper tape patterns.\n";
  exit 1

let read_file filename =
  let ic = open_in filename in
  let buf = Buffer.create 4096 in
  (try while true do Buffer.add_channel buf ic 4096 done
   with End_of_file -> ());
  close_in ic;
  Buffer.contents buf

let write_file filename contents =
  let oc = open_out filename in
  output_string oc contents;
  close_out oc

let () =
  let infile = ref None in
  let outfile = ref None in
  let inplace = ref false in
  let rec parse = function
    | [] -> ()
    | ("--help" | "-h") :: _ -> usage ()
    | ("-o" | "--out") :: f :: tl -> outfile := Some f; parse tl
    | "--inplace" :: tl -> inplace := true; parse tl
    | arg :: tl when !infile = None -> infile := Some arg; parse tl
    | _ -> usage ()
  in
  let args = Array.to_list Sys.argv |> List.tl in
  parse args;
  let infile =
    match !infile with Some x -> x | None -> usage ()
  in
  let out =
    match !outfile, !inplace with
    | Some f, _ -> Some f
    | None, true -> Some infile
    | None, false -> None
  in
  let contents = read_file infile in
  let encoded = Baudot_encoder.encode_text_to_tape contents in
  match out with
  | Some f -> write_file f encoded
  | None -> print_string encoded
