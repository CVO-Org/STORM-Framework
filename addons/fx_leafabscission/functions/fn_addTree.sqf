#include "..\script_component.hpp"

/*
* Author: Zorn
* Gives one tree falling leaves, with or without a storm and whatever the wind does. Used by the modules,
* also usable in scripts. Can be called on any machine, the server handles it.
*
* Notes:
* - A tree can only have one preset. Calling it again for the same tree replaces the first call.
* - Works for trees of the terrain and for placed trees and bushes.
* - The tree loses its leaves when it is destroyed, its time is up or the helper object is deleted.
* - Every Zeus can see and delete the helper object. Without one, the server creates one while there is a Zeus.
*
* Arguments:
* 0: Tree <OBJECT>
* 1: Effect preset <STRING> (default: "storm_fx_leafabscission_Wind")
* 2: Intensity, 0..1 <NUMBER> (default: 1)
* 3: Seconds, -1 until the mission ends <NUMBER> (default: -1)
* 4: Helper object, the leaves stop when it is deleted <OBJECT> (default: objNull)
*
* Return Value:
* None
*
* Example:
* [cursorObject, "storm_fx_leafabscission_Wind", 0.5, 600] call storm_fx_leafabscission_fnc_addTree
*
* Public: Yes
*/

params [ ["_tree", objNull, [objNull]], ["_name", QGVAR(Wind), [""]], ["_intensity", 1, [0]], ["_duration", -1, [0]], ["_helper", objNull, [objNull]] ];

if ( !isServer ) exitWith { [QGVAR(addTree), _this] call CBA_fnc_serverEvent };

if ( isNull _tree ) exitWith { WARNING("addTree: no tree given") };
if ( count ([_name] call FUNC(getValues)) isEqualTo 0 ) exitWith {};

private _timeEnd = [-1, CBA_missionTime + _duration] select (_duration >= 0);

// once here, not every tick: a bush of the terrain drops small leaves. A module asks for this plant, so a palm drops leaves too
private _isBush = _tree in nearestTerrainObjects [getPosATL _tree, ["BUSH"], 3, false, true];
private _kind = [_tree, _isBush] call FUNC(getKind);
if ( _kind isEqualTo "none" ) then { _kind = ["leaves", "bush"] select _isBush };

if ( isNil QGVAR(fixed) ) then { GVAR(fixed) = [] };
private _helpers = [[_helper], []] select (isNull _helper);
{
    if ( (_x select 0) isEqualTo _tree && { (_x select 5) isNotEqualTo _helpers } ) then { [_x] call FUNC(removeHelper) };
} forEach GVAR(fixed);
GVAR(fixed) = GVAR(fixed) select { (_x select 0) isNotEqualTo _tree };
GVAR(fixed) pushBack [_tree, _name, _intensity max 0 min 1, _timeEnd, _kind, _helpers];

if ( !isNull _helper ) then { [[_helper]] call FUNC(shareHelper) };

// asked for by name: an earlier deleted helper of this tree doesn't count any more
GETMGVAR(blocked,createHashMap) deleteAt str getPosWorld _tree;

INFO_3("Leaves on %1: preset '%2' for %3 s",_tree,_name,_duration);
[PLACES] call EFUNC(core_placement,startLoop);
