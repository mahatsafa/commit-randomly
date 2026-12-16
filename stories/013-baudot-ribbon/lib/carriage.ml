type carriage = {
  col : int;
  width : int;
  bell_col : int option;
}

type alert =
  | Bell

type carriage_event =
  | CE_Print of char
  | CE_Control of Baudot.control_code
  | CE_Bell
  | CE_Wrap
  | CE_Move of int

let create ?(width=72) ?bell_col () =
  { col = 0; width; bell_col }

let reset carriage =
  { carriage with col = 0 }

let move carriage n =
  let col = carriage.col + n in
  { carriage with col }

let handle_event carriage = function
  | Baudot_stream.SE_Print c ->
      let new_col = carriage.col + 1 in
      let wrap = new_col >= carriage.width in
      let bell_alert =
        match carriage.bell_col with
        | Some bell_at when new_col = bell_at -> Some Bell
        | _ -> None
      in
      let next = { carriage with col = if wrap then 0 else new_col } in
      let evs = [CE_Print c] in
      let evs = if bell_alert = Some Bell then CE_Bell :: evs else evs in
      let evs = if wrap then CE_Wrap :: evs else evs in
      (next, List.rev evs)
  | Baudot_stream.SE_Control Baudot.Cr ->
      let next = { carriage with col = 0 } in
      (next, [CE_Control Baudot.Cr; CE_Move 0])
  | Baudot_stream.SE_Control Baudot.Lf ->
      (carriage, [CE_Control Baudot.Lf])
  | Baudot_stream.SE_Control Baudot.Bell ->
      (carriage, [CE_Control Baudot.Bell; CE_Bell])
  | Baudot_stream.SE_Control ctrl ->
      (carriage, [CE_Control ctrl])
  | Baudot_stream.SE_Unmapped _ ->
      (carriage, [CE_Control (Baudot.Null)])
