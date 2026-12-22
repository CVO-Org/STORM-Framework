#include "..\script_component.hpp"

/*
* Author: Zorn
* Stops the status of the dialog. The storm and a pending Live request go on.
*
* Arguments:
* 0: Dialog <DISPLAY>
*
* Return Value:
* None
*
* Example:
* [_display] call storm_editor_fnc_onUnload
*
* Public: No
*/

if ( !isNil QGVAR(statusHandle) ) then {
    [GVAR(statusHandle)] call CBA_fnc_removePerFrameHandler;
    GVAR(statusHandle) = nil;
};
