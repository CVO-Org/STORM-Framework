/*
* Author: Zorn
* Records the lightning strikes of this machine, for the lightning scenario.
* Used on the clients (action "lightning" of mptest_fnc_scenarioClient) and on the server.
*
* Arguments:
* 0: "start" (starts again with empty lists), "read", "strike" (a lethal strike, requested by this machine) or "move" (the player) <STRING>
* 1: Position ASL for "strike" and "move" <ARRAY> (default: [])
*
* Return Value:
* 0: Strikes: arguments of the event, as everyone should get them <ARRAY>
* 1: Objects that got damage on this machine, once per event <ARRAY>
* 2: Bolts and lights that are there right now <NUMBER>
*
* Example:
* ["read"] call mptest_fnc_lightningClient;
*
* Public: No
*/

params [ ["_mode", "read", [""]], ["_position", [], [[]]] ];

if ( _mode isEqualTo "start" ) then {
    mptest_lightningStrikes = [];
    mptest_lightningDamages = [];
    [] call storm_core_fnc_clearMarks;
    if ( isNil "mptest_lightningHandlers" ) then {
        mptest_lightningHandlers = [
            ["storm_sfx_lightning_show",   { mptest_lightningStrikes pushBack +_this }] call CBA_fnc_addEventHandler,
            ["storm_sfx_lightning_damage", { mptest_lightningDamages pushBack (_this select 0) }] call CBA_fnc_addEventHandler
        ];
    };
};

if ( _mode isEqualTo "strike" ) then { [_position, "storm_sfx_lightning_Lethal"] call storm_sfx_lightning_fnc_strike };
if ( _mode isEqualTo "move" ) then { player setPosASL _position };

// the light of a fire stays for minutes, that's right
private _fires = (missionNamespace getVariable ["storm_sfx_lightning_fires", []]) apply { _x select 0 };
private _objects = (allMissionObjects "Lightning1_F" + allMissionObjects "Lightning2_F" + allMissionObjects "#lightpoint") - _fires;
[
    missionNamespace getVariable ["mptest_lightningStrikes", []],
    missionNamespace getVariable ["mptest_lightningDamages", []],
    count _objects,
    (missionNamespace getVariable ["storm_core_marks", []]) apply { getPosASL (_x select 0) }
]
