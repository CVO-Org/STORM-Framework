/*
* Author: Zorn
* Storms that are in no config (storm_core_fnc_addStorm): what is accepted, the slots they give, a request for one.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["addedStorms"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

#define ROOT "CfgStorms"
#define SAND "Sandstorm"

// slots of a storm, as [slot, effect preset, coef], sorted
autotest_storms_slots = {
    params ["_storm"];
    private _slots = [_storm] call storm_core_fnc_getStormSlots;
    private _list = keys _slots apply { [_x, (_slots get _x) select 1, (_slots get _x) select 2] };
    _list sort true;
    _list
};

[
    ["Only valid storms are added", {
        storm_core_addedStorms = nil;
        {
            _x params ["_name", "_arguments"];
            [_name, _arguments call storm_core_fnc_addStorm, false] call autotest_fnc_checkEqual;
        } forEach [
            ["no name",                 ["", SAND]],
            ["number at the start",     ["1storm", SAND]],
            ["name of the mod",         [toUpper SAND, SAND]],
            ["unknown storm",           ["autotest_storm", "autotest_unknown"]]
        ];
        ["nothing was added", isNil "storm_core_addedStorms"] call autotest_fnc_check;

        private _changes = createHashMapFromArray [
            ["fog_viewDistance", 130],
            ["ai_skill_coef",    0.5],
            ["postProcessing",   createHashMapFromArray [["colorCorrections", ""], ["filmGrain", ""], ["blur", ""]]],
            ["Blink",            toLower "storm_fx_blink_Snow"],
            ["blink_coef",       0.7]
        ];
        ["a valid one is added", ["autotest_storm", toLower SAND, _changes, "Autotest storm"] call storm_core_fnc_addStorm, true] call autotest_fnc_checkEqual;
        private _storm = [ROOT, "AUTOTEST_STORM"] call storm_core_fnc_getPreset;
        ["names", ["classname", "displayname", "scope"] apply { _storm get _x }, ["autotest_storm", "Autotest storm", 2]] call autotest_fnc_checkEqual;
        ["it is in the list", ["autotest_storm", "Autotest storm"] in ([ROOT] call storm_core_fnc_listPresets)] call autotest_fnc_check;
        ["the source stays as it is", ([ROOT, SAND] call storm_core_fnc_loadClass) get "fog_viewdistance", getNumber (configFile >> ROOT >> SAND >> "fog_viewDistance")] call autotest_fnc_checkEqual;

        private _slots = ["autotest_storm"] call autotest_storms_slots;
        private _base = [SAND] call autotest_storms_slots;
        private _fog = (_slots select { (_x select 0) isEqualTo "fog" }) param [0, ["", ""]] select 1;
        ["fog with the changed value", (["CfgStorm_EffectPresets", _fog] call storm_core_fnc_loadClass) getOrDefault ["viewdistance", -1], 130] call autotest_fnc_checkEqual;
        ["coef of the AI skill", _slots select { (_x select 0) isEqualTo "ai_skill" } apply { _x select 2 }, [0.5]] call autotest_fnc_checkEqual;
        ["post-processing taken out", _slots findIf { "post_" in (_x select 0) }, -1] call autotest_fnc_checkEqual;
        ["blinking replaced, with the name as in the config", _slots select { (_x select 0) isEqualTo "blink" }, [["blink", "storm_fx_blink_Snow", 0.7]]] call autotest_fnc_checkEqual;
        ["the particles stay", _slots select { "particle" in (_x select 0) }, _base select { "particle" in (_x select 0) }] call autotest_fnc_checkEqual;
        ["the modifiers stay", ["autotest_storm"] call storm_core_fnc_listModifiers, [SAND] call storm_core_fnc_listModifiers] call autotest_fnc_checkEqual;

        // what can't be used is skipped, the rest still works
        _changes = createHashMapFromArray [
            ["fog",            "storm_fx_blink_Sand"],
            ["autotest",       1],
            ["sounds_coef",    3],
            ["particles_coef", "1"],
            ["particles",      "storm_presets_Snow"],
            ["weather",        5],
            ["leafabscission_coef", 0.1]
        ];
        ["wrong changes: the rest still works", ["autotest_wrong", SAND, _changes] call storm_core_fnc_addStorm, true] call autotest_fnc_checkEqual;
        _storm = [ROOT, "autotest_wrong"] call storm_core_fnc_loadClass;
        private _source = [ROOT, SAND] call storm_core_fnc_loadClass;
        ["the good one is used", _storm get "leafabscission_coef", 0.1] call autotest_fnc_checkEqual;
        {
            [_x + " stays", _storm getOrDefault [_x, "none"], _source getOrDefault [_x, "none"]] call autotest_fnc_checkEqual;
        } forEach ["fog", "fog_viewdistance", "autotest", "sounds_coef", "particles_coef", "particles", "weather"];
        ["display name is the name", _storm get "displayname", "autotest_wrong"] call autotest_fnc_checkEqual;

        ["the name can't be used again", ["Autotest_Storm", SAND] call storm_core_fnc_addStorm, false] call autotest_fnc_checkEqual;
    }],

    ["Request for a storm without config", {
        // the request gives no answer, the storm shows whether it was accepted
        ["autotest_storm", 0, 1] call storm_core_fnc_request;
        ["storm runs", [{ !isNil "storm_core_state" }, 10] call autotest_fnc_waitFor] call autotest_fnc_check;
        private _used = values (storm_core_state getOrDefault ["slots", createHashMap]) apply { _x select 1 };
        ["its fog", _used findIf { ((["CfgStorm_EffectPresets", _x] call storm_core_fnc_loadClass) getOrDefault ["viewdistance", -1]) isEqualTo 130 } isNotEqualTo -1, _used] call autotest_fnc_check;
        ["its blinking", "storm_fx_blink_Snow" in _used, _used] call autotest_fnc_check;
    }],

    ["Everything is as before", {
        [0] call storm_core_fnc_stop;
        ["effects have ended", [{ isNil "storm_core_state" }, 20] call autotest_fnc_waitFor] call autotest_fnc_check;
        storm_core_addedStorms = nil;
        storm_core_addedPresets = nil;
        [5] call autotest_helper_fnc_checkClean;
        autotest_storms_slots = nil;
    }]
]
