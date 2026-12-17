val encode_text : string -> int list
(** Encodes a text string to a list of 5-bit Baudot codes, with shift logic. *)

val encode_text_to_tape : string -> string
(** Encodes text to a tape "image" (string of 5-hole patterns, one per line). *)
