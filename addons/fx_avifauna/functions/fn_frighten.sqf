#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: a flock gets points of fright, and takes off by how afraid it is now.
*
* Notes:
* - The four levels, by the fright of the flock (see storm_fx_avifauna_fnc_getFright) and the entries level2 to level4 of its kind:
*   1 startled: up, some seconds over the area, and back into its plant. 2 nearby: it lands in a plant some hundred metres
*   further. 3 further away: it flies to a retreat. 4 gone: it leaves the area.
* - The fright of the place counts up to the retreat. Only what happens to the flock itself makes it leave the area.
* - A flock that is away from home and disturbed again goes one level up, up to the retreat. At a retreat it moves on to another one.
* - One burst is one flight: for reactionTime seconds after a take-off the points count, but the flock doesn't take off again.
* - Between two plants a flock isn't turned around. The points count, so it lands afraid.
* - A flock that circles over a place (storm_fx_avifauna_fnc_addCircle) flees like one that sits, and that ends its circle.
* - While a flock circles, after it was startled or over a place, vehicles, aircraft and a neighbour flock change nothing. A
*   shot, a bullet or an explosion that makes it more afraid sends it away.
* - A flock gets used to the causes of CfgStorm_Avifauna >> Habits: every time it takes off from one of them, that one counts less
*   the next time, down to nothing. One of the "alarms" of the config ends that.
* - A flock that is used to noise ("isTame", see storm_fx_avifauna_fnc_addTree) is used to all of them from the start, and no
*   alarm ends that.
*
* Arguments:
* 0: Flock, see storm_fx_avifauna_fnc_addFlock <HASHMAP>
* 1: Points <NUMBER>
* 2: Position ASL of what frightens it <ARRAY>
* 3: What it was, see storm_fx_avifauna_fnc_getPoints <STRING> (default: "shot")
*
* Return Value:
* Level it took off with, 0 if it didn't <NUMBER>
*
* Example:
* [_flock, 2, getPosASL player] call storm_fx_avifauna_fnc_frighten
*
* Public: No
*/

params ["_flock", "_points", "_position", ["_cause", "shot"]];

private _config = [] call FUNC(getConfig);
private _time = CBA_missionTime;

private _habits = _flock get "habits";
private _isTame = _flock get "isTame";
if ( !_isTame && { _cause in (_config get "alarms") } ) then {
    _habits = createHashMap;
    _flock set ["habits", _habits];
};
private _limit = (_config get "habits") getOrDefault [_cause, 0];
private _count = [_habits getOrDefault [_cause, 0], _limit] select _isTame;
if ( _limit > 0 ) then { _points = _points * (1 - (_count min _limit) / _limit) };
if ( _points <= 0 ) exitWith { 0 };

_flock set ["fright", [_points, _flock get "fright", _time] call FUNC(addPoints)];

if ( _time < _flock get "timeReaction" ) exitWith { 0 };

private _pattern = (_flock get "flight") param [0, ""];
if ( !(_pattern in ["", "startle", "circle"]) ) exitWith { 0 };
if ( _pattern in ["startle", "circle"] && { _cause in ["vehicle", "aircraft", "contagion"] } ) exitWith { 0 };

private _kind = _config get "kinds" get (_flock get "kind");
private _fright = [_flock get "position", _flock get "fright", _time, (_kind get "level4") * 0.99] call FUNC(getFright);
private _level = 1 + ({ _fright >= _kind get _x } count ["level2", "level3", "level4"]);

private _away = _flock get "level";
if ( _away > 0 ) then { _level = _level max ((_away + 1) min 3) };

// it circles already, and is no more afraid than that
if ( _pattern isEqualTo "startle" && { _level isEqualTo 1 } ) exitWith { 0 };

[_flock, _level, _position, _cause isNotEqualTo "contagion"] call FUNC(takeOff);
// one more time that it took off from this and nothing happened to it
if ( _limit > 0 ) then { _habits set [_cause, _count + 1] };
_level
