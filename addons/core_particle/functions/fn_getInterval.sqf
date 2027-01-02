#include "..\script_component.hpp"

// limits in seconds. A longer interval would only delay the start of a storm, a shorter one hits the particle limit of the game.
// No preset may have less than MIN_INTERVAL: it would look the same from half to full intensity
#define MAX_INTERVAL 1
#define MIN_INTERVAL 0.001

/*
* Author: Zorn
* Calculates the drop interval of a particle source. The number of particles is proportional to the intensity and to
* the client setting for the particle amount, and goes down to a half when the frame rate is low.
*
* Arguments:
* 0: Interval of the effect preset, at intensity 1 <NUMBER>
* 1: Intensity or share of the full amount, 0..1, see storm_core_particle_fnc_getAmount <NUMBER>
*
* Return Value:
* Seconds between two particles. 0 at intensity 0, the game drops nothing then <NUMBER>
*
* Example:
* [0.01, 0.5] call storm_core_particle_fnc_getInterval
*
* Public: No
*/

params ["_interval", "_intensity"];

private _amount = _intensity * SET(amount) * GETMGVAR(fpsFactor,1);
if ( _amount <= 0 ) exitWith { 0 };

((_interval / _amount) min MAX_INTERVAL) max MIN_INTERVAL
