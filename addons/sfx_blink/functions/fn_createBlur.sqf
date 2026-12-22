#include "..\script_component.hpp"

// next to the blur of fx_post
#define PRIORITY 440
#define MAX_TRIES 100
// a priority that nobody else uses
#define MARKER_PRIORITY 915301

/*
* Author: Zorn
* Creates the blur for the blinks, turned off. Also works with night vision.
*
* Notes:
* - If an effect with the same type and priority exists, ppEffectCreate returns its handle, and not -1 as the BI wiki says.
*   STORM would then change and destroy the effect of another mod.
* - The game never uses the number of a handle again. A handle is therefore new if it is higher than the one of a marker
*   that was created right before.
*
* Arguments:
* None
*
* Return Value:
* Handle, -1 if it failed <NUMBER>
*
* Example:
* [] call storm_sfx_blink_fnc_createBlur
*
* Public: No
*/

private _marker = ppEffectCreate ["DynamicBlur", MARKER_PRIORITY];
private _handle = -1;

for "_i" from 0 to (MAX_TRIES - 1) do {
    private _candidate = ppEffectCreate ["DynamicBlur", PRIORITY + _i];
    if ( _candidate > _marker ) exitWith { _handle = _candidate };
};

ppEffectDestroy _marker;

_handle ppEffectForceInNVG true;
_handle ppEffectEnable false;

_handle
