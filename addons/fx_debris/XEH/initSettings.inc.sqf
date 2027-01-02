// 1: the server decides for everyone. Read by the server at every impact
[
    QSET(damage),
    "SLIDER",
    SETLSTRING(damage),
    [LSTRING(set_cat_main)],
    [0, 1, 1, 0, true],
    1
] call CBA_fnc_addSetting;
