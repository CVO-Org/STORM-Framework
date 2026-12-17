#include "..\script_component.hpp"

/*
* Author: Zorn
* Adds the effect presets of all preset modules to core, if they aren't there yet.
*
* - Mission: on the server. Every storm module calls this before its request, so the order of the modules doesn't matter.
* - Editor: makes the whole list new, because names and values can change at any time.
*
* Arguments:
* None
*
* Return Value:
* Modules with something that can't be used: [module, texts]. Only in the editor, in the mission it goes to the log <ARRAY>
*
* Example:
* [] call storm_modules_fnc_addPresets
*
* Public: No
*/

if ( !is3DEN && { !isServer } ) exitWith { [] };

private _logics = if ( is3DEN ) then {
    EGVAR(core,addedPresets) = nil;
    (all3DENEntities select 3) select { _x isKindOf QGVAR(PresetBase) }
} else {
    (entities QGVAR(PresetBase)) select { !(_x getVariable [QGVAR(added), false]) }
};

private _result = [];
{
    private _logic = _x;
    ([_logic] call FUNC(readPreset)) params ["_name", "_base", "_values", "_problems"];

    if ( is3DEN ) then {
        // a new module has no name yet, that isn't worth a message
        if ( _name isEqualTo "" ) then { continue };
    } else {
        _logic setVariable [QGVAR(added), true];
        { WARNING_2("Module for effect preset '%1': %2",_name,_x) } forEach _problems;
    };

    // logs the reason itself
    if !( [_name, _base, _values] call EFUNC(core,addEffectPreset) ) then { _problems pushBack format [LLSTRING(problem_name), _name] };

    if ( is3DEN && { _problems isNotEqualTo [] } ) then { _result pushBack [_logic, _problems] };
} forEach _logics;

_result
