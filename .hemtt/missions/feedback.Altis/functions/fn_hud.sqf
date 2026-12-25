/*
* Author: Zorn
* A small line at the top of the screen: storm, step, time left and place. Reads feedback_status twice a second.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* call feedback_fnc_hud;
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
        private _preset = feedback_status getOrDefault ["preset", ""];
        private _left = round (feedback_status getOrDefault ["left", 0]);
        private _level = call feedback_fnc_getLevel;
        private _text = switch ( true ) do {
            case ( feedback_idle ): { localize "STR_feedback_hud_idle" };
            case ( _preset isEqualTo "" ): { "" };
            case ( feedback_playing ): {
                format [localize "STR_feedback_hud_storm",
                    feedback_status get "index", feedback_status get "total", _preset, round (_level * 100), _left,
                    feedback_status getOrDefault ["view", ""],
                    ["", "  <t color='#ffb000'>" + localize "STR_feedback_hud_held" + "</t>"] select feedback_hold
                ]
            };
            case ( feedback_looking ): { localize "STR_feedback_hud_looking" };
            case ( !isNull findDisplay 77100 ): { format [localize "STR_feedback_hud_rating", _preset] };
            case ( _left > 0 ): { format [localize "STR_feedback_hud_pause", _left] };
            default { "" };
        };
        private _temperature = ["", call feedback_fnc_getTemperature] select (_text isNotEqualTo "" && !feedback_idle);
        if ( _temperature isNotEqualTo "" ) then { _text = _text + "  |  " + _temperature };
        _ctrl ctrlSetStructuredText parseText format ["<t align='center' size='0.9'>%1</t>", _text];
        uiSleep 0.5;
    };
};
