#include "..\script_component.hpp"

/*
* Author: Zorn
* Lets crows circle over a place or over a unit, a vehicle or another object, whatever the setting "Birds" says. Used by the
* modules, by the crows over the fallen and over players who are down, and usable in scripts. Can be called on any machine,
* the server handles it.
*
* Notes:
* - The crows come in from far away, circle, and fly to a plant nearby when their time is over, when the object is deleted,
*   or when storm_fx_avifauna_fnc_removeCircle says so. There they are a flock like any other. Without a plant they leave.
* - Over an object the circle follows the object.
* - A shot, a bullet or an explosion drives them away like any flock, to a plant or out of the area, and that ends the
*   circle. A storm that birds flee from drives them out of the area.
* - A place or an object has one circle. Calling it again for the same one goes on with the same crows, and with the new
*   time and helper.
* - The crows don't count for "Flocks at most" and "Flocks in the air at most", and they can circle inside a zone of
*   storm_fx_avifauna_fnc_removeFlocks.
* - Every Zeus can see and delete the helper object, and the circle ends with it. Without one, the server creates one while
*   there is a Zeus.
*
* Arguments:
* 0: Unit, vehicle or other object, or position ASL <OBJECT, ARRAY>
* 1: Birds, 0 for 6 to 12 by chance, see CfgStorm_Avifauna >> Circle <NUMBER> (default: 0)
* 2: Seconds, 0 for 10 to 20 minutes by chance, -1 until it is removed or the object is gone <NUMBER> (default: 0)
* 3: Helper object, the circle ends when it is deleted <OBJECT> (default: objNull)
* 4: What it is for: "script", "module", "fallen" or "mark" <STRING> (default: "script")
*
* Return Value:
* On the server the flock, see storm_fx_avifauna_fnc_addFlock, empty if there is none. Nothing on another machine <HASHMAP>
*
* Example:
* [getPosASL player, 8, 300] call storm_fx_avifauna_fnc_addCircle
*
* Public: Yes
*/

params [
    ["_target", objNull, [objNull, []]],
    ["_count", 0, [0]],
    ["_seconds", 0, [0]],
    ["_helper", objNull, [objNull]],
    ["_cause", "script", [""]]
];

if ( !isServer ) exitWith { [QGVAR(addCircle), _this] call CBA_fnc_serverEvent };
// a module or a script may call it scheduled
if ( canSuspend ) exitWith { [FUNC(addCircle), _this] call CBA_fnc_directCall };

if ( (_target isEqualType objNull && { isNull _target }) || { _target isEqualType [] && { !(_target isEqualTypeArray [0, 0, 0]) } } ) exitWith {
    WARNING("addCircle: no object and no position ASL given");
    createHashMap
};

private _config = ([] call FUNC(getConfig)) get "circle";
private _time = CBA_missionTime;

if ( _seconds isEqualTo 0 ) then { _seconds = (_config get "timemin") + random ((_config get "timemax") - (_config get "timemin")) };
private _timeEnd = [-1, _time + _seconds] select (_seconds > 0);

// the crows that circle there already go on
private _flock = ([_target] call FUNC(getCircles)) param [0, createHashMap];
if ( count _flock > 0 ) exitWith {
    private _circle = _flock get "circle";
    _circle set ["timeEnd", _timeEnd];
    _circle set ["cause", _cause];
    if ( !isNull _helper && { !(_helper in (_flock get "helpers")) } ) then {
        [_flock] call FUNC(removeHelper);
        _flock set ["helpers", [_helper]];
        [[_helper]] call FUNC(shareHelper);
    };
    _flock
};

if ( _count <= 0 ) then { _count = (_config get "countmin") + floor random ((_config get "countmax") - (_config get "countmin") + 1) };
private _height = (_config get "heightmin") + random ((_config get "heightmax") - (_config get "heightmin"));
private _centre = if ( _target isEqualType objNull ) then { getPosASL _target } else { +_target };

// a group without a plant. It is kept like the flock of a bird tree until it has one
_flock = ["group", _centre, [_centre vectorAdd [0, 0, _height], _height], true] call FUNC(addFlock);
_flock set ["count", (round _count) max 1];
_flock set ["circle", createHashMapFromArray [
    ["target",   _target],
    ["timeEnd",  _timeEnd],
    ["cause",    _cause],
    ["height",   _height],
    ["timeSent", _time]
]];
if ( !isNull _helper ) then {
    _flock set ["helpers", [_helper]];
    [[_helper]] call FUNC(shareHelper);
};

private _from = AGLToASL ((ASLToAGL _centre) getPos [_config get "arrivedistance", random 360]);
_from set [2, ((getTerrainHeightASL _from) max 0) + (_config get "arriveheight")];
[_flock, _from] call FUNC(sendCircle);

// without a helper of its own it gets one of the server, if there is a Zeus
[] call FUNC(updateHelpers);

INFO_3("Crows circle over %1: %2 birds, for: %3",_target,_flock get "count",_cause);
_flock
