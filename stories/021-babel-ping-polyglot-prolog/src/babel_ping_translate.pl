:- module(babel_ping_translate, [
    translate_content/4,
    translate_payload/3,
    translate_packet_for_node/2
]).

:- use_module(babel_ping_types).
:- use_module(babel_ping).

% translate_content(SrcDialect, DestDialect, SrcContent, DestContent)
% Maps content atoms between different dialects. Identical dialects map directly.
translate_content(Dialect, Dialect, Content, Content) :-
    dialect(Dialect),
    atom(Content), !.
translate_content(ping_en, ping_es, 'hello', 'hola').
translate_content(ping_es, ping_en, 'hola', 'hello').
translate_content(ping_en, ping_fr, 'hello', 'salut').
translate_content(ping_fr, ping_en, 'salut', 'hello').
translate_content(ping_es, ping_fr, 'hola', 'salut').
translate_content(ping_fr, ping_es, 'salut', 'hola').
translate_content(D1, D2, 'ping', 'ping') :- dialect(D1), dialect(D2), D1 \== D2.
translate_content(D1, D2, 'pong', 'pong') :- dialect(D1), dialect(D2), D1 \== D2.
translate_content(D1, D2, 'ack', 'ack') :- dialect(D1), dialect(D2), D1 \== D2.

% translate_payload(+InputPayload, +TargetDialect, -OutputPayload)
% Translates a payload term to the specified TargetDialect.
translate_payload(payload(SrcDialect, SrcContent), TargetDialect, payload(TargetDialect, TargetContent)) :-
    translate_content(SrcDialect, TargetDialect, SrcContent, TargetContent).

% translate_packet_for_node(+PacketIn, -PacketOut)
% Translates a packet payload to a dialect understood by the destination node.
% Leaves payload intact if destination node already understands the source dialect.
translate_packet_for_node(packet(Src, Dest, payload(SrcDialect, Content)), packet(Src, Dest, payload(SrcDialect, Content))) :-
    understands(Dest, SrcDialect), !.
translate_packet_for_node(packet(Src, Dest, PayloadIn), packet(Src, Dest, PayloadOut)) :-
    node(Dest, DestDialects),
    member(TargetDialect, DestDialects),
    translate_payload(PayloadIn, TargetDialect, PayloadOut), !.
