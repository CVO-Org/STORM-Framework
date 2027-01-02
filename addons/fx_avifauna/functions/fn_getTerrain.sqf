#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: returns how many crows this terrain has: the class of its worldName in CfgStorm_Avifauna >> Terrains, where the mission
* counts before a mod. A terrain without a class, or with a negative amount, is estimated once from its trees.
*
* Arguments:
* 0: Mode of the birds, see storm_fx_avifauna_fnc_getValues <NUMBER> (default: as the terrain says)
*
* Return Value:
* [amount, which is multiplied with the setting "Amount", share of pairs among the flocks] <ARRAY>
*
* Example:
* [] call storm_fx_avifauna_fnc_getTerrain
*
* Public: No
*/

params [ ["_mode", MODE_TERRAIN] ];

private _config = [] call FUNC(getConfig);
private _terrains = _config get "terrains";
private _default = _terrains getOrDefault ["default", createHashMap];
private _terrain = _terrains getOrDefault [toLowerANSI worldName, _default];

private _amount = _terrain getOrDefault ["amount", -1];
if ( _amount < 0 ) then {
    if ( isNil QGVAR(estimate) ) then { GVAR(estimate) = [] call FUNC(estimateTerrain) };
    _amount = GVAR(estimate);
};

// "On every terrain" only changes a terrain without crows
if ( _mode isEqualTo MODE_EVERYWHERE && { _amount <= 0 } ) then { _amount = _config get "everywhereamount" };

[_amount, _terrain getOrDefault ["pairs", _default getOrDefault ["pairs", 0.5]]]
