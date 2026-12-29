#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: every Zeus can see and delete these helper objects, at once. If one is deleted, the leaves of its tree stop on every
* machine. The only place that does this, for the modules and for the helpers that the server creates itself.
*
* Arguments:
* 0: Helper objects <ARRAY>
*
* Return Value:
* None
*
* Example:
* [[_helper]] call storm_sfx_leaves_fnc_shareHelper
*
* Public: No
*/

params ["_helpers"];

{ _x addCuratorEditableObjects [_helpers, false] } forEach allCurators;

{
    _x addEventHandler ["Deleted", {
        // it still exists in this frame. The tick finds out which tree has lost its helper
        [{ if ( !isNil QGVAR(loopHandle) ) then { [] call FUNC(serverTick) } }] call CBA_fnc_execNextFrame;
    }];
} forEach _helpers;
