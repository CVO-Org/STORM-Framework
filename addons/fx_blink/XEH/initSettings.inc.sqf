// 0: every player decides for themselves, but server and mission can force it, like any other CBA setting
[
    QSET(strength),
    "SLIDER",
    SETLSTRING(strength),
    [LSTRING(set_cat_main)],
    [0, 1, 1, 0, true],
    0
] call CBA_fnc_addSetting;

// Background: irritated eyes in strong wind also without a storm (preset storm_sfx_blink_Wind). Same for everyone
[
    QSET(background),
    "CHECKBOX",
    SETLSTRING(background),
    [LSTRING(set_cat_main)],
    false,
    1,
    { [] call FUNC(startTick) }
] call CBA_fnc_addSetting;
