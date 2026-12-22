// 0: every player decides for themselves, but server and mission can force it, like any other CBA setting
[
    QSET(strength),
    "SLIDER",
    SETLSTRING(strength),
    [LSTRING(set_cat_main)],
    [0, 1, 1, 0, true],
    0
] call CBA_fnc_addSetting;
