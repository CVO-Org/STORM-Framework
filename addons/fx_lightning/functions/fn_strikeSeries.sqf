#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: the next strike of a module, and the ones after it. Ends when the module is deleted.
*
* Arguments:
* 0: Module <OBJECT>
* 1: Effect preset <STRING>
* 2: Strikes that are left, -1 without an end <NUMBER>
* 3: Metres around the module <NUMBER>
* 4: Average seconds between two strikes <NUMBER>
*
* Return Value:
* None
*
* Example:
* [_logic, "storm_sfx_lightning_NonLethal", 5, 100, 10] call storm_sfx_lightning_fnc_strikeSeries
*
* Public: No
*/

params ["_logic", "_preset", "_left", "_radius", "_pause"];

if ( isNull _logic ) exitWith {};

// the root spreads them evenly over the circle
private _position = _logic getPos [_radius * sqrt random 1, random 360];
[[_position, 0] call FUNC(getStrikePoint), _preset] call FUNC(strike);

if ( _left isEqualTo 1 ) exitWith { _logic setVariable [QGVAR(isRunning), nil] };

[FUNC(strikeSeries), [_logic, _preset, (_left - 1) max -1, _radius, _pause], _pause * (0.5 + random 1)] call CBA_fnc_waitAndExecute;
