#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: takes the list of trees from the server and starts the loop that keeps the particle sources.
*
* Arguments:
* 0: [tree, effect preset, intensity, kind] for each tree <ARRAY>
*
* Return Value:
* None
*
* Example:
* [[]] call storm_sfx_leaves_fnc_receiveTrees
*
* Public: No
*/

params ["_list"];

GVAR(trees) = _list;

if ( isNil QGVAR(clientHandle) ) then {
    if ( _list isEqualTo [] ) exitWith { GVAR(trees) = nil };
    GVAR(sources) = createHashMap;
    GVAR(clientHandle) = [FUNC(clientTick), CLIENT_TICK] call CBA_fnc_addPerFrameHandler;
};

if ( !isNil QGVAR(clientHandle) ) then { [] call FUNC(clientTick) };
