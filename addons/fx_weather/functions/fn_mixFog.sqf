#include "..\script_component.hpp"

/*
* Author: Zorn
* Returns the fog between two others. The density changes evenly, and decay and base altitude follow the fog that is denser.
*
* Notes:
* - With an even change of all three, a new fog would start at sea level and climb up to the players. On a high terrain they would
*   see nothing until shortly before the end.
* - So if there is no fog on one side, decay and base of the other side are used right away.
*
* Arguments:
* 0: From, [density, decay, base altitude] like in fogParams <ARRAY>
* 1: To <ARRAY>
* 2: Part, 0..1 <NUMBER>
*
* Return Value:
* [density, decay, base altitude] <ARRAY>
*
* Example:
* [fogParams, [0.7, 0, 0], 0.5] call storm_fx_weather_fnc_mixFog
*
* Public: No
*/

params ["_from", "_to", "_part"];

if ( _part <= 0 ) exitWith { +_from };
if ( _part >= 1 ) exitWith { +_to };

private _valueFrom = (_from select 0) * (1 - _part);
private _valueTo = (_to select 0) * _part;
private _value = _valueFrom + _valueTo;

private _share = if ( _value > 0 ) then { _valueTo / _value } else { _part };

[
    _value,
    (_from select 1) + ((_to select 1) - (_from select 1)) * _share,
    (_from select 2) + ((_to select 2) - (_from select 2)) * _share
]
