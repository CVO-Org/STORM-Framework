#include "..\..\script_component.hpp"

/*
* Author: Zorn
* A small line at the top of the screen: storm, step, time left and place. Reads storm_dev_feedback_status twice a second.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* call storm_dev_fnc_feedback_hud;
*
* Public: No
*/

[] spawn {
    waitUntil { !isNull findDisplay 46 };
    private _ctrl = (findDisplay 46) ctrlCreate ["RscStructuredText", -1];
    _ctrl ctrlSetPosition [safeZoneX + safeZoneW * 0.25, safeZoneY + 0.01, safeZoneW * 0.5, 0.06];
    _ctrl ctrlSetBackgroundColor [0, 0, 0, 0.45];
    _ctrl ctrlCommit 0;

    while { true } do {
        private _preset = GVAR(feedback_status) getOrDefault ["preset", ""];
        private _left = round (GVAR(feedback_status) getOrDefault ["left", 0]);
        private _level = call FUNC(feedback_getLevel);
        private _text = switch ( true ) do {
            case ( GVAR(feedback_idle) ): { LLSTRING(feedback_hud_idle) };
            case ( _preset isEqualTo "" ): { "" };
            case ( GVAR(feedback_playing) ): {
                format [LLSTRING(feedback_hud_storm),
                    GVAR(feedback_status) get "index", GVAR(feedback_status) get "total", _preset, round (_level * 100), _left,
                    GVAR(feedback_status) getOrDefault ["view", ""],
                    ["", "  <t color='#ffb000'>" + LLSTRING(feedback_hud_held) + "</t>"] select GVAR(feedback_hold)
                ]
            };
            case ( GVAR(feedback_looking) ): { LLSTRING(feedback_hud_looking) };
            case ( !isNull findDisplay 77100 ): { format [LLSTRING(feedback_hud_rating), _preset] };
            case ( _left > 0 ): { format [LLSTRING(feedback_hud_pause), _left] };
            default { "" };
        };
        private _temperature = ["", call FUNC(feedback_getTemperature)] select (_text isNotEqualTo "" && !GVAR(feedback_idle));
        if ( _temperature isNotEqualTo "" ) then { _text = _text + "  |  " + _temperature };
        _ctrl ctrlSetStructuredText parseText format ["<t align='center' size='0.9'>%1</t>", _text];
        uiSleep 0.5;
    };
};
