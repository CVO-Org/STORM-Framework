// MP test, server: respawn point, state of the player tasks, checks, unattended scenario.
private _base = [1704, 5180, 0];
private _marker = createMarker ["respawn_west", _base];
_marker setMarkerType "respawn_inf";

[] spawn mptest_fnc_taskServer;
[] spawn mptest_fnc_runChecks;

// unattended round with two clients (tools\mptest-local.ps1)
if ( fileExists "scenario.txt" ) then { [] spawn mptest_fnc_scenario };
