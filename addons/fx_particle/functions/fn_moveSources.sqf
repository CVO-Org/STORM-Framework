#include "..\script_component.hpp"

// seconds at one place while the player is in a building
#define HOLD_INSIDE 0.5
// seconds until a source of streaks takes another direction and model. Less than the time between two streaks of one source
#define ALIGN_TIME 0.2

/*
* Author: Zorn
* Every frame while there are sources: places them ahead of the player and upwind.
* In world directions instead of attachTo, because an aircraft that banks or a Zeus camera that looks down would swing
* an attached source around.
*
* Notes:
* - With a holdTime, and while the player is in a building, a source stays at a place for a moment and then jumps to another one.
* - With a pauseTime it drops nothing for a moment before that: a gust that throws up something at one place, and then it is over.
* - Streaks that lie along the wind follow the slope of the ground, see storm_fx_particle_fnc_findWay. They get a new direction, tilt and model all the time, so no two in a row look the same.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call storm_fx_particle_fnc_moveSources
*
* Public: No
*/

private _object = [] call EFUNC(core,getFollowObject);

// no unit for a moment, for example during a respawn: the sources stay where they are
if ( isNull _object ) exitWith {};

private _position = getPosASLVisual _object;
private _velocity = velocity _object;
private _leadKey = ["leadtime", "leadtimeair"] select (_object isKindOf "Air");

{
    _y params ["", "_preset", "_sources", "_night", "_inside", "", ["_interval", 0], ["_intensity", 1]];
    private _cloudlet = _preset get (if ( _inside ) then { "cloudletinside" } else { ["cloudlet", "cloudletnight"] select _night });

    {
        _x params ["_source", "", "", "", "_shape", "_next", "", "_way"];
        // -1: these particles don't lie along the wind
        if ( _shape < 0 || { time < _next } ) then { continue };
        _x set [4, [_source, _cloudlet, _shape, _way] call FUNC(alignSource)];
        _x set [5, time + ALIGN_TIME];
    } forEach _sources;

    private _offset = (_velocity vectorMultiply (_preset get _leadKey)) vectorDiff (wind vectorMultiply (_preset get "windtime"));

    private _holdTime = [_preset get "holdtime", HOLD_INSIDE] select _inside;
    if ( _holdTime <= 0 ) then {
        private _target = _position vectorAdd _offset vectorAdd [0, 0, _preset get "height"];
        // not under water around a diver
        _target set [2, (_target select 2) max 0];
        { (_x select 0) setPosASL _target } forEach _sources;
        continue;
    };

    private _pauseTime = [_preset get "pausetime", 0] select _inside;
    private _followWind = [_preset get "followwind", 0] select _inside;
    {
        _x params ["_source", "_place", "_since", "_stay", "_shape", "", "_resting"];
        if ( _pauseTime > 0 && { !_resting } && { time - _since > _stay } ) then {
            // the gust is over. The first ones of a storm don't start all at once
            _resting = true;
            _x set [2, time];
            _x set [3, _pauseTime * (2 - _intensity) * (([0.5, 0] select (_place isEqualTo [])) + random 1)];
            _x set [6, true];
            _source setDropInterval 0;
            continue;
        };
        if ( time - _since > _stay ) then {
            _resting = false;
            _x set [6, false];
            _source setDropInterval _interval;
            if ( _inside ) then {
                private _free = [_position, _preset] call FUNC(findPlaceOutside);
                // the old one is still good, it is only not new. Far away if there was none yet: splashes would come up to the ground from below
                if ( _free isEqualTo [] ) then { _free = [[0, 0, -1000], _place] select (_place isNotEqualTo []) };
                _place = _free;
            } else {
                if ( _shape < 0 ) exitWith { _place = [_position vectorAdd _offset, _preset] call FUNC(findPlace) };

                private _config = configFile >> "CfgCloudlets" >> _cloudlet;
                ([_position vectorAdd _offset, _preset, getNumber (_config >> "lifeTime") + getNumber (_config >> "lifeTimeVar")] call FUNC(findWay)) params ["_start", "_rise", "_normal", "_seconds"];
                _place = _start;
                _x set [7, [_rise, _normal, _seconds]];
                _x set [4, [_source, _cloudlet, _shape, _x select 7] call FUNC(alignSource)];
            };
            _since = time;
            _x set [1, _place];
            _x set [2, _since];
            // not the same for all of them, or they would jump together
            _x set [3, _holdTime * (0.7 + random 0.6)];
        };
        if ( _resting ) then { continue };
        _source setPosASL (_place vectorAdd (wind vectorMultiply ((time - _since) * _followWind)));
    } forEach _sources;
} forEach GVAR(sources);
