:- module(babel_ping_db, [
    assert_sample_data/0
]).

:- use_module(babel_ping).

% assert_sample_data/0
% Loads the sample nodes and packets into the dynamic DB for testing.
assert_sample_data :-
    babel_ping:sample_nodes(Nodes),
    forall(member(node(Name, Dialects), Nodes),
           assertz(babel_ping:node(Name, Dialects))),
    babel_ping:sample_packets(Packets),
    forall(member(packet(Src, Dest, Payload), Packets),
           assertz(babel_ping:packet(Src, Dest, Payload))).
