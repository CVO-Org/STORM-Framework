#include "..\script_component.hpp"

// shorter than this, it would only be a single frame
#define MIN_DURATION 0.1

/*
* Author: Zorn
* Client: starts one blink. A handler moves the lids every frame until it ends.
*
* Notes:
* - storm_sfx_blink_blink holds the values of the running blink, nil without one.
*
* Arguments:
* 0: Seconds, limited to 0.1..1 <NUMBER>
* 1: How far the lids close, 0..1 <NUMBER>
* 2: How far they are closed at the start, 0..1 <NUMBER>
* 3: How far they stay closed at the end, 0..1. More than 0 for the first blink of a double blink <NUMBER>
* 4: Darkness of the lids, 0..1 <NUMBER>
* 5: Strength of the blur, 0 for none <NUMBER>
* 6: Series the blink belongs to, -1 for a blink on the key <NUMBER> (default: -1)
* 7: First blink of a double blink <BOOL> (default: false)
*
* Return Value:
* None
*
* Example:
* [0.3, 1, 0, 0, 0.9, 1] call storm_sfx_blink_fnc_startBlink
*
* Public: No
*/

params ["_duration", "_depth", "_from", "_until", "_darkness", "_blur", ["_series", -1], ["_double", false]];

if ( !isNil QGVAR(blink) ) exitWith {};

private _closed = CLOSING_MIN + random (CLOSING_MAX - CLOSING_MIN);
GVAR(blink) = createHashMapFromArray [
    ["start",    diag_tickTime],
    ["unit",     player],

    ["duration", (_duration max MIN_DURATION) min MAX_DURATION],
    ["depth",    _depth],
    ["from",     _from],
    ["until",    _until],
    ["closed",   _closed],
    ["opens",    _closed + CLOSED_MIN + random (CLOSED_MAX - CLOSED_MIN)],
    ["darkness", _darkness],
    ["blur",     _blur],
    ["series",   _series],
    ["double",   _double],
    // the squinting changes with every blink, and the lids may still be on their way
    ["squint",   if ( _from > 0 ) then { [] call FUNC(getSquint) } else { [] call FUNC(getLidsNow) }],

    ["handle",   [FUNC(blinkFrame)] call CBA_fnc_addPerFrameHandler]
];
