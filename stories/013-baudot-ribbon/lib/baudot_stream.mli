type stream_event =
  | SE_Print of char
  | SE_Control of Baudot.control_code
  | SE_Unmapped of int

val decode_stream : int list -> stream_event list
