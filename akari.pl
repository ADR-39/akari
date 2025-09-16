

%% specify the size of the board
size(6, 6).


is_in_limit(cell(X,Y)) :-
    size(S, S),
    X > 0, X =< S,
    Y > 0, Y =< S.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% an empty cell is: {light; wall; wall_num}
%% a not empty cell is: {unlit}
%% is_not_empty_cell(cell(X,Y)) :- light(X, Y), !.
is_empty(cell(X,Y)) :- unlit(X,Y).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% a candidate is: {unlit, not(eliminated)}
is_candidate(cell(X,Y)) :-
    is_in_limit(cell(X,Y)),
    unlit(X,Y),
    not(eliminated(X,Y)).

is_wall_num(cell(X,Y)) :- wall_num(X,Y,_).
is_light(cell(X,Y)) :- light(X,Y).

is_wall_num_satisfied(wall_num(X,Y,Z)) :-
    get_light_neighbours(cell(X,Y), L),
    length(L, Z).

get_neighbours(cell(X,Y), L) :-
    Xf is X + 1, Xb is X - 1,
    Yf is Y + 1, Yb is Y - 1,
    L = [cell(Xf,Y), cell(Xb,Y), cell(X,Yf), cell(X,Yb)].

filter(Op, In, Out) :- call(include, Op, In, Out).

get_candidate_neighbours(cell(X,Y), L) :-
    get_neighbours(cell(X,Y), L1),
    filter(is_candidate, L1, L),
    !.

get_candidate_neighbours(L, Result) :-
    maplist(get_candidate_neighbours, L, L1),
    flatten(L1, Result).

get_light_neighbours(cell(X,Y), L) :-
    get_neighbours(cell(X,Y), L1),
    filter(is_light, L1, L),
    !.

get_wall_num_neighbours(cell(X,Y), L) :-
    get_neighbours(cell(X,Y), L1),
    filter(is_wall_num, L1, L),
    !.

get_wall_num_neighbours([], []) :- !.
get_wall_num_neighbours([H|T], L) :-
    get_wall_num_neighbours(H, L1),
    get_wall_num_neighbours(T, L2),
    append(L1, L2, L).

get_corners(cell(X,Y), L) :-
    Xf is X+1, Xb is X-1,
    Yf is Y+1, Yb is Y-1,
    L = [cell(Xf, Yf), cell(Xf, Yb), cell(Xb, Yf), cell(Xb, Yb)].

get_candidate_corners(cell(X,Y), L) :-
    get_corners(cell(X,Y), L1),
    filter(is_candidate, L1, L),
    !.

get_to_be_eliminated_corners(_, [], []) :- !.
get_to_be_eliminated_corners(cell(X,Y), [cell(X1,Y1)|T], L) :-
   unlit(X,Y1), unlit(X1, Y),
   get_to_be_eliminated_corners(cell(X,Y), T, L1),
   L = [cell(X1,Y1)|L1],
   !.
get_to_be_eliminated_corners(cell(X,Y), [_|T], L) :-
   get_to_be_eliminated_corners(cell(X,Y), T, L1),
   L = L1,
   !.

get_to_be_eliminated_corners(Cell, L) :-
    get_candidate_corners(Cell, L1),
    get_to_be_eliminated_corners(Cell, L1, L).

eliminate_list([]) :- !.
eliminate_list([cell(X,Y)|T]) :-
    (not(eliminated(X,Y)), assert(eliminated(X,Y)), !; true),
    eliminate_list(T), !.

cell_in_row_range(cell(_,Y), range(Min, Max)) :- Y > Min, Y < Max.
cell_in_col_range(cell(X,_), range(Min, Max)) :- X > Min, X < Max.

get_cells_in_col_range(_, [], []) :- !.
get_cells_in_col_range(range(Min, Max), [cell(X,Y)|T], Result) :-
    get_cells_in_col_range(range(Min, Max), T, L),
    (Y > Min, Y < Max,
     Result = [cell(X,Y)|L], !;
     Result = L).

get_cells_in_row_range(_, [], []) :- !.
get_cells_in_row_range(range(Min, Max), [cell(X,Y)|T], Result) :-
    get_cells_in_row_range(range(Min, Max), T, L),
    (X > Min, X < Max,
     Result = [cell(X,Y)|L], !;
     Result = L).

