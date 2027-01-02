#include "..\script_component.hpp"

// seconds at one place while the player is in a building
#define HOLD_INSIDE 0.5

/*
* Author: Zorn
* Every frame while there are sources: places them ahead of the player and upwind.
* In world directions instead of attachTo, because an aircraft that banks or a Zeus camera that looks down would swing
* an attached source around.
*
* Notes:
* - With a holdTime, and while the player is in a building, a source stays at a place for a moment and then jumps to another one.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call storm_core_particle_fnc_moveSources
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
    _y params ["", "_preset", "_sources", "", "_inside"];
    private _offset = (_velocity vectorMultiply (_preset get _leadKey)) vectorDiff (wind vectorMultiply (_preset get "windtime"));

    private _holdTime = [_preset get "holdtime", HOLD_INSIDE] select _inside;
    if ( _holdTime <= 0 ) then {
        private _target = _position vectorAdd _offset vectorAdd [0, 0, _preset get "height"];
        // not under water around a diver
        _target set [2, (_target select 2) max 0];
        { (_x select 0) setPosASL _target } forEach _sources;
        continue;
    };

    private _followWind = [_preset get "followwind", 0] select _inside;
    {
        _x params ["_source", "_place", "_since", "_stay"];
        if ( time - _since > _stay ) then {
            if ( _inside ) then {
                private _free = [_position, _preset] call FUNC(findPlaceOutside);
                // the old one is still good, it is only not new. Far away if there was none yet: splashes would come up to the ground from below
                if ( _free isEqualTo [] ) then { _free = [[0, 0, -1000], _place] select (_place isNotEqualTo []) };
                _place = _free;
            } else {
                _place = [_position vectorAdd _offset, _preset] call FUNC(findPlace);
            };
            _since = time;
            _x set [1, _place];
            _x set [2, _since];
            // not the same for all of them, or they would jump together
            _x set [3, _holdTime * (0.7 + random 0.6)];
        };
        _source setPosASL (_place vectorAdd (wind vectorMultiply ((time - _since) * _followWind)));
    } forEach _sources;
} forEach GVAR(sources);
