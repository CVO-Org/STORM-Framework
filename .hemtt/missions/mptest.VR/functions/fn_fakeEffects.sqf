/*
* Author: Zorn
* preInit on every machine: puts fake effects into the class cache of the preset loader, because missions can't define effects.
* The effects do nothing but log their calls. The storms and effect presets are in cfg_storms.hpp.
* - mptest_stormCalls: [entry, arguments, CBA_missionTime, has player unit] per call of onApply and onRemove
* - mptest_stormUpdates: slot ID -> [intensity, CBA_missionTime] of the last onUpdate
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* call mptest_fnc_fakeEffects;
*
* Public: No
*/

mptest_stormCalls = [];
mptest_stormUpdates = createHashMap;

mptest_fakeApply  = { mptest_stormCalls pushBack ["onapply",  _this, CBA_missionTime, !isNull player] };
mptest_fakeRemove = { mptest_stormCalls pushBack ["onremove", _this, CBA_missionTime, !isNull player] };
mptest_fakeUpdate = { mptest_stormUpdates set [_this select 0, [_this select 2, CBA_missionTime]] };

if ( isNil "storm_core_classCache" ) then { storm_core_classCache = createHashMap };

{
    storm_core_classCache set ["cfgstorm_effects/mptest_" + _x, createHashMapFromArray [
        ["classname", "mptest_" + _x],
        ["property",  "mptest_" + _x],
        ["stackable", 1],
        ["runon",     _x],
        ["onapply",   "mptest_fakeApply" ],
        ["onupdate",  "mptest_fakeUpdate"],
        ["onremove",  "mptest_fakeRemove"]
    ]];
    ([] call storm_core_fnc_getProperties) set ["mptest_" + _x, "mptest_" + _x];
} forEach ["server", "client", "all"];
