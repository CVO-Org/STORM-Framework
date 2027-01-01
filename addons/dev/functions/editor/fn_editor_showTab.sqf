#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Shows one area on the right of the dialog: the effects, the library or time and place.
*
* Arguments:
* 0: Dialog <DISPLAY>
* 1: "effects", "library" or "place" <STRING>
*
* Return Value:
* None
*
* Example:
* [_display, "library"] call storm_dev_fnc_editor_showTab
*
* Public: No
*/

params [ ["_display", displayNull, [displayNull]], ["_tab", "effects", [""]] ];

if ( isNull _display ) exitWith {};

if !( _tab in ["effects", "library", "place"] ) then { _tab = "effects" };
(uiNamespace getVariable [EDITOR_SETTINGS, createHashMap]) set ["tab", _tab];

{
    _x params ["_name", "_idcs", "_button"];
    { (_display displayCtrl _x) ctrlShow (_name isEqualTo _tab) } forEach _idcs;
    (_display displayCtrl _button) ctrlEnable (_name isNotEqualTo _tab);
} forEach [
    ["effects", IDCS_EFFECTS, IDC_EDITOR_TAB_EFFECTS],
    ["library", IDCS_LIBRARY, IDC_EDITOR_TAB_LIBRARY],
    ["place", IDCS_PLACE, IDC_EDITOR_TAB_PLACE]
];

switch ( _tab ) do {
    // the effects area hides some of its controls itself, depending on the effect
    case "effects": { [_display] call FUNC(editor_showEffect) };
    case "library": { [_display] call FUNC(editor_fillLibrary) };
    case "place": { [_display] call FUNC(editor_fillPlace) };
};
