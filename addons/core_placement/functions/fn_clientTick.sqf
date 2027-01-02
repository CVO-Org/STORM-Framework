#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: one run of the loop of a type. Shows the places of the list that are near the camera, hides those that left the list, are
* too far away or that the effect doesn't want to show, and ends the loop with the last one.
* It runs as long as there is a list, so a change of a client setting needs no handler of its own.
*
* Arguments:
* 0: Type, see storm_core_placement_fnc_register <STRING>
*
* Return Value:
* None
*
* Example:
* ["leafabscission"] call storm_core_placement_fnc_clientTick
*
* Public: No
*/

params ["_type"];

private _state = GETMGVAR(client,createHashMap) get _type;
if ( isNil "_state" ) exitWith {};
private _definition = GVAR(types) get _type;

private _camera = [] call EFUNC(core,getFollowObject);
private _viewDistance = _definition get "viewDistance";
private _shown = _state get "shown";
private _wanted = createHashMap;

if ( !isNull _camera ) then {
    {
        private _entry = _x;
        private _place = _entry select 0;
        private _distance = if ( _place isEqualType objNull ) then { _camera distance _place } else { (getPosASL _camera) vectorDistance _place };
        if ( _distance > _viewDistance ) then { continue };

        private _look = [_entry] call (_definition get "getState");
        if ( _look isEqualTo [] ) then { continue };

        private _key = [_place] call FUNC(getKey);
        _wanted set [_key, true];

        private _current = _shown getOrDefault [_key, []];
        if ( _current isNotEqualTo [] ) then {
            if ( (_current select 0) isEqualTo _look ) then { continue };
            [_current select 1] call (_definition get "hide");
        };

        _shown set [_key, [_look, [_entry] call (_definition get "show")]];
    } forEach (_state get "list");
};

{
    if ( _x in _wanted ) then { continue };
    [(_shown get _x) select 1] call (_definition get "hide");
    _shown deleteAt _x;
} forEach keys _shown;

private _keep = [_shown] call (_definition get "afterTick");

if ( _keep || { count _shown > 0 } || { (_state get "list") isNotEqualTo [] } ) exitWith {};

[_state get "handle"] call CBA_fnc_removePerFrameHandler;
GVAR(client) deleteAt _type;
