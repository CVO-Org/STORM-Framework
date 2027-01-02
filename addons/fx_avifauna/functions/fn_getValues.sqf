#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: returns what steers the birds. Each value comes from the first of these that has one: a script variable, the module
* of the mission, the CBA setting of the server. So a script, a mission maker or a server admin can turn the birds on.
*
* Notes:
* - The script variables, in missionNamespace on the server:
*   storm_fx_avifauna_mode: 0 off, 1 as the terrain says, 2 on every terrain. true and false work too
*   storm_fx_avifauna_amount, storm_fx_avifauna_sensitivity: 1 is 100 %, from 0 to 2
* - The module writes its values into storm_fx_avifauna_module, a hashmap with the same names.
*
* Arguments:
* None
*
* Return Value:
* "mode", "amount", "sensitivity" -> number <HASHMAP>
*
* Example:
* ([] call storm_fx_avifauna_fnc_getValues) get "mode"
*
* Public: No
*/

private _module = GETMGVAR(module,createHashMap);

private _values = createHashMap;
{
    _x params ["_name", "_variable", "_setting"];

    private _value = missionNamespace getVariable _variable;
    if ( !isNil "_value" && { _value isEqualType true } ) then { _value = parseNumber _value };
    if ( isNil "_value" || { !(_value isEqualType 0) } ) then { _value = _module get _name };
    if ( isNil "_value" ) then { _value = missionNamespace getVariable [_setting, 0] };

    _values set [_name, _value];
} forEach [
    ["mode",        QGVAR(mode),        QSET(mode)],
    ["amount",      QGVAR(amount),      QSET(amount)],
    ["sensitivity", QGVAR(sensitivity), QSET(sensitivity)]
];

_values