get_cells_in_row(Y, boundries(Min, Max), L) :-
    findall(cell(X,Y), unlit(X,Y), L1),
    get_cells_in_row_range(range(Min, Max), L1, L).
get_cells_in_col(X, boundries(Min, Max), L) :-
    findall(cell(X,Y), unlit(X,Y), L1),
    get_cells_in_col_range(range(Min, Max), L1, L).

get_wall_nums_in_row(Y, boundries(Min, Max), L) :-
    findall(cell(X,Y), wall_num(X,Y,_), L1),
    get_cells_in_row_range(range(Min, Max), L1, L).

get_wall_nums_in_col(X, boundries(Min, Max), L) :-
    findall(cell(X,Y), wall_num(X,Y,_), L1),
    get_cells_in_col_range(range(Min, Max), L1, L).

get_affected_walls_by_lighting_row(Y, boundries(Min, Max), R) :-
    (size(S,_), Y < S, Yf is Y + 1,
     get_wall_nums_in_row(Yf, boundries(Min, Max), Rf), !; Rf = []),
    (Y > 1, Yb is Y - 1,
     get_wall_nums_in_row(Yb, boundries(Min, Max), Rb), !; Rb = []),
    append(Rf, Rb, Rtmp),
    (X1 is Max, wall_num(X1, Y, _),
     R = [cell(X1, Y)|Rtmp], !; R = Rtmp).

get_affected_walls_by_lighting_col(X, boundries(Min, Max), R) :-
    (size(S,_), X < S, Xf is X + 1,
     get_wall_nums_in_col(Xf, boundries(Min, Max), Rf), !; Rf = []),
    (X > 1, Xb is X - 1,
     get_wall_nums_in_col(Xb, boundries(Min, Max), Rb), !; Rb = []),
    append(Rf, Rb, Rtmp),
    (Y1 is Max, wall_num(X, Y1, _),
     R = [cell(X, Y1)|Rtmp], !; R = Rtmp),
    !.

light_cells([]) :- !.
light_cells([cell(X,Y)|_]) :- retract(unlit(X,Y)), fail. %% fall through
light_cells([_|T])         :- light_cells(T).

%% light_line(_, _, [], []).
light_line(cell(X,Y), cell(X1,Y), L, AffectedWalls) :-
    get_row_boundries(cell(X1,Y), boundries(Min, Max)),
    (X > X1, B = boundries(Min, X), !; B = boundries(X, Max)),
    get_cells_in_row(Y, B, L),
    get_affected_walls_by_lighting_row(Y, B, AffectedWalls),
    light_cells(L),
    !.

light_line(cell(X,Y), cell(X,Y1), L, AffectedWalls) :-      % same col
    get_col_boundries(cell(X,Y1), boundries(Min, Max)),
    (Y > Y1, B = boundries(Min, Y), !; B = boundries(Y, Max)),
    get_cells_in_col(X, B, L),
    write(B), nl, write(L), nl, nl,
    get_affected_walls_by_lighting_col(X, B, AffectedWalls),
    light_cells(L),
    !.

light_side_lines(cell(_,Y), cell(X1,Y), L, AffectedWalls) :-
    get_col_boundries(cell(X1, Y), Boundries),
    get_cells_in_col(X1, Boundries, L),
    get_affected_walls_by_lighting_col(X1, Boundries, AffectedWalls),
    light_cells(L),
    !.

light_side_lines(cell(X,_), cell(X,Y1), L, AffectedWalls) :-
    get_row_boundries(cell(X, Y1), Boundries),
    get_cells_in_row(Y1, Boundries, L),
    get_affected_walls_by_lighting_row(Y1, Boundries, AffectedWalls),
    light_cells(L),
    !.

assert_unlit(X,Y) :- unlit(X,Y), !.
assert_unlit(X,Y) :- assert(unlit(X,Y)).

assert_unlit(cell(X,Y)) :- unlit(X,Y), !.
assert_unlit(cell(X,Y)) :- assert(unlit(X,Y)).

assert_light(X,Y) :- light(X,Y), !.
assert_light(X,Y) :- (retract(unlit(X,Y)), !; true), assert(light(X,Y)).
retract_light(X,Y) :- (retract(light(X,Y)), !; true), assert(unlit(X,Y)).

