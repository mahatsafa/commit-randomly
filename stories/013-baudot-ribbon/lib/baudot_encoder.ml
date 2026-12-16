open Baudot

type encoder_state = {
  shift : shift_mode;
  buf : int list;  (* Output codes, reversed *)
}

let code_for_char (c : char) (mode : shift_mode) : int option =
  let arr = match mode with
    | Ltrs -> ltrs_map
    | Figs -> figs_map
  in
  let rec search i =
    if i >= Array.length arr then None
    else match arr.(i) with
      | Print c' when c' = c -> Some i
      | _ -> search (i+1)
  in
  search 0

let code_for_control (ctrl : control_code) (mode : shift_mode) : int option =
  let arr = match mode with
    | Ltrs -> ltrs_map
    | Figs -> figs_map
  in
  let rec search i =
    if i >= Array.length arr then None
    else match arr.(i) with
      | Control c' when c' = ctrl -> Some i
      | _ -> search (i+1)
  in
  search 0

let shift_code = function
  | Ltrs -> 31  (* LTRS shift code in 5-bit *)
  | Figs -> 27  (* FIGS shift code in 5-bit *)

let mode_for_char c =
  (* Heuristically: 0-9, punctuation, and known symbols are FIGS. Letters are LTRS. *)
  if c >= 'A' && c <= 'Z' then Ltrs
  else if c >= 'a' && c <= 'z' then Ltrs
  else Figs

let control_for_char = function
  | '\n' -> Some Lf
  | '\r' -> Some Cr
  | ' '  -> Some Space
  | '\000' -> Some Null
  | '\007' -> Some Bell
  | _ -> None

let rec encode_text_aux (chars : char list) (st : encoder_state) : encoder_state =
  match chars with
  | [] -> st
  | c :: rest ->
    let target_mode =
      match control_for_char c with
      | Some ctrl ->
        (* Space and Null are available in both shift modes, but respect user's text *)
        st.shift
      | None -> mode_for_char c
    in
    (* Shift if needed *)
    let st, shift_emitted =
      if st.shift <> target_mode then
        let code = shift_code target_mode in
        { st with shift = target_mode; buf = code :: st.buf }, true
      else st, false
    in
    let this_code =
      match control_for_char c with
      | Some ctrl -> code_for_control ctrl st.shift
      | None -> code_for_char (Char.uppercase_ascii c) st.shift
    in
    let st =
      match this_code with
      | Some code -> { st with buf = code :: st.buf }
      | None ->
        (* Unmappable char: skip *)
        st
    in
    encode_text_aux rest st

let encode_text (s : string) : int list =
  let st = { shift = Ltrs; buf = [] } in
  let s = String.to_seq s |> List.of_seq in
  let st = encode_text_aux s st in
  List.rev st.buf

let pattern_of_code (n : int) : string =
  (* 5 bits, MSB to LSB, 'o' = punched, '.' = blank *)
  let bits = List.init 5 (fun i -> if (n lsr (4 - i)) land 1 = 1 then 'o' else '.') in
  String.concat "" (List.map (String.make 1) bits)

let encode_text_to_tape (s : string) : string =
  let codes = encode_text s in
  String.concat "\n" (List.map pattern_of_code codes) ^ "\n"
