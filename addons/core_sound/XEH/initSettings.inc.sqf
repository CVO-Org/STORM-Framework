// 2: every player decides for themselves, server and mission can't force it. Not down to 0, the sounds also cover footsteps
[
    QSET(volume),
    "SLIDER",
    SETLSTRING(volume),
    [LSTRING(set_cat_main)],
    [0.1, 1, 1, 0, true],
    2
] call CBA_fnc_addSetting;
