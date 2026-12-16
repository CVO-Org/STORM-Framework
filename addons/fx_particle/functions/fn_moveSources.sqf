#include "..\script_component.hpp"

/*
* Author: Zorn
* Every frame while there are sources: places them ahead of the player and upwind.
* In world directions instead of attachTo, because an aircraft that banks or a Zeus camera that looks down would swing
* an attached source around.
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
    _y params ["", "_preset", "_source"];

    private _offset = (_velocity vectorMultiply (_preset get _leadKey)) vectorDiff (wind vectorMultiply (_preset get "windtime"));
    _offset = _offset vectorAdd [0, 0, _preset get "height"];

    _source setPosASL (_position vectorAdd _offset);
} forEach GVAR(sources);
