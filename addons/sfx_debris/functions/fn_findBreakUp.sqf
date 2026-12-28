#include "..\script_component.hpp"

// a hill can be in the way, then it tries other directions and takes the one where the main part ends closest
#define ATTEMPTS 10
// metres from the position that are close enough
#define CLOSE 5
// seconds that the whole object can be seen before it breaks up
#define APPROACH 9
// lines to look for a hill on the way to the break-up
#define APPROACH_LINES 4

/*
* Author: Zorn
* Server: finds the way of an object that breaks up in the sky, so that its main part comes down at a position.
*
* Arguments:
* 0: Values of the effect preset of the main part <HASHMAP>
* 1: Position ASL on the ground <ARRAY>
*
* Return Value:
* [flight of the whole object up to the break-up, flight of the main part from there on], empty if there is no way <ARRAY>
*
* Example:
* [_values, getPosASL player] call storm_sfx_debris_fnc_findBreakUp
*
* Public: No
*/

params ["_values", "_position"];

private _result = [];
private _bestDistance = 1e6;
private _axis = [] call FUNC(getAxis);

for "_i" from 1 to ATTEMPTS do {
    if ( _i > 1 ) then { _axis = [random 360, random 1, random 1, random 1] };
    private _main = [_values, _position, _axis] call FUNC(aimFlight);
    private _breakUp = _main get "start";
    private _velocity = _main get "velocity";

    // the same speed and direction, but the air doesn't slow it down yet
    private _whole = createHashMapFromArray [
        ["start", _breakUp vectorDiff (_velocity vectorMultiply APPROACH)],
        ["velocity", _velocity],
        ["gravity", 0],
        ["drag", 0],
        ["time", APPROACH],
        ["impact", _breakUp],
        ["rest", _breakUp],
        ["restnormal", [0, 0, 1]],
        ["water", false],
        ["building", objNull],
        ["vanishes", true],
        ["insky", true]
    ];

    private _isFree = true;
    for "_j" from 0 to (APPROACH_LINES - 1) do {
        private _from = [_whole, APPROACH * _j / APPROACH_LINES] call FUNC(getPoint);
        private _to = [_whole, APPROACH * (_j + 1) / APPROACH_LINES] call FUNC(getPoint);
        if ( (_from select 2) <= getTerrainHeightASL _from || { terrainIntersectASL [_from, _to] } ) exitWith { _isFree = false };
    };
    if ( !_isFree || { !([_main] call FUNC(traceFlight)) } ) then { continue };

    private _distance = (_main get "impact") distance2D _position;
    if ( _distance < _bestDistance ) then {
        _result = [_whole, _main];
        _bestDistance = _distance;
    };
    if ( _bestDistance < CLOSE ) then { break };
};

_result
