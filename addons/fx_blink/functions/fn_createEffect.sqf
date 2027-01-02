#include "..\script_component.hpp"

#define MAX_TRIES 100
// a priority that nobody else uses
#define MARKER_PRIORITY 915301

/*
* Author: Zorn
* Creates a post-processing effect, turned off. Also works with night vision.
*
* Notes:
* - If an effect with the same type and priority exists, ppEffectCreate returns its handle, and not -1 as the BI wiki says.
*   STORM would then change and destroy the effect of another mod.
* - The game never uses the number of a handle again. A handle is therefore new if it is higher than the one of a marker
*   that was created right before.
*
* Arguments:
* 0: Type <STRING>
* 1: Priority. If it is taken, the next free one <NUMBER>
*
* Return Value:
* Handle, -1 if it failed <NUMBER>
*
* Example:
* ["DynamicBlur", 440] call storm_sfx_blink_fnc_createEffect
*
* Public: No
*/

params ["_type", "_priority"];

private _marker = ppEffectCreate [_type, MARKER_PRIORITY];
private _handle = -1;

for "_i" from 0 to (MAX_TRIES - 1) do {
    private _candidate = ppEffectCreate [_type, _priority + _i];
    if ( _candidate > _marker ) exitWith { _handle = _candidate };
};

ppEffectDestroy _marker;

_handle ppEffectForceInNVG true;
_handle ppEffectEnable false;

_handle
