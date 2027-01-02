#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: function of the lightning modules.
* - Eden (storm_sfx_lightning_Module): a series of strikes at the module or around it, with the values of its attributes.
* - Zeus (storm_sfx_lightning_Module_Harmless, _Lethal): one strike at the module, or at the object it is attached to.
*   The module is deleted.
*
* Arguments:
* 0: Module <OBJECT>
* 1: Synchronised units <ARRAY>
* 2: Activated <BOOL>
* 3: Effect preset of a single strike, "" for the one of the class <STRING> (default: "")
*
* Return Value:
* None
*
* Example:
* [_logic, [], true] call storm_sfx_lightning_fnc_moduleStrike
*
* Public: No
*/

params ["_logic", "", ["_activated", true], ["_preset", ""]];

if ( !isServer || { !_activated } || { isNull _logic } ) exitWith {};

if ( _preset isEqualTo "" ) then { _preset = getText (configOf _logic >> QGVAR(preset)) };

// Zeus
if ( _preset isNotEqualTo "" ) exitWith {
    private _target = attachedTo _logic;
    if ( isNull _target ) then { _target = _logic };
    [[getPosASL _target, 0] call FUNC(getStrikePoint), _preset] call FUNC(strike);

    // like the one of the game: a module of the mission stays, only one of a Zeus disappears
    if ( objectCurators _logic isNotEqualTo [] || { isText (configOf _logic >> QGVAR(preset)) } ) then { deleteVehicle _logic };
};

// Eden. A trigger that fires again doesn't start a second series next to the first
if ( _logic getVariable [QGVAR(isRunning), false] ) exitWith {};
_logic setVariable [QGVAR(isRunning), true];

private _count = round (_logic getVariable ["Count", 1]);
[
    _logic,
    _logic getVariable ["Preset", QGVAR(NonLethal)],
    [-1, _count] select (_count > 0),
    (_logic getVariable ["Radius", 0]) max 0,
    (_logic getVariable ["Pause", 10]) max 1
] call FUNC(strikeSeries);
