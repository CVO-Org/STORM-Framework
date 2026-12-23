#include "\zrn\storm\addons\main\data\hpp\defineDIKCodes.hpp"

// Blink on purpose: eases irritated eyes a bit. Ctrl + Shift + B, KAT uses Ctrl + Shift + F for its own blink
[
    LLSTRING(set_cat_main), QGVAR(key_blink),
    [LSTRING(key_blink), LSTRING(key_blink_desc)],
    { [] call FUNC(keyBlink) },
    {},
    [DIK_B, [true, true, false]]
] call CBA_fnc_addKeybind;
