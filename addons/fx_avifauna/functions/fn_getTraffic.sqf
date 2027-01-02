#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: returns whether a vehicle with its engine on or a low aircraft is near a place, within the distances of the causes
* "vehicle" and "aircraft" times the setting "Sensitivity".
*
* Arguments:
* 0: Position ASL <ARRAY>
*
* Return Value:
* [cause in lower case, position ASL of the vehicle, points], empty if there is none <ARRAY>
*
* Example:
* [getPosASL player] call storm_fx_avifauna_fnc_getTraffic
*
* Public: No
*/

params ["_position"];

private _sensitivity = ([] call FUNC(getValues)) get "sensitivity";
if ( _sensitivity <= 0 ) exitWith { [] };

private _causes = ([] call FUNC(getConfig)) get "causes";
private _ground = ASLToAGL _position;
_ground set [2, 0];

private _vehicle = _causes get "vehicle";
private _vehicles = _ground nearEntities [["LandVehicle", "Ship"], (_vehicle get "distance") * _sensitivity];
// a static weapon has no engine
private _index = _vehicles findIf { isEngineOn _x && { !(_x isKindOf "StaticWeapon") } };
if ( _index >= 0 ) exitWith { ["vehicle", getPosASL (_vehicles select _index), (_vehicle get "points") * _sensitivity] };

private _aircraft = _causes get "aircraft";
_vehicles = _ground nearEntities [["Air"], (_aircraft get "distance") * _sensitivity];
_index = _vehicles findIf { isEngineOn _x && { !(_x isKindOf "ParachuteBase") } && { ((getPosATL _x) select 2) < _aircraft get "height" } };
if ( _index >= 0 ) exitWith { ["aircraft", getPosASL (_vehicles select _index), (_aircraft get "points") * _sensitivity] };

[]
