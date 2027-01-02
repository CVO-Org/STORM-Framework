#include "..\script_component.hpp"

/*
* Author: Zorn
* Returns which leaves fall from a plant: the class of its model in CfgStorm_Trees, otherwise the words in the name of
* the model, otherwise "leaves" for a tree and "bush" for a bush.
*
* Notes:
* - The answer is kept per model in storm_fx_leafabscission_kinds, a terrain has thousands of plants but few models. It goes
*   when the loop of the server ends.
*
* Arguments:
* 0: Plant <OBJECT>
* 1: It is a bush <BOOL> (default: false)
*
* Return Value:
* "leaves", "needles", "bush" or "none" <STRING>
*
* Example:
* [cursorObject] call storm_fx_leafabscission_fnc_getKind
*
* Public: No
*/

params ["_plant", ["_isBush", false]];

// without ".p3d"
private _model = ((toLowerANSI ((getModelInfo _plant) select 0)) splitString ".") param [0, ""];

if ( isNil QGVAR(kinds) ) then { GVAR(kinds) = createHashMap };
private _key = [_model, _isBush];
private _kind = GVAR(kinds) get _key;
if ( !isNil "_kind" ) exitWith { _kind };

private _config = configFile >> "CfgStorm_Trees";
private _class = missionConfigFile >> "CfgStorm_Trees" >> _model;
if ( !isClass _class ) then { _class = _config >> _model };
_kind = toLowerANSI getText (_class >> "kind");

if ( _kind isEqualTo "" ) then {
    {
        private _words = getArray _x;
        if ( _words findIf { toLowerANSI _x in _model } >= 0 ) exitWith { _kind = toLowerANSI configName _x };
    } forEach configProperties [_config >> "kindWords", "isArray _x"];
};

if ( _kind isEqualTo "" ) then { _kind = ["leaves", "bush"] select _isBush };

GVAR(kinds) set [_key, _kind];
_kind
