#include "..\script_macros.hpp"

/*
* Author: Zorn
* Creates the four squads of a battle at their fixed places: two of each side, 400 m apart. In every second battle the
* sides have changed places. Both sides have two waypoints, the start of the enemy and their own, again and again. So squads that
* pass each other in the fog turn around and search again.
*
* Arguments:
* 0: Index of the battle <NUMBER>
*
* Return Value:
* Battle <HASHMAP>
*
* Example:
* [0] call aibattle_fnc_createBattle;
*
* Public: No
*/

params ["_index"];

private _center = [FIRST_BATTLE + (_index mod BATTLES_PER_ROW) * BATTLE_DISTANCE, FIRST_BATTLE + floor (_index / BATTLES_PER_ROW) * BATTLE_DISTANCE, 0];
private _swapped = _index mod 2 isEqualTo 1;

private _battle = createHashMapFromArray [
    ["index", _index],
    ["swapped", _swapped],
    ["units", [[], []]],
    ["groups", [[], []]],
    // per side: seconds and metres when it noticed the enemy, -1 never
    ["noticed", [[-1, -1], [-1, -1]]],
    ["firstShot", [-1, -1]],
    ["lastShot", 0],
    ["shots", [0, 0]],
    ["hits", [0, 0]],
    ["friendlyHits", 0],
    // [shots, hits] for each distance class, both sides together
    ["distances", (DISTANCE_CLASSES + [0]) apply { [0, 0] }],
    ["out", [0, 0]],
    ["over", false]
];

{
    private _sideIndex = _x;
    // the first side in the south, or in the north when they have changed places
    private _south = (_sideIndex isEqualTo 0) isNotEqualTo _swapped;
    private _dir = [180, 0] select _south;
    private _start = _center getPos [START_DISTANCE, _dir + 180];
    private _goal = _center getPos [START_DISTANCE, _dir];
    {
        private _squadStart = _start vectorAdd [_x, 0, 0];
        private _squadGoal = _goal vectorAdd [_x, 0, 0];
        private _group = [_battle, _sideIndex, _squadStart, _dir] call aibattle_fnc_createSquad;
        {
            _x params ["_position", "_type"];
            private _waypoint = _group addWaypoint [_position, 0];
            _waypoint setWaypointType _type;
            _waypoint setWaypointCompletionRadius 15;
        } forEach [[_squadGoal, "MOVE"], [_squadStart, "MOVE"], [_squadGoal, "CYCLE"]];
    } forEach [-SQUAD_OFFSET, SQUAD_OFFSET];
} forEach ([[0, 1], [1, 0]] select _swapped);

_battle
