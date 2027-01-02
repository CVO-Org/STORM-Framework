#include "..\script_component.hpp"

#define MAX_TRIES 100
// a priority that nobody else uses
#define MARKER_PRIORITY 915300

// the game writes a script error for any other type
#define KNOWN_TYPES ["radialblur", "chromaberration", "wetdistortion", "colorcorrections", "dynamicblur", "filmgrain", "colorinversion", "ssao", "resolution"]

/*
* Author: Zorn
* Creates a post-processing effect with the next free priority.
*
* Notes:
* - If an effect with the same type and priority exists, ppEffectCreate returns its handle, and not -1 as the BI wiki says.
*   STORM would then change and destroy the effect of another mod.
* - The game numbers its handles in the order they are created and never uses a number again. A handle is therefore new if
*   it is higher than the one of a marker that was created right before.
*
* Arguments:
* 0: Effect type <STRING>
* 1: First priority to try <NUMBER>
*
* Return Value:
* Handle, -1 if it failed <NUMBER>
*
* Example:
* ["ColorCorrections", 1530] call storm_core_post_fnc_createHandle
*
* Public: No
*/

params ["_type", "_priority"];

if !( toLowerANSI _type in KNOWN_TYPES ) exitWith { -1 };

private _marker = ppEffectCreate [_type, MARKER_PRIORITY];
private _handle = -1;

for "_i" from 0 to (MAX_TRIES - 1) do {
    private _candidate = ppEffectCreate [_type, _priority + _i];
    if ( _candidate > _marker ) exitWith { _handle = _candidate };
};

ppEffectDestroy _marker;

_handle
