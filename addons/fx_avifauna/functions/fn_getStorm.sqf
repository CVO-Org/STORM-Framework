#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: returns what the storms that run right now make of a flock, or how much they let the flocks call.
*
* Notes:
* - Every flock has its own limits between retreatMin and retreatMax and between leaveMin and leaveMax of the effect preset,
*   from its seed. At the intensity of the first one it flies to its retreat, at the second one it leaves the area.
* - Without a flock the result is the factor for the calls of all flocks: 1 up to the intensity quietFrom, down to quietRate at
*   retreatMax.
* - Several slots: the strongest one counts.
*
* Arguments:
* 0: Flock, see storm_fx_avifauna_fnc_addFlock <HASHMAP> (default: none)
* 1: Ask whether the flock may come back: the storm has to be below returnShare of its limits <BOOL> (default: false)
*
* Return Value:
* Level the flock has to be at: 0 (none), 3 (retreat) or 4 (gone). Without a flock the factor for the calls <NUMBER>
*
* Example:
* [_flock] call storm_fx_avifauna_fnc_getStorm
*
* Public: No
*/

params [["_flock", createHashMap], ["_isReturn", false]];

if ( count _flock isEqualTo 0 ) exitWith {
    private _rate = 1;
    {
        _y params ["", "_values", "_intensity"];
        _rate = _rate min linearConversion [_values get "quietfrom", _values get "retreatmax", _intensity, 1, _values get "quietrate", true];
    } forEach GVAR(storms);
    _rate
};

// not the number of the paths and the voice
private _share = ((_flock get "seed") + 3) random 1;
private _level = 0;
{
    _y params ["", "_values", "_intensity"];
    private _value = _intensity / ([1, (_values get "returnshare") max 0.1] select _isReturn);
    if ( _value > 0 ) then {
        if ( _value >= linearConversion [0, 1, _share, _values get "leavemin", _values get "leavemax"] ) then {
            _level = 4;
        } else {
            if ( _value >= linearConversion [0, 1, _share, _values get "retreatmin", _values get "retreatmax"] ) then { _level = _level max 3 };
        };
    };
} forEach GVAR(storms);

_level
