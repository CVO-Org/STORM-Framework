#include "..\script_component.hpp"

/*
* Author: Zorn
* A small line at the top of the screen: storm, step, time left and place. Reads storm_feedback_status twice a second.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* call storm_feedback_fnc_hud;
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
        private _preset = GVAR(status) getOrDefault ["preset", ""];
        private _left = round (GVAR(status) getOrDefault ["left", 0]);
        private _level = call FUNC(getLevel);
        private _text = switch ( true ) do {
            case ( GVAR(idle) ): { LLSTRING(hud_idle) };
            case ( _preset isEqualTo "" ): { "" };
            case ( GVAR(playing) ): {
                format [LLSTRING(hud_storm),
                    GVAR(status) get "index", GVAR(status) get "total", _preset, round (_level * 100), _left,
                    GVAR(status) getOrDefault ["view", ""],
                    ["", "  <t color='#ffb000'>" + LLSTRING(hud_held) + "</t>"] select GVAR(hold)
                ]
            };
            case ( GVAR(looking) ): { LLSTRING(hud_looking) };
            case ( !isNull findDisplay 77100 ): { format [LLSTRING(hud_rating), _preset] };
            case ( _left > 0 ): { format [LLSTRING(hud_pause), _left] };
            default { "" };
        };
        private _temperature = ["", call FUNC(getTemperature)] select (_text isNotEqualTo "" && !GVAR(idle));
        if ( _temperature isNotEqualTo "" ) then { _text = _text + "  |  " + _temperature };
        _ctrl ctrlSetStructuredText parseText format ["<t align='center' size='0.9'>%1</t>", _text];
        uiSleep 0.5;
    };
};
