// MP test, server: respawn point, state of the player tasks, checks, unattended scenario.
private _base = [1704, 5180, 0];
private _marker = createMarker ["respawn_west", _base];
_marker setMarkerType "respawn_inf";

// Every client asks once for the whole lists of places, when it joins. Another line of the same client: it has missed a change, or got no
// answer within 10 s
mptest_listRequests = createHashMap;
["storm_core_placement_request", {
    params ["_owner"];
    private _count = (mptest_listRequests getOrDefault [_owner, 0]) + 1;
    mptest_listRequests set [_owner, _count];
    private _names = (allPlayers select { owner _x isEqualTo _owner }) apply { name _x };
    ["N02", "INFO", format ["whole lists of places | client with owner %1 (%2) asks, time no. %3", _owner, _names, _count]] call mptest_fnc_log;
}] call CBA_fnc_addEventHandler;

[] spawn mptest_fnc_taskServer;
[] spawn mptest_fnc_runChecks;

// unattended round with two clients (tools\mptest-local.ps1)
if ( fileExists "scenario.txt" ) then { [] spawn mptest_fnc_scenario };
