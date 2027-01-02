// Background: falling leaves without a storm, whenever the wind is strong enough (preset storm_fx_leafabscission_Wind). The server decides, so it is the same for everyone
[
    QSET(background),
    "CHECKBOX",
    SETLSTRING(background),
    [LSTRING(set_cat_main)],
    false,
    1,
    { if ( isServer ) then { [PLACES] call EFUNC(core_placement,startLoop) } }
] call CBA_fnc_addSetting;

// 0: every player decides for themselves, but server and mission can force it, like any other CBA setting
[
    QSET(strength),
    "SLIDER",
    SETLSTRING(strength),
    [LSTRING(set_cat_main)],
    [0, 1, 1, 0, true],
    0
] call CBA_fnc_addSetting;
