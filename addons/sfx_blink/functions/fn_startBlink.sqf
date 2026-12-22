#include "..\script_component.hpp"

// shorter than this, it would only be a single frame
#define MIN_DURATION 0.1

/*
* Author: Zorn
* Starts a blink: the picture gets dark and blurred, and clear again. Runs every frame until it is over.
*
* Notes:
* - The dark part is a layer of its own that the game removes after 1.5 seconds, whatever happens to the script.
* - Only works while a storm has the effect "blink", which creates the blur.
*
* Arguments:
* 0: Seconds <NUMBER>
* 1: How dark, 0 to 1 <NUMBER>
* 2: Blur <NUMBER>
*
* Return Value:
* None
*
* Example:
* [0.35, 0.9, 2] call storm_sfx_blink_fnc_startBlink
*
* Public: No
*/

params ["_duration", "_darkness", "_blur"];

if ( !isNil QGVAR(blink) ) exitWith {};

// not on the map. The game divides the duration of the layer by the third value, so it has to be 1
QGVAR(layer) cutRsc [QGVAR(Blink), "PLAIN", 1, false];

GVAR(blink) = createHashMapFromArray [
    ["start",    diag_tickTime],
    ["unit",     player],

    ["duration", (_duration max MIN_DURATION) min MAX_DURATION],
    ["darkness", _darkness],
    ["blur",     _blur],

    ["handle",   [FUNC(blinkFrame)] call CBA_fnc_addPerFrameHandler]
];
