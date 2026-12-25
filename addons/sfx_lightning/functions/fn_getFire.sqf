#include "..\script_component.hpp"

// metres above the ground up to which a strike has hit the ground
#define GROUND_HEIGHT 0.5
// metres from the trunk in which a strike above the ground has hit the tree
#define TREE_DISTANCE 5
// share of the time that full rain takes away
#define RAIN_SHARE 0.7

/*
* Author: Zorn
* Server: decides what a strike sets on fire, and for how long. Grass burns for a while, a tree only glows in its crown and never
* falls. Nothing burns on water, roads, buildings, masts and vehicles.
*
* Notes:
* - Not on snow either, but only a client knows whether it snows, see storm_sfx_lightning_fnc_burn.
*
* Arguments:
* 0: Position of the strike ASL <ARRAY>
* 1: Seconds without rain <NUMBER>
*
* Return Value:
* [FIRE_NONE, FIRE_GROUND or FIRE_TREE, seconds] <ARRAY>
*
* Example:
* [getPosASL player, 45] call storm_sfx_lightning_fnc_getFire
*
* Public: No
*/

params ["_position", "_seconds"];

private _none = [FIRE_NONE, 0];
private _ground = getTerrainHeightASL _position;
if ( _seconds <= 0 || { _ground <= 0 } ) exitWith { _none };

_seconds = _seconds * (1 - RAIN_SHARE * rain);

if ( (_position select 2) - _ground <= GROUND_HEIGHT ) exitWith {
    if ( isOnRoad ASLToAGL _position ) exitWith { _none };
    [FIRE_GROUND, _seconds]
};

private _trees = nearestTerrainObjects [_position, ["TREE"], TREE_DISTANCE, false, true];
if ( _trees findIf { !isObjectHidden _x && { damage _x < 1 } } < 0 ) exitWith { _none };
[FIRE_TREE, _seconds]
