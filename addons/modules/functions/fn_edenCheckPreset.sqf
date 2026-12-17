#include "..\script_component.hpp"

/*
* Author: Zorn
* Editor: shows a message if something in a module for an effect preset can't be used.
* The game also calls this when a module is moved. The message only comes back when the preset has changed.
*
* Arguments:
* 0: Module <OBJECT>
*
* Return Value:
* None
*
* Example:
* [_logic] call storm_modules_fnc_edenCheckPreset
*
* Public: No
*/

params ["_logic"];

private _input = [_logic] call FUNC(readPreset);
if ( (_logic getVariable [QGVAR(checked), []]) isEqualTo _input ) exitWith {};
_logic setVariable [QGVAR(checked), _input];

private _all = [] call FUNC(addPresets);
private _index = _all findIf { (_x select 0) isEqualTo _logic };
if ( _index isEqualTo -1 ) exitWith {};

[((_all select _index) select 1) joinString "<br/>", MESSAGE_WARNING, MESSAGE_TIME] call BIS_fnc_3DENNotification;
