:- module(babel_ping_dialogue, [
    run_dialogue/0,
    run_dialogue/1,
    log_packet_trace/1,
    packet_trace/4, % +Src, +Dest, +Payload, -Trace
    communication_diagnostics/1, % -Results
    print_communication_diagnostics/0
]).

:- use_module(babel_ping).
:- use_module(babel_ping_translate).

:- dynamic dialogue_log/1.

% run_dialogue/0
% Runs the simulated dialogue for all packets in the db, logs each step.
run_dialogue :-
    retractall(dialogue_log(_)),
    findall(packet(Src, Dest, Payload), babel_ping:packet(Src, Dest, Payload), Packets),
    forall(member(Packet, Packets),
           (   packet_trace(Packet, Trace),
               log_packet_trace(Trace)
           )).

% run_dialogue/1
% Same as run_dialogue/0 but takes explicit list of packets
run_dialogue(Packets) :-
    retractall(dialogue_log(_)),
    forall(member(Packet, Packets),
           (   packet_trace(Packet, Trace),
               log_packet_trace(Trace)
           )).

% packet_trace(+Packet, -Trace)
% Trace is trace(Src, Dest, [Step...]) for the attempted send
packet_trace(packet(Src, Dest, Payload), trace(Src, Dest, Steps)) :-
    packet_trace(Src, Dest, Payload, Steps).

% packet_trace(+Src, +Dest, +Payload, -Steps)
% Steps is a list of trace_step(Action, Detail) terms
packet_trace(Src, Dest, payload(Dialect, Content), Steps) :-
    (   babel_ping:understands(Dest, Dialect)
    ->  Steps = [trace_step(sent_direct, payload(Dialect, Content)), trace_step(received, payload(Dialect, Content))]
    ;   babel_ping:node(Dest, DestDialects),
        try_translate_one(Dialect, Content, DestDialects, TranslatedDialect, TranslatedContent)
    ->  Steps = [trace_step(translated, from(Dialect, Content, TranslatedDialect, TranslatedContent)),
                 trace_step(sent_translated, payload(TranslatedDialect, TranslatedContent)),
                 trace_step(received, payload(TranslatedDialect, TranslatedContent))]
    ;   try_linguist_mediation(Src, Dest, payload(Dialect, Content), MediationSteps)
    ->  Steps = MediationSteps
    ;   Steps = [trace_step(drop, reason('destination does not understand packet dialect, no translation possible or via linguist'))]
    ).

% Helper: Try to translate payload to any destination dialect, succeed on first possible
try_translate_one(SrcDialect, SrcContent, [TargetDialect|Rest], TranslatedDialect, TranslatedContent) :-
    (   babel_ping_translate:translate_content(SrcDialect, TargetDialect, SrcContent, TranslatedContent)
    ->  TranslatedDialect = TargetDialect
    ;   try_translate_one(SrcDialect, SrcContent, Rest, TranslatedDialect, TranslatedContent)
    ).

% Attempt mediation via linguist node
try_linguist_mediation(Src, Dest, payload(SrcDialect, SrcContent), Steps) :-
    babel_ping:linguist_node(Linguist),
    babel_ping:node(Linguist, LinguistDialects),
    babel_ping:node(Dest, DestDialects),
    member(SrcDialect, LinguistDialects),
    (   try_translate_one(SrcDialect, SrcContent, LinguistDialects, LinguistDialect, LinguistContent)
    ->  true
    ;   LinguistDialect = SrcDialect, LinguistContent = SrcContent
    ),
    (   try_translate_one(LinguistDialect, LinguistContent, DestDialects, DestDialect, DestContent)
    ->  true
    ;   (DestDialect = LinguistDialect, DestContent = LinguistContent, member(DestDialect, DestDialects))
    ),
    Steps = [
        trace_step(mediation_attempted, via(Linguist)),
        trace_step(to_linguist, payload(LinguistDialect, LinguistContent)),
        trace_step(translated, from(SrcDialect, SrcContent, LinguistDialect, LinguistContent)),
        trace_step(linguist_to_dest, payload(DestDialect, DestContent)),
        trace_step(translated, from(LinguistDialect, LinguistContent, DestDialect, DestContent)),
        trace_step(received, payload(DestDialect, DestContent))
    ].

