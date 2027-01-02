#include "..\script_component.hpp"

/*
* Author: Zorn
* Returns how many particles of a preset there should be right now, as a share of its full amount.
*
* Notes:
* - intensityStart: nothing below this intensity, then up to the full amount at 1.
* - needsRain: never more than the rain of the moment. Rain needs clouds, and they come late.
* - altitudeMax: leaves and splashes belong to the ground, so there are none around an aircraft above it.
*
* Arguments:
* 0: Effect preset <HASHMAP>
* 1: Intensity, 0..1 <NUMBER>
* 2: Object that the particles follow, objNull for none <OBJECT>
*
* Return Value:
* Share, 0..1 <NUMBER>
*
* Example:
* [_preset, 0.5, player] call storm_core_particle_fnc_getAmount
*
* Public: No
*/

params ["_preset", "_intensity", "_object"];

private _start = _preset get "intensitystart";
private _amount = if ( _start > 0 ) then { ((_intensity - _start) / ((1 - _start) max 0.01)) max 0 } else { _intensity };

if ( (_preset get "needsrain") isEqualTo 1 ) then {
    _amount = if ( rainParams param [15, false] ) then { 0 } else { _amount min rain };
};

private _altitudeMax = _preset get "altitudemax";
if ( _altitudeMax > 0 && { !isNull _object } ) then {
    private _position = getPosASL _object;
    if ( (_position select 2) - ((getTerrainHeightASL _position) max 0) > _altitudeMax ) then { _amount = 0 };
};

_amount
