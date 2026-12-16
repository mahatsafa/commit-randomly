type output_event =
  | Output_char of char
  | Output_wrap
  | Output_bell
  | Output_control of Baudot.control_code

let simulate ?(width=72) ?bell_col events =
  let carriage = Carriage.create ~width ?bell_col () in
  let rec loop carr evs acc =
    match evs with
    | [] -> List.rev acc
    | ev :: rest ->
      let (next_carr, carr_events) = Carriage.handle_event carr ev in
      let out_evs =
        List.filter_map
          (function
            | Carriage.CE_Print c -> Some (Output_char c)
            | Carriage.CE_Wrap -> Some Output_wrap
            | Carriage.CE_Bell -> Some Output_bell
            | Carriage.CE_Control ctrl -> Some (Output_control ctrl)
            | Carriage.CE_Move _ -> None
          ) carr_events
      in
      loop next_carr rest (List.rev_append out_evs acc)
  in
  loop carriage events []
