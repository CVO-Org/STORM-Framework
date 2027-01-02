#include "..\script_component.hpp"

/*
* Author: Zorn
* Puts a flock into one tree, onto an object or at a place, whatever the setting "Birds" says: crows on a church tower, a wreck
* or a pole. Used by the modules, also usable in scripts. Can be called on any machine, the server handles it.
*
* Notes:
* - The flock stays there: it doesn't move by itself, isn't forgotten, and doesn't count for the limits. It still flees from
*   noise and storms, and comes back. It goes when its tree or object is destroyed.
* - The number of birds follows the height of the tree or object. A place is as tall as it is above the ground.
* - A plant has one flock. Calling it again for the same one replaces the first call, and a flock that the server placed there
*   by itself goes.
* - Used to noise, for crows at an airfield or a base: vehicles, aircraft and shots far away never frighten the flock. A shot
*   nearby, a bullet that passes close or an explosion still does.
* - Every Zeus can see and delete the helper object, and the flock goes with it. Without one, the server creates one while there
*   is a Zeus.
* - It can be inside a zone of storm_fx_avifauna_fnc_removeFlocks.
*
* Arguments:
* 0: Tree or object, or position ASL <OBJECT, ARRAY>
* 1: Kind of flock, "group" or "pair", see CfgStorm_Avifauna >> Kinds <STRING> (default: "group")
* 2: Used to noise <BOOL> (default: false)
* 3: Helper object, the flock goes when it is deleted <OBJECT> (default: objNull)
*
* Return Value:
* None
*
* Example:
* [cursorObject, "pair", true] call storm_fx_avifauna_fnc_addTree
*
* Public: Yes
*/

params [ ["_home", objNull, [objNull, []]], ["_kind", "group", [""]], ["_isTame", false, [false]], ["_helper", objNull, [objNull]] ];

if ( !isServer ) exitWith { [QGVAR(addTree), _this] call CBA_fnc_serverEvent };
// a module or a script may call it scheduled
if ( canSuspend ) exitWith { [FUNC(addTree), _this] call CBA_fnc_directCall };

if ( (_home isEqualType objNull && { isNull _home }) || { _home isEqualType [] && { !(_home isEqualTypeArray [0, 0, 0]) } } ) exitWith {
    WARNING("addTree: no tree and no object or position ASL given");
};

_kind = toLowerANSI _kind;
private _config = ([] call FUNC(getConfig)) get "kinds" get _kind;
if ( isNil "_config" ) exitWith { WARNING_1("addTree: there is no kind of flock '%1'",_kind) };

// where the birds sit, and how tall that is
private _perch = if ( _home isEqualType objNull ) then {
    [_home, _config get "perch"] call FUNC(getPerch)
} else {
    [_home, ((_home select 2) - ((getTerrainHeightASL _home) max 0)) max 0]
};

// what lives or sits there already goes, except a flock that flies away for good. A helper that comes again with this call stays
{
    if ( _x get "isRemoved" ) then { continue };
    if ( _helper in (_x get "helpers") ) then { _x set ["helpers", []] };
    [_x] call FUNC(deleteFlock);
} forEach ([_home, true] call FUNC(getFlocks));

private _flock = [_kind, _home, _perch, true] call FUNC(addFlock);
_flock set ["isTame", _isTame];
if ( !isNull _helper ) then {
    _flock set ["helpers", [_helper]];
    [[_helper]] call FUNC(shareHelper);
};
// without a helper of its own it gets one of the server, if there is a Zeus
[] call FUNC(updateHelpers);

INFO_3("Birds at %1: a %2. Used to noise: %3",_home,_kind,_isTame);
