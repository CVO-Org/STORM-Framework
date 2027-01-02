#include "..\script_component.hpp"

// at full strength. In a snowstorm the picture is bright already, and with 0.4 nothing was left of it but white
#define BRIGHTNESS 0.22
#define OFFSET 0.03

// seconds
#define RISE 0.03
#define HOLD 0.1
#define FALL 0.4

// below this it isn't visible
#define STRENGTH_MIN 0.05

#define NEUTRAL [1, 1, 0, [0, 0, 0, 0], [1, 1, 1, 1], [0.299, 0.587, 0.114, 0]]

// not one of the usual numbers, see storm_core_post_fnc_createHandle
#define PRIORITY 1580

/*
* Author: Zorn
* Client: the fog around the player lights up for a moment. The light of a strike doesn't change the fog of the game, so by day
* nothing of a strike is visible in it, not even from 100 m.
*
* Notes:
* - storm_fx_lightning_fogFlash is the handle of the effect. It only exists during a flash. A second strike in this time adds nothing.
*
* Arguments:
* 0: Strength, 0..1, see storm_fx_lightning_fnc_getFogFlash <NUMBER>
*
* Return Value:
* None
*
* Example:
* [1] call storm_fx_lightning_fnc_flashFog
*
* Public: No
*/

params ["_strength"];

if ( !hasInterface || { _strength < STRENGTH_MIN } || { !isNil QGVAR(fogFlash) } ) exitWith {};

private _handle = ["ColorCorrections", PRIORITY] call EFUNC(core_post,createHandle);
if ( _handle < 0 ) exitWith {};
GVAR(fogFlash) = _handle;

_handle ppEffectEnable true;
_handle ppEffectAdjust NEUTRAL;
_handle ppEffectCommit 0;
_handle ppEffectAdjust [1 + BRIGHTNESS * _strength, 1, OFFSET * _strength, [0, 0, 0, 0], [1, 1, 1, 1], [0.299, 0.587, 0.114, 0]];
_handle ppEffectCommit RISE;

[{
    params ["_handle"];
    _handle ppEffectAdjust NEUTRAL;
    _handle ppEffectCommit FALL;
}, [_handle], HOLD] call CBA_fnc_waitAndExecute;

[{
    params ["_handle"];
    ppEffectDestroy _handle;
    GVAR(fogFlash) = nil;
}, [_handle], HOLD + FALL] call CBA_fnc_waitAndExecute;
