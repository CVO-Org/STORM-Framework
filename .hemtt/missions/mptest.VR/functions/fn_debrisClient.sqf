/*
* Author: Zorn
* Records the falling objects of this machine, for the debris scenario.
* Used on the clients (action "debris" of mptest_fnc_scenarioClient) and on the server.
*
* Arguments:
* 0: "start" (starts again with empty lists), "read", "drop" (a dangerous rock, requested by this machine) or "move" (the player) <STRING>
* 1: Position ASL for "drop" and "move" <ARRAY> (default: [])
*
* Return Value:
* 0: Flights: [impact, start, model, size], as everyone should get them <ARRAY>
* 1: Objects that got damage on this machine, once per event <ARRAY>
* 2: Objects of the effect that are in the world right now <NUMBER>
* 3: For each object that lies on the ground: [where it should be, where it is] <ARRAY>
*
* Example:
* ["read"] call mptest_fnc_debrisClient;
*
* Public: No
*/

params [ ["_mode", "read", [""]], ["_position", [], [[]]] ];

if ( _mode isEqualTo "start" ) then {
    mptest_debrisFlights = [];
    mptest_debrisDamages = [];
    if ( isNil "mptest_debrisHandlers" ) then {
        mptest_debrisHandlers = [
            ["storm_sfx_debris_show", {
                params ["_flight"];
                mptest_debrisFlights pushBack (["impact", "start", "model", "size"] apply { _flight get _x });
            }] call CBA_fnc_addEventHandler,
            ["storm_sfx_debris_damage", { mptest_debrisDamages pushBack (_this select 0) }] call CBA_fnc_addEventHandler
        ];
    };
};

if ( _mode isEqualTo "drop" ) then { [_position, "storm_sfx_debris_Rocks_Dangerous"] call storm_sfx_debris_fnc_drop };
if ( _mode isEqualTo "move" ) then { player setPosASL _position };

// phase 2: on the ground. The last seconds don't count, it sinks
private _landed = (missionNamespace getVariable ["storm_sfx_debris_objects", []]) select { (_x get "phase") isEqualTo 2 && { (_x get "end") - CBA_missionTime > 3 } };
[
    missionNamespace getVariable ["mptest_debrisFlights", []],
    missionNamespace getVariable ["mptest_debrisDamages", []],
    { _x getVariable ["storm_sfx_debris_isDebris", false] } count allSimpleObjects [],
    _landed apply { [_x get "flight" get "impact", getPosWorld (_x get "object")] }
]