start_lighting_bruteforce([cell(X,Y)|T]) :-
    not(eliminated(X,Y)),
    assert_light(X,Y),
    light_side_lines(cell(-1, Y), cell(X,Y), L1, _),
    light_side_lines(cell(X, -1), cell(X,Y), L2, _),
    findall(cell(Xa,Ya), unlit(Xa,Ya), L),
    (L = [],  !;
     (start_lighting_bruteforce(L), !;
      maplist(assert_unlit, L1),
      maplist(assert_unlit, L2),
      retract_light(X,Y),
      start_lighting_bruteforce(T))).

start_lighting_wall_num_bruteforce([cell(X,Y)|T]) :-
    not(eliminated(X,Y)),
    assert_light(X,Y),
    light_side_lines(cell(-1, Y), cell(X,Y), L1, _),
    light_side_lines(cell(X, -1), cell(X,Y), L2, _),
    findall(cell(X1,Y1), wall_num(X1,Y1,_), L),
    maplist(get_candidate_neighbours, L, L3),
    flatten(L3, L4),
    (L4 = [],  !;
     (start_lighting_wall_num_bruteforce(L4), !;
      maplist(assert_unlit, L1),
      maplist(assert_unlit, L2),
      retract_light(X,Y),
      start_lighting_wall_num_bruteforce(T))).


start_lighting(_, [], []) :- !.
start_lighting(cell(X,Y), [cell(X1,Y1)|T], AffectedWalls) :-
    assert_light(X1,Y1),
    light_line(cell(X,Y), cell(X1,Y1), _, W1),
    light_side_lines(cell(X,Y), cell(X1,Y1), _, W3),
    start_lighting(cell(X,Y), T, W2),
    append(W1, W2, W),
    append(W, W3, AffectedWalls).

solve__handle_cell(cell(X,Y)) :-
    does_wall_num_equal_neighbours(cell(X,Y)),
    get_candidate_neighbours(cell(X,Y), L),
    start_lighting(cell(X,Y), L, W),
    solve__traverse_over_list(W),
    print(W),
    !.
solve__handle_cell(cell(X,Y)) :-
    wall_num(X,Y,0),
    get_candidate_neighbours(cell(X,Y), L),
    eliminate_list(L),
    get_wall_num_neighbours(L, L1),
    delete(L1, cell(X,Y), L2),
    solve__traverse_over_list(L2),
    !.
solve__handle_cell(Cell) :-
    does_wall_num_equal_neighbours_but_1(Cell),
    get_to_be_eliminated_corners(Cell, L),
    eliminate_list(L),
    get_wall_num_neighbours(L, L1),
    solve__traverse_over_list(L1),
    !.
solve__handle_cell(_).   %% just ignore it.

%% get_range
%% get the element before X, and the after in a list.
%% Pre-Yonditions:
%% * L is sorted.
%% * L has values less (and) higher than the target X.
get_range([], _, _) :- fail.
get_range([H|T], X, range(Min,Max)) :-
    H < X,
    get_range(T, X, range(Min,Max)), !.
get_range([Min,Max|_], X, range(Min,Max)) :- Min < X.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% solve
solve__traverse_over_list([]) :- !.
solve__traverse_over_list([H|T]) :-
    solve__handle_cell(H),
    solve__traverse_over_list(T).

solve__clear_solutions :-
    get_wall_num_solutions(Lights, Eliminated, Zeros),
    solve__traverse_over_list(Lights),
    solve__traverse_over_list(Eliminated),
    solve__traverse_over_list(Zeros).

solve__wall_num_bruteforce :-
    findall(cell(X,Y), wall_num(X,Y,_), L),
    maplist(get_candidate_neighbours, L, L1),
    flatten(L1, L2),
    (L2 = [], !; start_lighting_wall_num_bruteforce(L2)).

solve__bruteforce :-
    findall(cell(X,Y), unlit(X,Y), L),
    (L = [], !; start_lighting_bruteforce(L)).

solve :-
    solve__clear_solutions,
    %% solve__eliminated_unlit,
    solve__wall_num_bruteforce,
    solve__bruteforce.


at_least_one_cell_unlit :- unlit(X,Y), is_in_limit(cell(X,Y)).
all_cells_are_lighted :- not(at_least_one_cell_unlit).

