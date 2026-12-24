/*
* Author: Zorn
* Storm presets that are in no config (storm_core_fnc_addStormPreset): what is accepted, the slots they give, a storm that uses one.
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

#define ROOT "CfgStorm_Presets"
#define SAND "storm_presets_Sandstorm"
#define FOG_50 "storm_fx_weather_fog_Static_50"

// slots of a storm, as [slot, effect preset, coef], sorted
autotest_storms_slots = {
    params ["_storm"];
    private _slots = [_storm] call storm_core_fnc_getStormSlots;
    private _list = keys _slots apply { [_x, (_slots get _x) select 1, (_slots get _x) select 2] };
    _list sort true;
    _list
};

[
    ["Only valid storm presets are added", {
        storm_core_addedStorms = nil;
        {
            _x params ["_name", "_arguments"];
            [_name, _arguments call storm_core_fnc_addStormPreset, false] call autotest_fnc_checkEqual;
        } forEach [
            ["no name",                 ["", SAND]],
            ["number at the start",     ["1storm", SAND]],
            ["name of the mod",         [toUpper SAND, SAND]],
            ["unknown storm",           ["autotest_storm", "autotest_unknown"]]
        ];
        ["nothing was added", isNil "storm_core_addedStorms"] call autotest_fnc_check;

        private _changes = createHashMapFromArray [
            ["fog",      createHashMapFromArray [["presets", [toLower FOG_50]]]],
            ["ai_skill", createHashMapFromArray [["coef", 0.5]]],
            ["post",     createHashMapFromArray [["presets", []]]],
            ["Blink",    createHashMapFromArray [["presets", ["storm_sfx_blink_Sand"]], ["coef", 0.7]]]
        ];
        ["a valid one is added", ["autotest_storm", toLower SAND, _changes, "Autotest storm"] call storm_core_fnc_addStormPreset, true] call autotest_fnc_checkEqual;
        private _preset = [ROOT, "AUTOTEST_STORM"] call storm_core_fnc_getPreset;
        ["names", ["classname", "displayname", "scope"] apply { _preset get _x }, ["autotest_storm", "Autotest storm", 2]] call autotest_fnc_checkEqual;
        ["it is in the list", ["autotest_storm", "Autotest storm"] in ([ROOT] call storm_core_fnc_listPresets)] call autotest_fnc_check;
        ["the source stays as it is", ((([ROOT, SAND] call storm_core_fnc_loadClass) get "fog") get "presets"), getArray (configFile >> ROOT >> SAND >> "fog" >> "presets")] call autotest_fnc_checkEqual;

        private _slots = ["autotest_storm"] call autotest_storms_slots;
        private _base = [SAND] call autotest_storms_slots;
        ["fog replaced, with the name as in the config", _slots select { (_x select 0) isEqualTo "fog" }, [["fog", FOG_50, 1]]] call autotest_fnc_checkEqual;
        ["coef of the AI skill", _slots select { (_x select 0) isEqualTo "ai_skill" } apply { _x select 2 }, [0.5]] call autotest_fnc_checkEqual;
        ["post-processing taken out", _slots findIf { "post_" in (_x select 0) }, -1] call autotest_fnc_checkEqual;
        ["blinking added", _slots select { (_x select 0) isEqualTo "blink" }, [["blink", "storm_sfx_blink_Sand", 0.7]]] call autotest_fnc_checkEqual;
        ["the particles stay", _slots select { "particle" in (_x select 0) }, _base select { "particle" in (_x select 0) }] call autotest_fnc_checkEqual;

        // what can't be used is skipped, the rest still works
        _changes = createHashMapFromArray [
            ["fog",      createHashMapFromArray [["presets", ["storm_sfx_blink_Sand", "autotest_unknown", 1]]]],
            ["autotest", createHashMapFromArray [["coef", 0.5]]],
            ["sound",    createHashMapFromArray [["coef", 3]]],
            ["particle", createHashMapFromArray [["coef", "1"], ["presets", "storm_fx_particle_Snow"]]],
            ["weather",  "autotest"]
        ];
        ["wrong changes: the rest still works", ["autotest_wrong", SAND, _changes] call storm_core_fnc_addStormPreset, true] call autotest_fnc_checkEqual;
        _preset = [ROOT, "autotest_wrong"] call storm_core_fnc_loadClass;
        ["fog without presets", (_preset get "fog") get "presets", []] call autotest_fnc_checkEqual;
        ["no unknown effect", "autotest" in _preset, false] call autotest_fnc_checkEqual;
        ["coef and presets stay", [(_preset get "sound") get "coef", (_preset get "particle") get "coef", count ((_preset get "particle") get "presets")], [1, 1, 3]] call autotest_fnc_checkEqual;
        ["display name is the name", _preset get "displayname", "autotest_wrong"] call autotest_fnc_checkEqual;

        ["the name can't be used again", ["Autotest_Storm", SAND] call storm_core_fnc_addStormPreset, false] call autotest_fnc_checkEqual;
    }],

    ["A storm from a storm preset without config", {
        // the request gives no answer, the storm shows whether it was accepted
        ["autotest_storm", 0, 1] call storm_core_fnc_request;
        ["storm runs", [{ !isNil "storm_core_state" }, 10] call autotest_fnc_waitFor] call autotest_fnc_check;
        private _used = values (storm_core_state getOrDefault ["slots", createHashMap]) apply { _x select 1 };
        ["its fog", FOG_50 in _used, _used] call autotest_fnc_check;
        ["its blinking", "storm_sfx_blink_Sand" in _used, _used] call autotest_fnc_check;
    }],

    ["Everything is as before", {
        [0] call storm_core_fnc_stop;
        ["effects have ended", [{ isNil "storm_core_state" }, 20] call autotest_fnc_waitFor] call autotest_fnc_check;
        storm_core_addedStorms = nil;
        [5] call autotest_helper_fnc_checkClean;
        autotest_storms_slots = nil;
    }]
]
