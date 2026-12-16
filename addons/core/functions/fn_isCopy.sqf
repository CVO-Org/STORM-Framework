#include "..\script_component.hpp"

/*
* Author: Zorn
* Checks whether two config classes have the same values and sub classes. Inherited values are not compared.
*
* Arguments:
* 0: First class <CONFIG>
* 1: Second class <CONFIG>
*
* Return Value:
* Both are the same <BOOL>
*
* Example:
* [missionConfigFile >> "CfgStorm_Presets" >> "x", configFile >> "CfgStorm_Presets" >> "x"] call storm_core_fnc_isCopy
*
* Public: No
*/

params [ ["_first", configNull, [configNull]], ["_second", configNull, [configNull]] ];

private _firstEntries = configProperties [_first, "true", false];
private _secondEntries = configProperties [_second, "true", false];

if ( count _firstEntries isNotEqualTo count _secondEntries ) exitWith { false };

private _difference = _firstEntries findIf {
    private _entry = _x;
    private _index = _secondEntries findIf { configName _x == configName _entry };

    if ( _index isEqualTo -1 ) then { true } else {
        private _other = _secondEntries select _index;

        if ( isClass _entry && { isClass _other } ) then {
            !( [_entry, _other] call FUNC(isCopy) )
        } else {
            isClass _entry
            || { isClass _other }
            || { ([_entry] call FUNC(readValue)) isNotEqualTo ([_other] call FUNC(readValue)) }
        };
    };
};

_difference isEqualTo -1
