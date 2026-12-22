#include "..\script_component.hpp"

/*
* Author: Zorn
* Shows one area on the right of the dialog: the effects or the library.
*
* Arguments:
* 0: Dialog <DISPLAY>
* 1: "effects" or "library" <STRING>
*
* Return Value:
* None
*
* Example:
* [_display, "library"] call storm_editor_fnc_showTab
*
* Public: No
*/

params [ ["_display", displayNull, [displayNull]], ["_tab", "effects", [""]] ];

if ( isNull _display ) exitWith {};

(uiNamespace getVariable [EDITOR_SETTINGS, createHashMap]) set ["tab", _tab];
private _library = _tab isEqualTo "library";

{ (_display displayCtrl _x) ctrlShow !_library } forEach IDCS_EFFECTS;
{ (_display displayCtrl _x) ctrlShow _library } forEach IDCS_LIBRARY;
// the effects area hides some of its controls itself, depending on the effect
if ( !_library ) then { [_display] call FUNC(showEffect) } else { [_display] call FUNC(fillLibrary) };

(_display displayCtrl IDC_EDITOR_TAB_EFFECTS) ctrlEnable _library;
(_display displayCtrl IDC_EDITOR_TAB_LIBRARY) ctrlEnable !_library;
