#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: every Zeus can see and delete these helper objects, at once. If one is deleted, its flock goes, or its zone without
* birds ends. The only place that does this, for the modules and for the helpers that the server creates itself.
*
* Arguments:
* 0: Helper objects <ARRAY>
*
* Return Value:
* None
*
* Example:
* [[_helper]] call storm_fx_avifauna_fnc_shareHelper
*
* Public: No
*/

params ["_helpers"];

{ _x addCuratorEditableObjects [_helpers, false] } forEach allCurators;

{
    _x addEventHandler ["Deleted", {
        // it still exists in this frame. The next one finds out which flock has lost its helper
        [{ [] call FUNC(updateHelpers) }] call CBA_fnc_execNextFrame;
    }];
} forEach _helpers;
