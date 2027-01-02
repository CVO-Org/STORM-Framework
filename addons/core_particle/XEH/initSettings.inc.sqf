// 0: every player decides for themselves, but server and mission can force it, like any other CBA setting. Particles also hide things, so the
// amount doesn't go down to 0, and for a fair PvP a server has to force both: 100 % and off
[
    QSET(amount),
    "SLIDER",
    SETLSTRING(amount),
    [LSTRING(set_cat_main)],
    [0.1, 1, 1, 0, true],
    0
] call CBA_fnc_addSetting;

[
    QSET(adaptive),
    "CHECKBOX",
    SETLSTRING(adaptive),
    [LSTRING(set_cat_main)],
    true,
    0
] call CBA_fnc_addSetting;
