#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: tears in irritated eyes, the picture gets soft and swims a bit. Called by the timer, changes smoothly until its next run.
*
* Arguments:
* 0: How wet the eyes are, 0 not at all, 1 most <NUMBER>
*
* Return Value:
* None
*
* Example:
* [0.5] call storm_sfx_blink_fnc_showTears
*
* Public: No
*/

params ["_wetness"];

if ( isNil QGVAR(tearsHandle) ) exitWith {};

if ( _wetness <= 0 ) exitWith { GVAR(tearsHandle) ppEffectEnable false };

GVAR(tearsHandle) ppEffectEnable true;
GVAR(tearsHandle) ppEffectAdjust [
    TEARS_BLUR * _wetness,
    // top and bottom of the screen: tears collect at the lower lid
    0.6 * _wetness, _wetness,
    // speed and size of the waves: slow and small, so that it looks like water and nobody gets seasick
    1.2, 0.9, 0.8, 0.6,
    TEARS_WAVES * _wetness, TEARS_WAVES * _wetness, TEARS_WAVES * _wetness, TEARS_WAVES * _wetness,
    0.5, 0.3, 10, 6
];
GVAR(tearsHandle) ppEffectCommit TICK;
