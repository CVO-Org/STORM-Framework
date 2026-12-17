// every player decides for themselves, but server and mission can force it, like any other CBA setting
[
    QSET(compass),
    "CHECKBOX",
    SETLSTRING(compass),
    [LSTRING(set_cat_main)],
    true,
    0
] call CBA_fnc_addSetting;
