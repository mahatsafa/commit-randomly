type output_event =
  | Output_char of char * float  (* char and ink strength (0.0-1.0) *)
  | Output_wrap
  | Output_bell
  | Output_control of Baudot.control_code
  | Output_ribbon_replace

type ribbon = {
  ink_level : float;      (* 0.0 faded, 1.0 fresh *)
  strikes_since_change : int;
}

type teleprinter_state = {
  carriage : Carriage.carriage;
  ribbon : ribbon;
}

let max_strikes = 800    (* nominal ribbon life before forced fade *)
let min_ink = 0.15       (* minimum visible ink before "blank" *)

let new_ribbon () = { ink_level = 1.0; strikes_since_change = 0 }

let update_ribbon ribbon =
  let strikes = ribbon.strikes_since_change + 1 in
  let ink_level =
    let fade = float_of_int strikes /. float_of_int max_strikes in
    max min_ink (1.0 -. fade)
  in
  { ink_level; strikes_since_change = strikes }

let replace_ribbon _ribbon = new_ribbon ()

let simulate ?(width=72) ?bell_col ?(ribbon_life=max_strikes) events =
  let carriage = Carriage.create ~width ?bell_col () in
  let state = { carriage; ribbon = new_ribbon () } in
  let rec loop st evs acc =
    match evs with
    | [] -> List.rev acc
    | ev :: rest ->
      let (next_carr, carr_events) = Carriage.handle_event st.carriage ev in
      let ribbon = st.ribbon in
      let out_evs, ribbon' =
        List.fold_left (fun (out, rib) ce ->
          match ce with
          | Carriage.CE_Print c ->
              let rib' = update_ribbon rib in
              let ev = Output_char (c, rib.ink_level) in
              (ev :: out, rib')
          | Carriage.CE_Wrap -> (Output_wrap :: out, rib)
          | Carriage.CE_Bell -> (Output_bell :: out, rib)
          | Carriage.CE_Control Baudot.Null -> (out, rib)
          | Carriage.CE_Control ctrl -> (Output_control ctrl :: out, rib)
          | Carriage.CE_Move _ -> (out, rib)
        ) ([], ribbon) carr_events
      in
      let (out_evs, ribbon'') =
        if ribbon'.strikes_since_change >= ribbon_life then
          (* Simulate ribbon replacement *)
          (Output_ribbon_replace :: out_evs, replace_ribbon ribbon')
        else (out_evs, ribbon')
      in
      let next_state = { carriage = next_carr; ribbon = ribbon'' } in
      loop next_state rest (List.rev_append out_evs acc)
  in
  loop state events []
