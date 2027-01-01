// 1: the server decides for everyone. Read by the server when a storm starts or changes, see storm_fx_wind_fnc_apply
[
    QSET(gusts),
    "LIST",
    SETLSTRING(gusts),
    [LSTRING(set_cat_main)],
    [["advanced", "normal"], [LSTRING(set_gusts_advanced), LSTRING(set_gusts_normal)], 0],
    1
] call CBA_fnc_addSetting;
