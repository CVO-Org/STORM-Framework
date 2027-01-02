#include "..\script_component.hpp"

/*
* Author: Zorn
* Which effect preset drives an effect right now. A storm can want it through its slots, and a signal in the background, without a storm.
* The stronger one counts, nothing is added up.
*
* Notes:
* - The intensity of a slot already has the signal of its preset in it, see storm_core_fnc_loop.
*
* Arguments:
* 0: Slots of the effect: [effect preset, values, intensity] for each <ARRAY>
* 1: Entry of the presets, in lower case, that says how strong they are at intensity 1, for example "maxtrees" <STRING>
* 2: Preset in the background: [effect preset, values], empty for none. One without a signal is ignored <ARRAY> (default: [])
*
* Return Value:
* [effect preset, values, intensity], empty if nothing wants the effect. The first one wins a tie <ARRAY>
*
* Example:
* [values storm_fx_leafabscission_slots, "maxtrees"] call storm_core_fnc_getSource
*
* Public: Yes
*/

params [ ["_sources", [], [[]]], ["_entry", "", [""]], ["_background", [], [[]]] ];

_background params [ ["_backgroundName", ""], ["_backgroundValues", createHashMap] ];
private _signalSource = if ( (_backgroundValues getOrDefault ["signal", ""]) isEqualTo "" ) then { [] } else {
    [[_backgroundName, _backgroundValues, [_backgroundValues] call FUNC(getSignalIntensity)]]
};

private _best = [];
private _strongest = 0;
{
    _x params ["", "_values", "_intensity"];
    private _strength = _intensity * (_values getOrDefault [_entry, 0]);
    if ( _strength > _strongest ) then {
        _best = _x;
        _strongest = _strength;
    };
} forEach (_sources + _signalSource);

_best
