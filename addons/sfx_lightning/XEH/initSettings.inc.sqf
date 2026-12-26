// 1: the server decides for everyone. Read whenever the module is used, so a change works at once
[
    QSET(vanilla),
    "LIST",
    SETLSTRING(vanilla),
    [LSTRING(set_cat_main)],
    [["", QGVAR(NonLethal), QGVAR(Lethal)], [LSTRING(set_vanilla_original), LSTRING(set_vanilla_harmless), LSTRING(set_vanilla_lethal)], 0],
    1
] call CBA_fnc_addSetting;
