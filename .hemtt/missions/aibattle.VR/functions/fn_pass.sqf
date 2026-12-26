#include "..\script_macros.hpp"

/*
* Author: Zorn
* A pass: starts the storm, creates all battles, lets them fight at the same time and cleans up.
*
* Arguments:
* 0: Condition: "clear", "skill", "fog" or "both" <STRING>
* 1: Intensity 0..1 <NUMBER>
*
* Return Value:
* All battles were fought under the right condition <BOOL>
*
* Example:
* ["both", 0.5] call aibattle_fnc_pass;
*
* Public: No
*/

// seconds until the storm is there, and until new soldiers have their skills
#define STORM_TIME 10
#define SETTLE_TIME 6

params ["_condition", "_intensity"];

aibattle_condition = _condition;
aibattle_intensity = _intensity;
aibattle_start = nil;
aibattle_bullets = createHashMap;
aibattle_battles = [];
private _ok = true;

if ( _condition != "clear" && { _intensity > 0 } ) then {
    ["aibattle_" + _condition, 0, _intensity] call storm_core_fnc_request;
    uiSleep STORM_TIME;

    // exactly the effects of this condition, nothing else
    private _slots = if ( isNil "storm_core_state" ) then { [] } else { values (storm_core_state get "slots") apply { toLowerANSI (_x select 0) } };
    _slots sort true;
    private _expectedSlots = createHashMapFromArray [["skill", ["ai_skill"]], ["fog", ["fog"]], ["both", ["ai_skill", "fog"]]] get _condition;
    if ( isNil "_expectedSlots" || { _slots isNotEqualTo _expectedSlots } ) then {
        _ok = false;
        ["warning", aibattle_run, format ["condition %1 runs the effects %2", _condition, _slots]] call aibattle_fnc_log;
    };
};

for "_i" from 0 to ((aibattle_options get "battles") - 1) do { aibattle_battles pushBack ([_i] call aibattle_fnc_createBattle) };
uiSleep SETTLE_TIME;

private _units = [];
{ { _units append _x } forEach (_x get "units") } forEach aibattle_battles;
private _groups = [];
{ { _groups append _x } forEach (_x get "groups") } forEach aibattle_battles;

private _expected = (aibattle_options get "battles") * 4 * count SQUAD;
if ( { alive _x } count _units isNotEqualTo _expected ) then {
    _ok = false;
    ["warning", aibattle_run, format ["%1 of %2 soldiers at the start", { alive _x } count _units, _expected]] call aibattle_fnc_log;
};
private _early = { (_x get "groups") params ["_west", "_east"]; (_x get "units") params ["_westUnits", "_eastUnits"];
    _west findIf { private _group = _x; _eastUnits findIf { _group knowsAbout _x > 0 } > -1 } > -1
    || { _east findIf { private _group = _x; _westUnits findIf { _group knowsAbout _x > 0 } > -1 } > -1 }
} count aibattle_battles;
if ( _early > 0 ) then { ["warning", aibattle_run, format ["in %1 battles the enemy was known before the start", _early]] call aibattle_fnc_log };

private _first = _units select 0;
[
    "pass", aibattle_run, str aibattle_pass, _condition, "intensity " + str _intensity, "fog " + str fogParams,
    "aimingAccuracy " + ((_first skill "aimingAccuracy") toFixed 3) + " final " + ((_first skillFinal "aimingAccuracy") toFixed 3),
    "spotDistance " + ((_first skill "spotDistance") toFixed 3) + " final " + ((_first skillFinal "spotDistance") toFixed 3)
] call aibattle_fnc_log;

// --- fight
aibattle_start = time;
{ private _unit = _x; { _unit enableAI _x } forEach ["TARGET", "AUTOTARGET", "PATH"] } forEach _units;
{ _x setCurrentWaypoint [_x, 1] } forEach _groups;

private _fps = 1000;
private _fpsSum = 0;
private _fpsCount = 0;
while { aibattle_battles findIf { !(_x get "over") } > -1 } do {
    sleep 0.25;
    private _now = time - aibattle_start;
    { if !( _x get "over" ) then { [_x, _now] call aibattle_fnc_check } } forEach aibattle_battles;
    _fps = _fps min diag_fps;
    _fpsSum = _fpsSum + diag_fps;
    _fpsCount = _fpsCount + 1;
};
["passDone", aibattle_run, str aibattle_pass, "seconds " + str round (time - aibattle_start), "lowest fps " + str round _fps, "average fps " + str round (_fpsSum / (_fpsCount max 1))] call aibattle_fnc_log;

// --- clean up
aibattle_start = nil;
{ deleteVehicle _x } forEach (allDead + allMissionObjects "WeaponHolderSimulated" + allMissionObjects "GroundWeaponHolder");
[0] call storm_core_fnc_stop;
private _end = diag_tickTime + 20;
waitUntil { uiSleep 0.2; isNil "storm_core_state" || { diag_tickTime > _end } };
if !( isNil "storm_core_state" ) then {
    _ok = false;
    ["warning", aibattle_run, "the storm didn't end"] call aibattle_fnc_log;
};
0 setFog 0;
uiSleep 3;

_ok
