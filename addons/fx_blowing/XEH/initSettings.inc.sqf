// Background: streamers without a storm, whenever the wind is strong enough. The mission knows what lies on the ground of its terrain. The
// server decides, so it is the same for everyone
[
    QSET(background),
    "LIST",
    SETLSTRING(background),
    [LSTRING(set_cat_main)],
    [
        ["", QGVAR(SandStreamers), QGVAR(SnowStreamers)],
        [LSTRING(set_background_off), LSTRING(set_background_sand), LSTRING(set_background_snow)],
        0
    ],
    1,
    { if ( isServer ) then { [STREAMERS] call EFUNC(core_placement,startLoop) } }
] call CBA_fnc_addSetting;
