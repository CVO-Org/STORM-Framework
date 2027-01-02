#include "..\script_component.hpp"

if ( !hasInterface || { isNil "ace_interact_menu_fnc_addActionToClass" } ) exitWith {};

// next to "Wipe Goggles" of ACE
private _action = [
    QGVAR(rubEyes), LLSTRING(rub), "",
    { [] call FUNC(rubEyes) },
    { [] call FUNC(canRub) }
] call ace_interact_menu_fnc_createAction;
["CAManBase", 1, ["ACE_SelfActions", "ACE_Equipment"], _action, true] call ace_interact_menu_fnc_addActionToClass;
