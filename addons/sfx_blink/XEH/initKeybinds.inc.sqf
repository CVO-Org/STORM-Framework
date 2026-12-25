#include "\zrn\storm\addons\main\data\hpp\defineDIKCodes.hpp"

// Blink on purpose: eases irritated eyes a bit. Ctrl + Shift + B, KAT uses Ctrl + Shift + F for its own blink
[
    LLSTRING(set_cat_main), QGVAR(key_blink),
    [LSTRING(key_blink), LSTRING(key_blink_desc)],
    { [] call FUNC(keyBlink) },
    {},
    [DIK_B, [true, true, false]]
] call CBA_fnc_addKeybind;

// Rub the eyes. The same key as "Wipe Goggles" of ACE, Ctrl + Shift + T: CBA runs both, and this one only does something without
// eye protection
[
    LLSTRING(set_cat_main), QGVAR(key_rub),
    [LSTRING(rub), LSTRING(key_rub_desc)],
    { [] call FUNC(rubEyes) },
    {},
    [DIK_T, [true, true, false]]
] call CBA_fnc_addKeybind;
