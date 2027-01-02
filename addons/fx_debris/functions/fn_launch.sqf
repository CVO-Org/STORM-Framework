#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: sends an object on its way. Chooses everything that has to look the same for all players, and does the damage when it
* arrives.
*
* Notes:
* - Raises storm_core_noise with [position ASL of the impact, "debris"] on the server, once per object, at the moment of the impact.
*
* Arguments:
* 0: Flight from storm_fx_debris_fnc_traceFlight, is changed <HASHMAP>
* 1: Values of the effect preset <HASHMAP>
* 2: Slot ID, "" for a single object without a storm <STRING>
*
* Return Value:
* None
*
* Example:
* [_flight, _values, ""] call storm_fx_debris_fnc_launch
*
* Public: No
*/

params ["_flight", "_values", "_slot"];

(selectRandom (_values get "objects")) params ["_model", ["_sounds", []]];
(_values get "size") params [["_sizeMin", 0], ["_sizeMax", 0]];

_flight set ["slot", _slot];
_flight set ["model", _model];
_flight set ["sound", if ( _sounds isEqualTo [] ) then { "" } else { selectRandom _sounds }];
_flight set ["size", _sizeMin + random (_sizeMax - _sizeMin)];
_flight set ["axis", vectorNormalized [1 - random 2, 1 - random 2, 1 - random 2]];
_flight set ["spin", (_values get "spin") * (0.4 + random 0.6)];
_flight set ["trail", _values get "trail"];
_flight set ["dust", _values get "dust"];
_flight set ["glow", _values get "glow"];
_flight set ["flash", _values get "flash"];
_flight set ["begin", _values get "begin"];
_flight set ["shake", _values get "shake"];
_flight set ["hearingdistance", _values get "hearingdistance"];
_flight set ["lifetime", _values get "lifetime"];
_flight set ["burntime", ([_values get "burntime"] call EFUNC(core,getBurnTime)) min (_values get "lifetime")];
_flight set ["mark", _values get "mark"];
_flight set ["crater", (_values get "crater") isEqualTo 1];

// what everyone sees doesn't need it
private _building = _flight deleteAt "building";
private _impact = _flight get "impact";
private _collapses = (_values get "damagebuilding") * SET(damage) >= 1 && { !isNil "_building" } && { [_building] call FUNC(canCollapse) };
// no roof is left for it to lie on
if ( _collapses ) then {
    private _ground = getTerrainHeightASL _impact;
    if ( (_flight get "rest" select 2) > _ground ) then {
        _flight set ["rest", [_impact select 0, _impact select 1, _ground]];
        _flight set ["restnormal", surfaceNormal _impact];
    };
};

[QGVAR(show), [_flight]] call CBA_fnc_globalEvent;

private _storm = GETMGVAR(slots,createHashMap) getOrDefault [_slot, []] param [2, -1];

// for whatever reacts to a bang, see "Events" in DESIGN.md: when and where it hits something. Not if it burns up or breaks up in the air
if !( _flight getOrDefault ["vanishes", false] ) then {
    [{
        params ["_impact", "_slot", "_storm"];
        // its storm has ended in the meantime, so it has disappeared in the air
        if ( (GETMGVAR(slots,createHashMap) getOrDefault [_slot, []] param [2, -1]) isNotEqualTo _storm ) exitWith {};
        [QEGVAR(core,noise), [_impact, "debris"]] call CBA_fnc_localEvent;
    }, [_impact, _slot, _storm], _flight get "time"] call CBA_fnc_waitAndExecute;
};

if ( (_values get "damage") > 0 || { (_values get "damagevehicle") > 0 } || { (_values get "damagebuilding") > 0 } ) then {
    // below a wall it is still falling down for a moment, see storm_fx_debris_fnc_animateObject. A building collapses right at the
    // explosion
    private _fall = if ( _collapses ) then { 0 } else { ((_impact select 2) - (_flight get "rest" select 2)) max 0 };
    [FUNC(impact), [_flight, _values, _slot, _storm], (_flight get "time") + sqrt (2 * _fall / 9.81)] call CBA_fnc_waitAndExecute;
};
