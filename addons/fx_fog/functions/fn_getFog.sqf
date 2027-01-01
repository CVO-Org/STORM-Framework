#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: the fog of the running storm at a time, for setFog.
*
* Notes:
* - Everything is calculated as a sight in metres at the altitude of the players, see storm_fx_fog_fnc_mixVisibility. So the fog is the
*   same on every terrain. The decay follows the fog that is denser.
*
* Arguments:
* 0: Time <NUMBER> (default: CBA_missionTime)
*
* Return Value:
* [value, decay, base] <ARRAY>
*
* Example:
* [CBA_missionTime + 5] call storm_fx_fog_fnc_getFog
*
* Public: No
*/

params [ ["_time", CBA_missionTime] ];

private _altitude = GVAR(transition) get "altitude";

// [sight, decay] of a fog at the players
private _fnc_atPlayers = { [[_altitude, _this] call EFUNC(core,getVisibility), _this select 1] };
private _fnc_mix = {
    params ["_from", "_to", "_part"];
    _from params ["_sightFrom", "_decayFrom"];
    _to params ["_sightTo", "_decayTo"];
    private _weightFrom = (1 / _sightFrom - 1 / 20000) * (1 - _part);
    private _weightTo = (1 / _sightTo - 1 / 20000) * _part;
    private _share = if ( _weightFrom + _weightTo > 0 ) then { _weightTo / (_weightFrom + _weightTo) } else { _part };
    [[_sightFrom, _sightTo, _part] call FUNC(mixVisibility), _decayFrom + (_decayTo - _decayFrom) * _share]
};

private _preset = [GVAR(transition) get "visibility", GVAR(transition) get "decay"];
private _fixed = GVAR(transition) get "fixedAltitude";
if ( _fixed isEqualType 0 ) then { _preset = (_preset + [_fixed]) call EFUNC(core,getFogParams) call _fnc_atPlayers };

private _target = [GVAR(baseline) call _fnc_atPlayers, _preset, GVAR(transition) get "intensity"] call _fnc_mix;

private _timeStart = GVAR(transition) get "timeStart";
private _timeEnd = GVAR(transition) get "timeEnd";
// also covers a duration of 0, which linearConversion can't divide by
private _part = if ( _time >= _timeEnd ) then { 1 } else { linearConversion [_timeStart, _timeEnd, _time, 0, 1, true] };

([(GVAR(transition) get "start") call _fnc_atPlayers, _target, _part] call _fnc_mix) params ["_visibility", "_decay"];
[_visibility, [_decay] call FUNC(getDecay), _altitude] call EFUNC(core,getFogParams)
