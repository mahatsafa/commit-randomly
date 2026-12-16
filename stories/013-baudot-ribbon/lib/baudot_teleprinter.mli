type output_event =
  | Output_char of char * float  (* char and ink strength 0.0-1.0 *)
  | Output_wrap
  | Output_bell
  | Output_control of Baudot.control_code
  | Output_ribbon_replace

val simulate :
  ?width:int ->
  ?bell_col:int ->
  ?ribbon_life:int ->
  Baudot_stream.stream_event list ->
  output_event list
