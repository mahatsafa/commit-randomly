:- module(babel_ping_types, [
    dialect/1,
    node_name/1,
    payload/2
]).

% dialect(Dialect)
% Representation of a protocol dialect as an atom.
dialect(ping_en).
dialect(ping_es).
dialect(ping_fr).

% node_name(Name)
% Node names as atoms.
node_name(alice).
node_name(bob).
node_name(charlie).

% payload(Dialect, Content)
% Packet payload: a dialect tag and opaque content (atom/string).
payload(Dialect, Content) :-
    dialect(Dialect),
    atom(Content).
