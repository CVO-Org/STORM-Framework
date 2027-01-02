/*
* Author: Zorn
* What this client knows and shows of the birds of fx_avifauna, for the bird part of the scenario (mptest_fnc_scenarioBirds).
*
* Arguments:
* 0: "read", "start" (also notes every take-off from now on), "frames", "tree" or "remove" <STRING> (default: "read")
* 1: For "read": numbers of the slots whose calls are worked out <ARRAY>. For "tree": the object <OBJECT> (default: 0)
*
* Return Value:
* "frames": [frames per second since the last call with "frames"].
* Otherwise: [take-offs it was told of as [name, revision, pattern], flocks it knows as [name, value], its mission time,
* flocks it shows as [name, birds that exist, birds of the flock, where the flock is by its own count ASL, middle of its birds
* ASL], calls of the slots, the birds are moved in every frame, the client part runs, birds that exist and belong to no flock
* any more, birds that are no crow of this machine] <ARRAY>
*
* Example:
* ["read", [100, 101]] call mptest_fnc_birdsClient;
*
* Public: No
*/

params [ ["_mode", "read", [""]], ["_argument", 0] ];

if ( _mode isEqualTo "frames" ) exitWith {
    private _last = missionNamespace getVariable ["mptest_birdsFrames", [diag_frameNo, diag_tickTime]];
    mptest_birdsFrames = [diag_frameNo, diag_tickTime];
    [(diag_frameNo - (_last select 0)) / ((diag_tickTime - (_last select 1)) max 0.001)]
};

if ( _mode isEqualTo "start" ) then {
    mptest_birdsTakeOffs = [];
    if ( isNil "mptest_birdsHandler" ) then {
        mptest_birdsHandler = ["storm_fx_avifauna_takeOff", {
            params ["_name", "_value"];
            mptest_birdsTakeOffs pushBack [_name, _value select 0, (_value select 6) param [0, ""]];
        }] call CBA_fnc_addEventHandler;
    };
};

// the public functions, from a client
if ( _mode isEqualTo "tree" ) then { [_argument, "pair"] call storm_fx_avifauna_fnc_addTree };
if ( _mode isEqualTo "remove" ) then { [[0, 0, 0], 0, true] call storm_fx_avifauna_fnc_removeFlocks };

private _namespace = missionNamespace getVariable ["storm_fx_avifauna_flocks", objNull];
private _names = [];
if ( !isNull _namespace ) then {
    _names = (allVariables _namespace) select { (_x select [0, 6]) isEqualTo "flock_" && { !isNil { _namespace getVariable _x } } };
    _names sort true;
};
private _entries = _names apply { [_x, _namespace getVariable _x] };

private _time = CBA_missionTime;
private _all = missionNamespace getVariable ["storm_fx_avifauna_shows", createHashMap];
private _shown = keys _all;
_shown sort true;
if ( isNil "mptest_birdsSeen" ) then { mptest_birdsSeen = [] };
private _flying = [];
private _shows = _shown apply {
    private _show = _all get _x;
    private _birds = (_show get "birds") select { !isNull _x };
    _flying append _birds;
    { mptest_birdsSeen pushBackUnique _x } forEach _birds;
    private _middle = [0, 0, 0];
    { _middle = _middle vectorAdd (getPosASL _x) } forEach _birds;
    if ( _birds isNotEqualTo [] ) then { _middle = _middle vectorMultiply (1 / count _birds) };
    [
        _x,
        count _birds,
        count (_show get "birds"),
        [_show get "position", _show get "flight", _show get "seed", _time] call storm_fx_avifauna_fnc_getPosition,
        _middle
    ]
};
mptest_birdsSeen = mptest_birdsSeen select { !isNull _x };

private _calls = [];
if ( _argument isEqualType [] ) then {
    { _calls pushBack ([_x, true] call storm_fx_avifauna_fnc_slot) } forEach _argument;
};

[
    missionNamespace getVariable ["mptest_birdsTakeOffs", []],
    _entries,
    _time,
    _shows,
    _calls,
    !isNil "storm_fx_avifauna_showHandler",
    missionNamespace getVariable ["storm_fx_avifauna_isStarted", false],
    count (mptest_birdsSeen - _flying),
    { typeOf _x isNotEqualTo "storm_fx_avifauna_Crow" || { !local _x } } count _flying
]
