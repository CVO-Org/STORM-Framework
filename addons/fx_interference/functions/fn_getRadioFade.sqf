#include "..\script_component.hpp"

// seconds of three waves. Together they repeat only after a long time, so the signal seems to change by chance
#define WAVE_1 7
#define WAVE_2 11
#define WAVE_3 17

/*
* Author: Zorn
* How far the signal of the radios has faded at this moment. Mostly a little, and now and then fully for a second or two.
*
* Arguments:
* None
*
* Return Value:
* 0 full signal, 1 weakest signal <NUMBER>
*
* Example:
* [] call storm_sfx_interference_fnc_getRadioFade
*
* Public: No
*/

private _time = 360 * diag_tickTime;
private _sum = sin (_time / WAVE_1) + sin (_time / WAVE_2) + sin (_time / WAVE_3);

(linearConversion [-2.5, 2.5, _sum, 0, 1, true]) ^ 2
