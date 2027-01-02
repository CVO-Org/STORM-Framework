// 1: the server decides for everyone. Read by the server when a storm starts or changes, see storm_fx_wind_fnc_apply
[
    QSET(gusts),
    "LIST",
    SETLSTRING(gusts),
    [LSTRING(set_cat_main)],
    [["advanced", "normal"], [LSTRING(set_gusts_advanced), LSTRING(set_gusts_normal)], 0],
    1
] call CBA_fnc_addSetting;

// 0: no wind sound, for players who use another mod for it
[
    QSET(volume),
    "SLIDER",
    SETLSTRING(volume),
    [LSTRING(set_cat_main)],
    [0, 2, 1, 0, true],
    2
] call CBA_fnc_addSetting;