sequential_lights_in_row(Y, [X1, X2|_]) :- light(X1, Y), light(X2, Y), !.
sequential_lights_in_row(Y, [_|T]) :- sequential_lights_in_row(Y, T).

assert_no_sequential_lights_in_row(Y) :-
    boundries_in_row(Y, L),
    findall(X, light(X, Y), L1),
    append(L, L1, L2),
    sort(L2, L3),
    not(sequential_lights_in_row(Y, L3)).

no_sequential_lights_in_row(Y, S) :- Y > S, !.
no_sequential_lights_in_row(Y, S) :-
    assert_no_sequential_lights_in_row(Y),
    Y2 is Y + 1, no_sequential_lights_in_row(Y2, S).

no_sequential_lights_in_row :-
    size(S, S),
    no_sequential_lights_in_row(1, S).


sequential_lights_in_col(X, [Y1, Y2|_]) :- light(X, Y1), light(X, Y2), !.
sequential_lights_in_col(X, [_|T]) :- sequential_lights_in_col(X, T).

assert_no_sequential_lights_in_col(X) :-
    boundries_in_col(X, L),
    findall(Y, light(X, Y), L1),
    append(L, L1, L2),
    sort(L2, L3),
    not(sequential_lights_in_col(X, L3)).

no_sequential_lights_in_col(X, S) :- X > S, !.
no_sequential_lights_in_col(X, S) :-
    assert_no_sequential_lights_in_col(X),
    X2 is X + 1, no_sequential_lights_in_col(X2, S).

no_sequential_lights_in_col :-
    size(S, S),
    no_sequential_lights_in_col(1, S).

no_sequential_lights :-
    no_sequential_lights_in_row,
    no_sequential_lights_in_col.

wall_nums_are_satisfied :-
    findall(wall_num(X,Y,Z), wall_num(X,Y,Z), L),
    maplist(is_wall_num_satisfied, L),
    !.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% check if solved.
solved :-
    all_cells_are_lighted,
    no_sequential_lights,
    wall_nums_are_satisfied.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% check if (cell's neighbours) = (wall's number)
does_wall_num_equal_neighbours(cell(X,Y)) :-
    get_candidate_neighbours(cell(X,Y), Neighbours),
    length(Neighbours, Count),
    wall_num(X,Y, Count).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% check if (cell's neighbours) = (wall's number)-1
does_wall_num_equal_neighbours_but_1(cell(X,Y)) :-
    get_candidate_neighbours(cell(X,Y), Neighbours),
    length(Neighbours, Count),
    WallNumber is Count - 1,
    wall_num(X,Y, WallNumber).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% get:
%% 1. walls which has neighbours exactly as its number.
%% 2. walls which has neighbours more than its number *by* 1.
%% 3. zero walls
get_wall_num_solutions(ToLightAround, ToEliminateAround, WallZero) :-
    findall(cell(X,Y), wall_num(X,Y,_), L1),
    filter(does_wall_num_equal_neighbours, L1, ToLightAround),
    filter(does_wall_num_equal_neighbours_but_1, L1, ToEliminateAround),
    findall(cell(X,Y), wall_num(X,Y,0), WallZero).


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Get the boundries of a cell
%% a boundry is the first {wall; wall_num; end-of-board} that
%% a cell encounters in any direciton {left, right, up, down}.
%%
%% Pre-Yonditions:
%% 1. *must* run after `collect-data`.
get_row_boundries(cell(X,Y), boundries(Min, Max)) :-
    boundries_in_row(Y, L),
    get_range(L, X, range(Min, Max)).

get_col_boundries(cell(X,Y), boundries(Min, Max)) :-
    boundries_in_col(X, L),
    get_range(L, Y, range(Min, Max)).


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% spread the light, so that cells becomes `unlit`.
spread_light_over_ranged_col(_, Start, End) :- End < Start, !.
spread_light_over_ranged_col(X, Start, End) :-
    (retract(unlit(X,Start)), !; true),
    NewStart is Start + 1,
    spread_light_over_ranged_col(X, NewStart, End),
    !.
spread_light_over_ranged_col(cell(X,Y)) :-
    get_col_boundries(cell(X,Y), boundries(Min, Max)),
    XStart is Min + 1, XEnd is Max - 1,
    spread_light_over_ranged_col(X, XStart, XEnd).

