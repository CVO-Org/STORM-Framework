#include "..\script_component.hpp"

/*
* Author: Zorn
* Function of the modules that remove the flocks around them or on the whole map, see storm_fx_avifauna_fnc_removeFlocks.
* - Eden (storm_fx_avifauna_Remove): on the server, when the module is activated. Radius, how the flocks go and what happens
*   afterwards come from the attributes. "No new flocks while the module exists" makes a place without birds, until a script or
*   a Zeus deletes the module.
* - Zeus (storm_fx_avifauna_Remove_Away, _Instant, _All_Away, _All_Instant): on the machine of the Zeus, with the values of the
*   class. The module stays: no new flock comes until a Zeus deletes it.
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
* [_logic, [], true] call storm_fx_avifauna_fnc_moduleRemove
*
* Public: No
*/

params ["_logic", "", ["_activated", true]];

if ( !local _logic || { !_activated } ) exitWith {};

private _zeusRadius = configOf _logic >> QGVAR(radius);

// Zeus
if ( isNumber _zeusRadius ) exitWith {
    [QGVAR(removeFlocks), [
        getPosASL _logic,
        getNumber _zeusRadius,
        getNumber (configOf _logic >> QGVAR(isInstant)) > 0,
        -1,
        _logic
    ]] call CBA_fnc_serverEvent;
    [objNull, LLSTRING(module_Remove_stays)] call BIS_fnc_showCuratorFeedbackMessage;
};

// Eden. Afterwards: 0 new flocks may come at once, 1 none for a time, 2 none while the module exists
private _afterwards = (round (_logic getVariable ["Afterwards", 2])) max 0 min 2;
[
    getPosASL _logic,
    (_logic getVariable ["Radius", 300]) max 0,
    (_logic getVariable ["Manner", 0]) isEqualTo 1,
    [0, (_logic getVariable ["Time", 600]) max 0, -1] select _afterwards,
    [objNull, _logic] select (_afterwards isEqualTo 2)
] call FUNC(removeFlocks);
