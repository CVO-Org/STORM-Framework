#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: ends a fire of storm_sfx_lightning_fnc_burn, or only its flames and light. Nothing happens if it is out already.
*
* Arguments:
* 0: Light of the fire <OBJECT>
* 1: Also the embers and the smoke <BOOL>
*
* Return Value:
* None
*
* Example:
* [storm_sfx_lightning_fires select 0 select 0, true] call storm_sfx_lightning_fnc_extinguish
*
* Public: No
*/

params ["_light", "_isEnd"];

private _index = GETMGVAR(fires,[]) findIf { (_x select 0) isEqualTo _light };
if ( _index < 0 ) exitWith {};

private _sources = GVAR(fires) select _index select 1;
if ( !_isEnd ) exitWith {
    if ( count _sources > 2 ) then { deleteVehicle (_sources deleteAt 2) };
    _light setLightBrightness 0.05;
};

{ deleteVehicle _x } forEach _sources;
deleteVehicle _light;
GVAR(fires) deleteAt _index;
if ( GVAR(fires) isEqualTo [] ) then { GVAR(fires) = nil };