% log_packet_trace(+Trace)
log_packet_trace(Trace) :-
    assertz(dialogue_log(Trace)),
    print_trace(Trace).

% print_trace(+trace(Src, Dest, Steps))
print_trace(trace(Src, Dest, Steps)) :-
    format('Dialogue: ~w -> ~w~n', [Src, Dest]),
    print_steps(Steps),
    nl.

print_steps([]).
print_steps([Step|Rest]) :-
    print_step(Step),
    print_steps(Rest).

print_step(trace_step(sent_direct, payload(Dialect, Content))) :-
    format('  [SENT - direct] ~w: "~w"~n', [Dialect, Content]).
print_step(trace_step(received, payload(Dialect, Content))) :-
    format('  [RECEIVED] ~w: "~w"~n', [Dialect, Content]).
print_step(trace_step(translated, from(SrcDialect, SrcContent, DestDialect, DestContent))) :-
    format('  [TRANSLATED] ~w:"~w" -> ~w:"~w"~n', [SrcDialect, SrcContent, DestDialect, DestContent]).
print_step(trace_step(sent_translated, payload(Dialect, Content))) :-
    format('  [SENT - translated] ~w: "~w"~n', [Dialect, Content]).
print_step(trace_step(mediation_attempted, via(Linguist))) :-
    format('  [MEDIATION VIA] ~w~n', [Linguist]).
print_step(trace_step(to_linguist, payload(Dialect, Content))) :-
    format('  [TO LINGUIST] ~w: "~w"~n', [Dialect, Content]).
print_step(trace_step(linguist_to_dest, payload(Dialect, Content))) :-
    format('  [LINGUIST TO DEST] ~w: "~w"~n', [Dialect, Content]).
print_step(trace_step(drop, reason(Reason))) :-
    format('  [DROPPED] ~w~n', [Reason]).
print_step(trace_step(Action, Detail)) :-
    format('  [~w] ~w~n', [Action, Detail]).

% For testing: clear all logs
:- multifile user:message_hook/3.
user:message_hook(run_babel_ping_dialogue, _, _) :-
    run_dialogue,
    fail.

% --- DIAGNOSTICS ---

% communication_diagnostics(-Results)
% Results is a list of comm_result{src, dest, payload, outcome, path}
communication_diagnostics(Results) :-
    findall(packet(Src, Dest, Payload), babel_ping:packet(Src, Dest, Payload), Packets),
    findall(comm_result{
                src:Src,
                dest:Dest,
                payload:Payload,
                outcome:Outcome,
                path:Path
            },
            ( member(packet(Src, Dest, Payload), Packets),
              packet_trace(Src, Dest, Payload, Steps),
              comm_outcome_and_path_from_steps(Steps, Outcome, Path)
            ),
            Results).

% comm_outcome_and_path_from_steps(+Steps, -Outcome, -Path)
comm_outcome_and_path_from_steps(Steps, success, Path) :-
    last(Steps, trace_step(received, payload(_, _))),
    comm_path_from_steps(Steps, Path), !.
comm_outcome_and_path_from_steps(Steps, dropped, Path) :-
    member(trace_step(drop, _), Steps),
    comm_path_from_steps(Steps, Path), !.
comm_outcome_and_path_from_steps(_, unknown, []).

% comm_path_from_steps(+Steps, -Path)
% Path is a list describing delivery steps. Direct, translated, or via linguist.
comm_path_from_steps(Steps, Path) :-
    (   member(trace_step(mediation_attempted, via(Linguist)), Steps)
    ->  Path = [mediated(Linguist)]
    ;   member(trace_step(translated, _), Steps)
    ->  Path = [translated]
    ;   member(trace_step(sent_direct, _), Steps)
    ->  Path = [direct]
    ;   Path = []
    ).

% print_communication_diagnostics/0
% Pretty-prints the diagnostic results to terminal.
print_communication_diagnostics :-
    communication_diagnostics(Results),
    forall(member(Res, Results), print_comm_result(Res)).

print_comm_result(Res) :-
    format('Packet: ~w -> ~w  Payload: ~w~n', [Res.src, Res.dest, Res.payload]),
    format('  Outcome: ~w~n', [Res.outcome]),
    format('  Path: ~w~n', [Res.path]),
    nl.
