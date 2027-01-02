// The server decides what is the same for everyone, each player only how much of it they see and hear.
// "Birds", "Amount" and "Sensitivity" are the last link of a chain: a script variable counts before the module of the mission,
// and the module before these settings, see storm_fx_avifauna_fnc_getValues

// Off by default. "On every terrain" gives a terrain without crows a few of them
[
    QSET(mode),
    "LIST",
    SETLSTRING(mode),
    [LSTRING(set_cat_main)],
    [[MODE_OFF, MODE_TERRAIN, MODE_EVERYWHERE], [LSTRING(set_mode_off), LSTRING(set_mode_terrain), LSTRING(set_mode_everywhere)], 0],
    1
] call CBA_fnc_addSetting;

// How many flocks there are, and how often they arrive, move and cross the sky
[
    QSET(amount),
    "SLIDER",
    SETLSTRING(amount),
    [LSTRING(set_cat_main)],
    [0, 2, 1, 0, true],
    1
] call CBA_fnc_addSetting;

// Flocks on the whole map at once, with players near them
[
    QSET(flocksMax),
    "SLIDER",
    SETLSTRING(flocksMax),
    [LSTRING(set_cat_main)],
    [1, 40, 12, 0],
    1
] call CBA_fnc_addSetting;

// Groups of birds that fly near the same group of players at once
[
    QSET(airMax),
    "SLIDER",
    SETLSTRING(airMax),
    [LSTRING(set_cat_main)],
    [1, 10, 3, 0],
    1
] call CBA_fnc_addSetting;

// One modifier for the distances and the fright of all causes
[
    QSET(sensitivity),
    "SLIDER",
    SETLSTRING(sensitivity),
    [LSTRING(set_cat_main)],
    [0, 2, 1, 0, true],
    1
] call CBA_fnc_addSetting;

// How long the birds stay afraid, and so how long they stay away
[
    QSET(quietTime),
    "SLIDER",
    SETLSTRING(quietTime),
    [LSTRING(set_cat_main)],
    [0, 2, 1, 0, true],
    1
] call CBA_fnc_addSetting;

// Crows circle over a place with several dead
[
    QSET(fallen),
    "CHECKBOX",
    SETLSTRING(fallen),
    [LSTRING(set_cat_main)],
    true,
    1
] call CBA_fnc_addSetting;

// Crows circle over players who are down. Off by default, because it gives their position away
[
    QSET(mark),
    "LIST",
    SETLSTRING(mark),
    [LSTRING(set_cat_main)],
    [[0, 1, 2], [LSTRING(set_mark_off), LSTRING(set_mark_unconscious), LSTRING(set_mark_dead)], 0],
    1
] call CBA_fnc_addSetting;

// Crows get uneasy near people, and scold those who shot at them. Off by default, because it gives positions away
[
    QSET(people),
    "LIST",
    SETLSTRING(people),
    [LSTRING(set_cat_main)],
    [[0, 1, 2], [LSTRING(set_people_off), LSTRING(set_people_uneasy), LSTRING(set_people_scolding)], 0],
    1
] call CBA_fnc_addSetting;

// 0: every player decides for themselves, but server and mission can force it, like any other CBA setting
[
    QSET(visible),
    "SLIDER",
    SETLSTRING(visible),
    [LSTRING(set_cat_main)],
    [0, 1, 1, 0, true],
    0
] call CBA_fnc_addSetting;

[
    QSET(volume),
    "SLIDER",
    SETLSTRING(volume),
    [LSTRING(set_cat_main)],
    [0, 1, 1, 0, true],
    0
] call CBA_fnc_addSetting;
