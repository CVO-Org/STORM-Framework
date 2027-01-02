#include "..\script_component.hpp"

// metres from the module in which the nearest plant is taken
#define SEARCH_RADIUS 15

/*
* Author: Zorn
* Function of the modules that put a flock into one tree.
* - Eden (storm_fx_avifauna_Tree): on the server, when the module is activated. A synchronised object comes first, otherwise the
*   plant of the terrain nearest to the module, otherwise the place of the module itself. Kind of flock and "Used to noise" come
*   from the attributes.
* - Zeus (storm_fx_avifauna_Tree_Group, _Pair, _Group_Tame, _Pair_Tame): on the machine of the Zeus. The nearest plant, otherwise
*   the place of the module. The module stays there: when a Zeus deletes it, the flock goes. If a module or a script has put a
*   flock there already, it is taken away together with both modules.
*
* Notes:
* - Only plants that the kind of flock sits in are looked at, of any height, and none that is destroyed.
* - Modules run while the mission is still loading. A flock of Eden comes when the mission runs, so a module that removes flocks
*   at the start of the mission doesn't take it away.
*
* Arguments:
* 0: Module <OBJECT>
* 1: Synchronised units <ARRAY>
* 2: Activated <BOOL>
*
* Return Value:
* None
*
* Example:
* [_logic, [], true] call storm_fx_avifauna_fnc_moduleTree
*
* Public: No
*/

params ["_logic", "", ["_activated", true]];

if ( !local _logic || { !_activated } ) exitWith {};

private _zeusKind = configOf _logic >> QGVAR(kind);
private _isZeus = isText _zeusKind;
private _kind = toLowerANSI ([_logic getVariable ["Kind", "group"], getText _zeusKind] select _isZeus);
private _isTame = [_logic getVariable ["Tame", false], getNumber (configOf _logic >> QGVAR(isTame)) > 0] select _isZeus;

private _synced = (synchronizedObjects _logic) select { !(_x isKindOf "Logic") && { !(_x isKindOf "EmptyDetector") } };
private _home = _synced param [0, objNull];
if ( isNull _home ) then {
    private _types = ([] call FUNC(getConfig)) get "kinds" get _kind get "plants";
    private _plants = (nearestTerrainObjects [getPosATL _logic, _types, SEARCH_RADIUS, true, true]) select { damage _x < 1 };
    _home = _plants param [0, objNull];
};
private _isPlace = isNull _home;
if ( _isPlace ) then { _home = getPosASL _logic };

// Zeus
if ( _isZeus ) exitWith {
    // shows the Zeus which plant it is
    if ( !_isPlace ) then { _logic setPosATL getPosATL _home };
    [QGVAR(toggleTree), [_home, _kind, _isTame, _logic]] call CBA_fnc_serverEvent;
};

// Eden
[{ CBA_missionTime > 0 }, { _this call FUNC(addTree) }, [_home, _kind, _isTame, _logic]] call CBA_fnc_waitUntilAndExecute;
