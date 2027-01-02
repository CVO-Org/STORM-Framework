#include "..\script_component.hpp"

// Seconds at the end of a slot in which no call starts
#define SLOT_END 0.5

/*
* Author: Zorn
* Client, at the start of every slot of SLOT seconds: plans the calls of this slot for the flocks within hearing distance.
* Whether a flock calls, when within the slot, and which call, comes from its seed and the number of the slot, so it is the same
* on every machine.
*
* Notes:
* - A flock calls in a slot when its number is below the calls per minute of its mood, times what the server says for the time
*   of day and the rain (storm_fx_avifauna_rate). A change of mood only changes that chance, nothing has to be timed.
* - Returns the planned calls for the tests.
*
* Arguments:
* 0: Number of the slot <NUMBER> (default: the one that starts now)
* 1: Only work it out: plan no call and no next slot <BOOL> (default: false)
*
* Return Value:
* [name of the flock in the namespace, seconds after the start of the slot] for each call <ARRAY>
*
* Example:
* [] call storm_fx_avifauna_fnc_slot
*
* Public: No
*/

params [ ["_slot", round (CBA_missionTime / SLOT)], ["_isTest", false] ];

if ( !_isTest ) then {
    [{ [] call FUNC(slot) }, [], ((_slot + 1) * SLOT - CBA_missionTime) max 0.1] call CBA_fnc_waitAndExecute;
};

private _namespace = GETMGVAR(flocks,objNull);
private _rate = GETMGVAR(rate,1);
if ( isNull _namespace || { _rate <= 0 } || { !_isTest && { GETMGVAR(set_volume,1) <= 0 } } ) exitWith { [] };

private _config = [] call FUNC(getConfig);
private _kinds = _config get "kinds";
private _species = _config get "species";
private _camera = AGLToASL positionCameraToWorld [0, 0, 0];
private _time = _slot * SLOT;

private _calls = [];
{
    if ( (_x select [0, count FLOCK_PREFIX]) isNotEqualTo FLOCK_PREFIX ) then { continue };
    private _value = _namespace getVariable _x;
    if ( isNil "_value" ) then { continue };
    _value params FLOCK_PARAMS;

    private _kindConfig = _kinds get _kind;
    private _distance = _species get toLowerANSI (_kindConfig get "species") get "distance";
    if ( !_isTest && { _camera distance ([_position, _flight, _seed, _time] call FUNC(getPosition)) > _distance } ) then { continue };

    private _chance = (_kindConfig get "moods" get _mood get "rate") * SLOT / 60 * _rate;
    if ( ([_seed, _slot, DRAW_CALL] call FUNC(draw)) >= _chance ) then { continue };

    private _delay = ([_seed, _slot, DRAW_DELAY] call FUNC(draw)) * (SLOT - SLOT_END);
    _calls pushBack [_x, _delay];
    if ( !_isTest ) then {
        [{ _this call FUNC(playCall) }, [_x, _slot], _delay] call CBA_fnc_waitAndExecute;
    };
} forEach allVariables _namespace;

_calls
