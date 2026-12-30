:- module(babel_ping, [
    node/2,
    packet/3,
    understands/2,
    sample_nodes/1,
    sample_packets/1,
    linguist_node/1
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

% linguist_node(-NodeName)
% Returns the name of the linguist node.
linguist_node(linguist).

% --- Sample Data for Development & Testing ---

% sample_nodes(-List)
% Provides a list of test nodes with protocol dialects.
sample_nodes([
    node(alice, [ping_en]),
    node(bob, [ping_es]),
    node(charlie, [ping_fr, ping_en]),
    node(linguist, [ping_en, ping_es, ping_fr])
]).

% sample_packets(-List)
% Provides a list of example packets in different dialects.
sample_packets([
    packet(alice, bob, payload(ping_en, 'hello')),
    packet(bob, charlie, payload(ping_es, 'hola')),
    packet(charlie, alice, payload(ping_fr, 'salut'))
]).
