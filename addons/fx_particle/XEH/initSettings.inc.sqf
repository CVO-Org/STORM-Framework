// 2: every player decides for themselves, server and mission can't force it. Not down to 0, dust and snow also hide things
[
    QSET(amount),
    "SLIDER",
    SETLSTRING(amount),
    [LSTRING(set_cat_main)],
    [0.1, 1, 1, 0, true],
    2
] call CBA_fnc_addSetting;

[
    QSET(adaptive),
    "CHECKBOX",
    SETLSTRING(adaptive),
    [LSTRING(set_cat_main)],
    true,
    2
] call CBA_fnc_addSetting;
