#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Moves the rating dialog with the mouse, held at its title. It opens at the same place the next time.
*
* Arguments:
* 0: Display <DISPLAY>
* 1: "start", "move" or "stop" <STRING>
*
* Return Value:
* None
*
* Example:
* [_display, "start"] call storm_dev_fnc_feedback_moveDialog;
*
* Public: No
*/

params ["_display", "_action"];

getMousePosition params ["_mouseX", "_mouseY"];

switch ( _action ) do {
    case "start": {
        (ctrlPosition (_display getVariable QGVAR(feedback_handle))) params ["_x0", "_y0", "_w", "_h"];
        if ( _mouseX < _x0 || { _mouseX > _x0 + _w } || { _mouseY < _y0 } || { _mouseY > _y0 + _h } ) exitWith {};
        _display setVariable [QGVAR(feedback_drag), [_mouseX, _mouseY, +GVAR(feedback_dialogOffset), allControls _display apply { [_x, ctrlPosition _x] }]];
    };
    case "move": {
        (_display getVariable [QGVAR(feedback_drag), []]) params ["_startX", "_startY", "_offset", "_controls"];
        if ( isNil "_controls" ) exitWith {};
        // the title stays on the screen, otherwise nobody can get the dialog back
        private _newX = ((_offset select 0) + _mouseX - _startX) max (-0.6 * safeZoneW) min (0.6 * safeZoneW);
        private _top = _display getVariable QGVAR(feedback_top);
        private _newY = ((_offset select 1) + _mouseY - _startY) max (safeZoneY - _top) min (safeZoneY + safeZoneH - 0.06 - _top);
        private _dx = _newX - (_offset select 0);
        private _dy = _newY - (_offset select 1);
        GVAR(feedback_dialogOffset) = [_newX, _newY];
        {
            _x params ["_ctrl", "_position"];
            _ctrl ctrlSetPosition [(_position select 0) + _dx, (_position select 1) + _dy];
            _ctrl ctrlCommit 0;
        } forEach _controls;
    };
    case "stop": { _display setVariable [QGVAR(feedback_drag), nil] };
};
