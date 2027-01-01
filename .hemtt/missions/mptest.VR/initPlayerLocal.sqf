// MP test, every player: tasks, checks, and the ready signal for the server.
params ["_player"];

// first of all: in an unattended round nothing may hurt the players (fn_scenario.sqf)
if ( missionNamespace getVariable ["mptest_protectPlayers", false] ) then { [] spawn mptest_fnc_protectPlayer };

[] spawn mptest_fnc_taskClient;
if ( !isServer ) then { [] spawn mptest_fnc_runChecks };

// From here on the server may call functions on this client. A joining player's unit is local to the server for the
// first frames: what the server sends before this signal can go to the wrong machine.
_player setVariable ["mptest_clientUp", true, 2];
