#include "..\script_component.hpp"

// the loop of core runs once per second, so there can't be more strikes
#define INTERVAL_SHORTEST 1

/*
* Author: Zorn
* Calculates the average time between two strikes. The number of strikes changes evenly with the intensity, not the time between
* them: half the intensity is about half the strikes.
*
* Arguments:
* 0: Values of the effect preset <HASHMAP>
* 1: Intensity, 0..1 <NUMBER>
*
* Return Value:
* Seconds <NUMBER>
*
* Example:
* [_values, 0.5] call storm_sfx_lightning_fnc_getInterval
*
* Public: No
*/

params ["_values", "_intensity"];

private _rateFull = 1 / ((_values get "intervalmin") max INTERVAL_SHORTEST);
private _rateLow  = 1 / ((_values get "intervalmax") max INTERVAL_SHORTEST);

1 / linearConversion [0, 1, _intensity, _rateLow, _rateFull, true]
