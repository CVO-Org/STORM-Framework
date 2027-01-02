#include "..\script_component.hpp"

// Seconds that a bird which comes out of its plant looks ahead for its first direction
#define AHEAD 0.2
// Metres from the plant within which a bird that lands is in it
#define ARRIVE 1
// How fast a bird turns to where it flies, and how fast it leans into a turn: 1 / seconds
#define TURN_RATE 8
#define BANK_RATE 3
// How far it leans into a turn at most, in degrees
#define BANK_MAX 50

/*
* Author: Zorn
* Client: moves the birds of all flocks that this machine shows, in every frame, see storm_fx_avifauna_fnc_showFlight. Runs
* only while there is one.
*
* Notes:
* - A bird gets its position, its direction and its velocity in every frame. Only then it beats its wings, keeps its path,
*   and the game moves it along that path between two frames instead of against it (crow test of 2027-01-02).
* - It flies to where storm_fx_avifauna_fnc_getBirdPosition says, but never faster than "speed" of the show. So it never
*   jumps: after a new flight it turns to the new path and catches up.
* - It looks where it flies, and leans into a turn.
* - A bird is created when it takes off and deleted when it lands: one that is behind flies on until it is in the plant.
*   When the last one has landed, or the flock is too far away, the show ends.
*
* Arguments:
* 0: Time <NUMBER> (default: CBA_missionTime)
*
* Return Value:
* None
*
* Example:
* [] call storm_fx_avifauna_fnc_moveBirds
*
* Public: No
*/

params [ ["_time", CBA_missionTime] ];

private _delta = _time - GETMGVAR(showTime,_time);
GVAR(showTime) = _time;
// the game is paused
if ( _delta <= 0 ) exitWith {};

private _camera = AGLToASL positionCameraToWorld [0, 0, 0];
private _over = [];
{
    private _position = _y get "position";
    private _flight = _y get "flight";
    private _seed = _y get "seed";
    private _look = _y get "look";
    private _birds = _y get "birds";
    private _states = _y get "states";
    private _stepMax = (_y get "speed") * _delta;

    if ( _camera distance ([_position, _flight, _seed, _time] call FUNC(getPosition)) > _y get "distance" ) then {
        _over pushBack _x;
        continue
    };

    private _landed = 0;
    {
        private _state = _states select _forEachIndex;
        ([_position, _flight, _seed, _forEachIndex, _look, _time] call FUNC(getBirdPosition)) params ["_target", "_phase"];

        if ( _phase isEqualTo 1 && { _state isEqualTo [] || { (_state select 0) distance _target < ARRIVE } } ) then {
            _landed = _landed + 1;
            if ( !isNull _x ) then {
                deleteVehicle _x;
                _birds set [_forEachIndex, objNull];
            };
            _states set [_forEachIndex, []];
            continue
        };
        // it still sits in the plant
        if ( _phase isEqualTo -1 && { _state isEqualTo [] } ) then { continue };

        private _new = _target;
        private _velocity = [0, 0, 0];
        private _direction = [0, 1, 0];
        private _bank = 0;
        if ( _state isEqualTo [] ) then {
            // out of the plant: the way it is going to fly
            private _ahead = ([_position, _flight, _seed, _forEachIndex, _look, _time + AHEAD] call FUNC(getBirdPosition)) select 0;
            _velocity = (_ahead vectorDiff _target) vectorMultiply (1 / AHEAD);
            if ( vectorMagnitude _velocity > 0.01 ) then { _direction = vectorNormalized _velocity };
        } else {
            _state params ["_last", "_lastDirection", "_lastBank"];
            private _way = _target vectorDiff _last;
            private _length = vectorMagnitude _way;
            if ( _length > _stepMax ) then {
                _way = _way vectorMultiply (_stepMax / _length);
                _new = _last vectorAdd _way;
            };
            _velocity = _way vectorMultiply (1 / _delta);

            // it turns to where it flies. A bird that just came out of its plant looks there at once
            private _wanted = if ( vectorMagnitude _way > 0.001 ) then { vectorNormalized _way } else { _lastDirection };
            _direction = _wanted;
            if ( _lastDirection isNotEqualTo [0, 0, 0] ) then {
                private _turned = _lastDirection vectorAdd ((_wanted vectorDiff _lastDirection) vectorMultiply ((TURN_RATE * _delta) min 1));
                if ( vectorMagnitude _turned > 0.01 ) then { _direction = vectorNormalized _turned };

                // how fast it turns, to the left above 0, and how far it leans into that turn
                private _turn = (asin ((((_lastDirection vectorCrossProduct _direction) select 2) max -1) min 1)) * pi / 180 / _delta;
                private _lean = ((((vectorMagnitude _velocity) * _turn) atan2 9.81) max -BANK_MAX) min BANK_MAX;
                _bank = _lastBank + (_lean - _lastBank) * ((BANK_RATE * _delta) min 1);
            };
            if ( _direction isEqualTo [0, 0, 0] ) then { _direction = [0, 1, 0] };
        };

        // up without a lean, and to the right of the bird
        private _side = _direction vectorCrossProduct [0, 0, 1];
        private _flat = if ( vectorMagnitude _side > 0.01 ) then { vectorNormalized (_side vectorCrossProduct _direction) } else { [0, 1, 0] };
        private _right = _direction vectorCrossProduct _flat;
        private _up = (_flat vectorMultiply cos _bank) vectorDiff (_right vectorMultiply sin _bank);

        private _bird = _x;
        if ( isNull _bird ) then {
            _bird = (_y get "vehicle") camCreate ASLToAGL _new;
            _birds set [_forEachIndex, _bird];
        };
        _bird setPosASL _new;
        _bird setVectorDirAndUp [_direction, _up];
        _bird setVelocity _velocity;
        _states set [_forEachIndex, [_new, _direction, _bank]];
    } forEach _birds;

    if ( _landed isEqualTo count _birds ) then { _over pushBack _x };
} forEach GVAR(shows);

{ [_x] call FUNC(hideFlight) } forEach _over;
