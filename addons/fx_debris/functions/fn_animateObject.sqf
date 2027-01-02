#include "..\script_component.hpp"

// seconds at the end in which an object sinks into the ground
#define SINK_TIME 3

// seconds on the ground until the light goes out. Many rocks burn at once, and the game only shows a few lights
#define LIGHT_TIME 8

/*
* Author: Zorn
* Client: moves one object to where it is now. It flies, falls down if it has hit a wall, lies on the ground and sinks into it.
*
* Arguments:
* 0: Object, one of storm_sfx_debris_objects <HASHMAP>
*
* Return Value:
* None
*
* Example:
* [_entry] call storm_sfx_debris_fnc_animateObject
*
* Public: No
*/

params ["_entry"];

private _flight = _entry get "flight";
private _time = CBA_missionTime - (_entry get "start");

switch ( _entry get "phase" ) do {
    case PHASE_FLIGHT: {
        if ( _time >= (_flight get "time") ) exitWith { [_entry] call FUNC(hit) };

        ([_flight get "axis", (_flight get "spin") * _time] call FUNC(rotate)) params ["_direction", "_up"];
        [_entry, [_flight, _time] call FUNC(getPoint), _direction, _up] call FUNC(move);
    };

    case PHASE_FALL: {
        private _rest = _flight get "rest";
        private _height = (_flight get "impact" select 2) - 9.81 * _time * _time / 2;
        if ( _height <= (_rest select 2) ) exitWith { [_entry] call FUNC(rest) };

        ([_flight get "axis", (_flight get "spin") * (_flight get "time")] call FUNC(rotate)) params ["_direction", "_up"];
        [_entry, [_rest select 0, _rest select 1, _height], _direction, _up] call FUNC(move);
    };

    case PHASE_REST: {
        private _left = (_entry get "end") - CBA_missionTime;
        if ( _left <= 0 ) exitWith { [_entry] call FUNC(deleteObject) };

        // it cools down
        private _onGround = (_flight get "lifetime") - _left;
        private _burnTime = _flight get "burntime";
        if ( _onGround > (_burnTime min LIGHT_TIME) && { !isNull (_entry get "light") } ) then { deleteVehicle (_entry get "light") };
        if ( _onGround > _burnTime && { (_entry get "sources") isNotEqualTo [] } ) then {
            deleteVehicle (_entry get "sources");
            _entry set ["sources", []];
        };

        if ( _left < SINK_TIME ) then {
            private _depth = (_entry get "depth") * (1 - _left / SINK_TIME);
            [_entry, (_entry get "position") vectorDiff [0, 0, _depth], _entry get "direction", _entry get "up"] call FUNC(move);
        };
    };
};

if ( (_entry get "bursts") isNotEqualTo [] && { CBA_missionTime >= (_entry get "burstend") } ) then {
    deleteVehicle (_entry get "bursts");
    _entry set ["bursts", []];
};

private _flash = _entry get "flash";
if ( !isNull _flash ) then {
    private _part = ((_entry get "flashend") - CBA_missionTime) / FLASH_TIME;
    if ( _part > 0 ) then {
        _flash setLightBrightness ((_flight get "flash") * _part * _part);
    } else {
        deleteVehicle _flash;
        _entry set ["flash", objNull];
    };
};
