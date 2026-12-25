#include "..\script_component.hpp"

/*
* Author: Zorn
* Starts the editor in its scenario: the action that opens the dialog, also after a respawn, and the settings of the dialog.
*
* Arguments:
* 0: Start of the scenario: on a terrain without spots the player picks the start position on the map <BOOL> (default: false)
*
* Return Value:
* None
*
* Example:
* [true] call storm_editor_fnc_init
*
* Public: No
*/

params [ ["_scenario", false, [false]] ];

if ( !hasInterface ) exitWith {};

// they stay in uiNamespace when the editor loads another terrain, see "Terrain change" in extras\design\DESIGN.md
if ( isNil { uiNamespace getVariable EDITOR_SETTINGS } ) then {
    private _storms = ["CfgStorm_Presets"] call EFUNC(core,listPresets);
    uiNamespace setVariable [EDITOR_SETTINGS, createHashMapFromArray [
        ["base", (_storms param [0, [""]]) select 0],
        ["name", "myStorm"],
        ["intensity", 0.75],
        ["duration", 60],
        ["live", true],
        ["effect", ""],
        ["values", createHashMap],
        ["active", createHashMap],
        ["tab", "effects"],
        ["prefix", "custom_"],
        // name of the library entry that the dialog holds, see storm_editor_fnc_library
        ["entry", ""],
        // weather before any storm, for "Reset". [overcast, rain, fogParams, wind]
        ["weather", [overcast, rain, fogParams, wind select [0, 2]]]
    ]];
    private _settings = uiNamespace getVariable EDITOR_SETTINGS;
    _settings set ["effects", [_settings get "base"] call FUNC(baseEffects)];
};

[{ !isNull player }, {
    [player] call FUNC(addAction);
    player addEventHandler ["Respawn", { [_this select 0] call FUNC(addAction) }];
    // a terrain without spots: the player picks where to start
    if ( _this && { [] call FUNC(spots) isEqualTo [] } ) then { [false] call FUNC(mapClick) };
}, _scenario] call CBA_fnc_waitUntilAndExecute;
