#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: every SHOW_TICK seconds. Shows the birds of the flocks that fly and that this machine doesn't show yet: it joined
* while they flew, or they were too far away at their take-off. And ends the show of a flock that the server took away at
* once, or that is gone for this player since "Visible birds" is 0.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call storm_fx_avifauna_fnc_showTick
*
* Public: No
*/

private _namespace = GETMGVAR(flocks,objNull);
private _shows = GVAR(shows);
private _isOff = isNull _namespace || { GETMGVAR(set_visible,1) <= 0 };

{
    if ( _isOff || { isNil { _namespace getVariable _x } } ) then { [_x] call FUNC(hideFlight) };
} forEach keys _shows;
if ( _isOff ) exitWith {};

private _time = CBA_missionTime;
{
    if ( (_x select [0, count FLOCK_PREFIX]) isNotEqualTo FLOCK_PREFIX ) then { continue };
    private _value = _namespace getVariable _x;
    if ( isNil "_value" ) then { continue };

    private _flight = _value select 6;
    // it sits, or it has landed and the server has not said so yet
    if ( _flight isEqualTo [] || { _time >= (_flight select 3) + (_flight select 4) } ) then { continue };
    private _show = _shows get _x;
    if ( !isNil "_show" && { (_show get "flight") isEqualTo _flight } ) then { continue };

    [_x, _value] call FUNC(showFlight);
} forEach allVariables _namespace;
