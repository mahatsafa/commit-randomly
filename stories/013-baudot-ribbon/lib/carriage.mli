type carriage

type alert =
  | Bell

type carriage_event =
  | CE_Print of char
  | CE_Control of Baudot.control_code
  | CE_Bell
  | CE_Wrap
  | CE_Move of int

val create : ?width:int -> ?bell_col:int -> unit -> carriage
val reset : carriage -> carriage
val move : carriage -> int -> carriage
val handle_event : carriage -> Baudot_stream.stream_event -> carriage * carriage_event list
