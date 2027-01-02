#include "..\script_component.hpp"

/*
* Author: Zorn
* Returns the values of CfgStorm_Avifauna, read once on every machine. A value of the mission counts before the one of a mod,
* and a class that only the mission has is added.
*
* Notes:
* - All names are in lower case: (_config get "kinds") get "pair" get "heightmin".
*
* Arguments:
* None
*
* Return Value:
* Name -> number, text, array, or the entries of a class as a hashmap of the same form <HASHMAP>
*
* Example:
* ([] call storm_fx_avifauna_fnc_getConfig) get "radius"
*
* Public: No
*/

if ( !isNil QGVAR(config) ) exitWith { GVAR(config) };

// the entries of a class, with those it inherits, into a hashmap. A second call with the same hashmap overwrites and adds
private _fnc_read = {
    params ["_class", "_map"];
    {
        private _name = toLowerANSI configName _x;
        switch ( true ) do {
            case ( isClass _x ):  { [_x, _map getOrDefault [_name, createHashMap, true]] call _fnc_read };
            case ( isArray _x ):  { _map set [_name, getArray _x] };
            case ( isNumber _x ): { _map set [_name, getNumber _x] };
            default               { _map set [_name, getText _x] };
        };
    } forEach configProperties [_class, "true", true];
};

private _config = createHashMap;
[configFile >> "CfgStorm_Avifauna", _config] call _fnc_read;
[missionConfigFile >> "CfgStorm_Avifauna", _config] call _fnc_read;

GVAR(config) = _config;
_config
