/*
* Author: Zorn
* Counts the particles a source really drops. Gives the source small invisible particles that report when they are gone,
* so the source can't be used for anything else afterwards. The drop interval stays as it is.
*
* Arguments:
* 0: Particle source <OBJECT>
* 1: Seconds to count <NUMBER> (default: 4)
* 2: Filled with the position (AGL) of every particle <ARRAY> (default: [])
*
* Return Value:
* Particles per second <NUMBER>
*
* Example:
* [_source] call autotest_helper_fnc_countParticles;
*
* Public: No
*/

params [ ["_source", objNull, [objNull]], ["_seconds", 4, [0]], ["_positions", [], [[]]] ];

_source setParticleParams [
    ["\A3\data_f\cl_basic", 1, 0, 1, 0], "", "Billboard",
    1, 0.1,
    [0, 0, 0], [0, 0, 0], 0, 1, 1, 0,
    [0.01], [[1, 1, 1, 0.01]], [1],
    0, 0,
    "", "helpers\particle.sqf", ""
];
_source setParticleRandom [0, [0, 0, 0], [0, 0, 0], 0, 0, [0, 0, 0, 0], 0, 0];

uiSleep 1.5;
autotest_particles = [];
private _start = time;
uiSleep _seconds;
private _rate = count autotest_particles / (time - _start);
_positions append autotest_particles;
autotest_particles = nil;

_rate