spread_light_over_ranged_row(_, Start, End) :- End < Start, !.
spread_light_over_ranged_row(Y, Start, End) :-
    (retract(unlit(Start, Y)), !; true),
    NewStart is Start + 1,
    spread_light_over_ranged_row(Y, NewStart, End),
    !.
spread_light_over_ranged_row(cell(X,Y)) :-
    get_row_boundries(cell(X,Y), boundries(Min, Max)),
    YStart is Min + 1, YEnd is Max - 1,
    spread_light_over_ranged_row(Y, YStart, YEnd).

spread_light(C) :-
    spread_light_over_ranged_col(C),
    spread_light_over_ranged_row(C),
    !.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% unlit the board
unlit_board(X, _, S) :- X > S, !.
unlit_board(X, Y, S) :-
    Y > S, X1 is X + 1,
    unlit_board(X1, 1, S), !.
unlit_board(X, Y, S) :-
    (not(unlit(X,Y)), assert(unlit(X,Y)), !; true),
    Y1 is Y + 1,
    unlit_board(X, Y1, S), !.

unlit_board__handle_exceptions([]) :- !.
unlit_board__handle_exceptions([H|T]) :-
    (retract(H), !; true),
    unlit_board__handle_exceptions(T), !.
unlit_board__handle_exceptions :-
    findall(unlit(X, Y), wall(X,Y), L1),
    findall(unlit(X, Y), wall_num(X,Y,_), L2),
    append(L1, L2, L),
    unlit_board__handle_exceptions(L), !.

unlit_board :-
    size(S,S),
    unlit_board(1,1,S),
    unlit_board__handle_exceptions, !.


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% print the board
%%
%% print the cell type: a {light, wall, ...}
print_cell_type(X, Y) :- wall(X, Y), write('W'), !.
print_cell_type(X, Y) :- light(X, Y), write('L'), !.
print_cell_type(X, Y) :- wall_num(X, Y, N), print(N), !.
print_cell_type(X, Y) :- not(unlit(X,Y)), write('*'), !.
print_cell_type(X, Y) :- eliminated(X, Y), write('/'), !.
print_cell_type(X, Y) :- unlit(X, Y), write('_'), !.

%% traverse over the whole board cell by cell
print_board(_, Y, S) :- Y > S, !.
print_board(X, Y, S) :-
    X > S, Y1 is Y + 1,
    nl,
    print_board(1, Y1, S), !.
print_board(X, Y, S) :-
    X =< S, Y =< S,
    print_cell_type(X,Y),
    write(' '),
    X1 is X + 1,
    print_board(X1, Y, S), !.
print_board :-
    size(S,S),
    print_board(1,1,S),
    nl.


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% collect data
%%
%% collect data about `boundries` {wall, wall_num, end-of-board}
%% since they are static, it's faster to store them while starting the game
collect_boundries_in_rows(S, E) :- E < S, !.
collect_boundries_in_rows(S, E) :-
    findall(X, wall(X,S), L1),
    findall(X, wall_num(X,S,_), L2),
    append(L1, L2, L3),
    EOB is E + 1,
    append([0, EOB], L3, L),
    sort(L, SL),
    assert(boundries_in_row(S, SL)),
    NewS is S + 1,
    collect_boundries_in_rows(NewS, E).

collect_boundries_in_cols(S, E) :- E < S, !.
collect_boundries_in_cols(S, E) :-
    findall(Y, wall(S,Y), L1),
    findall(Y, wall_num(S,Y,_), L2),
    append(L1, L2, L3),
    EOB is E + 1,
    append([0, EOB], L3, L),
    sort(L, SL),
    assert(boundries_in_col(S, SL)),
    NewS is S + 1,
    collect_boundries_in_cols(NewS, E).

collect_data :-
    size(S,S),
    collect_boundries_in_cols(1,S),
    collect_boundries_in_rows(1,S).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% init the board. *must* run before every start!
init_board :-
    %% retract_old_data,
    collect_data,
    unlit_board.


%% wall(1, 2).
wall(-1, -1).
%% wall_num(-1, -1, 0).
wall_num(3, 3, 4).
wall_num(1, 1, 0).
%% wall_num(3, 5, 3).

:-
    dynamic
        light/2,
        unlit/2,
        eliminated/2.

odd(X) :- X1 is X mod 2, X1 = 1.
plus(X,Y) :- Y is X + 1.











