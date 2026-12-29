:- module(babel_ping, [
    node/2,
    packet/3,
    understands/2,
    sample_nodes/1,
    sample_packets/1
]).

% node(Name, [Dialect])
% A network node identified by Name, with a list of dialects it understands.
:- dynamic node/2.

% packet(Source, Dest, payload(Dialect, Content))
% A packet sent from Source to Dest, with a dialect and its content.
:- dynamic packet/3.

% understands(Node, Dialect)
% True if the Node understands the given Dialect.
understands(Node, Dialect) :-
    node(Node, Dialects),
    member(Dialect, Dialects).

% --- Sample Data for Development & Testing ---

% sample_nodes(-List)
% Provides a list of test nodes with protocol dialects.
sample_nodes([
    node(alice, [ping_en]),
    node(bob, [ping_es]),
    node(charlie, [ping_fr, ping_en])
]).

% sample_packets(-List)
% Provides a list of example packets in different dialects.
sample_packets([
    packet(alice, bob, payload(ping_en, 'hello')),
    packet(bob, charlie, payload(ping_es, 'hola')),
    packet(charlie, alice, payload(ping_fr, 'salut'))
]).

% --- Placeholders for future expansion ---
% Translation and dialogue rules will be added in later steps.
