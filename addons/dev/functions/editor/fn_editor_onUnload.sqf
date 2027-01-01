#include "..\..\script_component.hpp"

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
* [_display] call storm_dev_fnc_editor_onUnload
*
* Public: No
*/

if ( !isNil QGVAR(editor_statusHandle) ) then {
    [GVAR(editor_statusHandle)] call CBA_fnc_removePerFrameHandler;
    GVAR(editor_statusHandle) = nil;
};
