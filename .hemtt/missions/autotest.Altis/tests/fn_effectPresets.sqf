/*
* Author: Zorn
* Effect presets that are in no config: the check of their values, the modules that make them, storms that use them, and the lists in
* the dialog of Zeus. The messages in the editor can't be tested here, late joiners are in the multiplayer mission (fn_scenarioModules.sqf).
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["effectPresets"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

// the Zeus dialog, see addons\modules\script_component.hpp
#define IDC_OK 1
#define IDC_ACTION 58101
#define IDC_WEATHER 58107
#define IDC_FOG 58108
#define IDC_AI_SKILL 58109
#define IDC_LIGHTNING 58110
#define IDC_WIND 58113

#define ROOT "CfgStorm_EffectPresets"
#define FOG "storm_fx_fog_Default"
#define SKILL "storm_fx_skill_reducedVisibility"

// effect presets in the running storm, sorted. Without the default presets of the effects that every storm uses, like the birds
autotest_presets_used = {
    private _every = ("getNumber (_x >> 'inEveryStorm') isEqualTo 1" configClasses (configFile >> "CfgStorm_Effects")) apply { toLowerANSI getText (_x >> "defaultPreset") };
    private _used = values ((missionNamespace getVariable ["storm_core_state", createHashMap]) getOrDefault ["slots", createHashMap]) apply { _x select 1 };
    _used = _used select { !((toLowerANSI _x) in _every) };
    _used sort true;
    _used
};

// names of the presets in the state, sorted
autotest_presets_sent = {
    private _sent = keys ((missionNamespace getVariable ["storm_core_state", createHashMap]) getOrDefault ["presets", createHashMap]);
    _sent sort true;
    _sent
};

autotest_presets_entries = {
    params ["_combo"];
    private _entries = [];
    for "_i" from 0 to (lbSize _combo - 1) do { _entries pushBack (_combo lbData _i) };
    _entries
};

[
    ["Config of the modules", {
        private _properties = [];
        {
            _x params ["_class", "_effect", "_count"];
            private _config = configFile >> "CfgVehicles" >> _class;
            [_class + " only in Eden", [getNumber (_config >> "scope"), getNumber (_config >> "scopeCurator")], [2, 0]] call autotest_fnc_checkEqual;
            [_class + " has its function", !isNil { missionNamespace getVariable getText (_config >> "function") }] call autotest_fnc_check;

            private _base = [ROOT, getText (_config >> "storm_modules_base")] call storm_core_fnc_loadClass;
            [_class + " starts from a base class of its effect", [_base getOrDefault ["effect", ""], getText (_config >> "storm_modules_effect")], [_effect, _effect]] call autotest_fnc_checkEqual;

            private _entries = 0;
            private _wrong = [];
            {
                private _property = getText (_x >> "property");
                if ( _property isNotEqualTo "" && { (_properties pushBackUnique _property) isEqualTo -1 } ) then { _wrong pushBack ["property", _property] };

                private _control = getText (_x >> "control");
                if ( !isClass (configFile >> "Cfg3DEN" >> "Attributes" >> _control) ) then { _wrong pushBack ["control", configName _x, _control] };

                private _entry = getText (_x >> "storm_modules_entry");
                if ( _entry isEqualTo "" ) then { continue };
                _entries = _entries + 1;
                if !( toLowerANSI _entry in _base ) then { _wrong pushBack ["entry", _entry] };
                // type and limits come from the effect
                private _definition = ((["CfgStorm_Effects", _effect] call storm_core_fnc_loadClass) getOrDefault ["entries", createHashMap]) getOrDefault [toLowerANSI _entry, createHashMap];
                if ( count _definition isEqualTo 0 || { (_definition getOrDefault ["fixed", 0]) isEqualTo 1 } ) then { _wrong pushBack ["definition", _entry] };
                if ( isText (_x >> "storm_modules_range") || { isArray (_x >> "storm_modules_range") } ) then { _wrong pushBack ["old range", _entry] };

                // a missing text shows its key
                { if ( getText _x isEqualTo "" || { "str_" in toLowerANSI getText _x } ) then { _wrong pushBack ["text", _entry] } } forEach [_x >> "displayName", _x >> "tooltip"];
            } forEach (("true" configClasses (_config >> "Attributes")) select { configName _x isNotEqualTo "ModuleDescription" });
            [_class + " attributes", _wrong, []] call autotest_fnc_checkEqual;
            [_class + " number of values", _entries, _count] call autotest_fnc_checkEqual;
        } forEach [
            ["storm_modules_Preset_Weather", "weather",  7],
            ["storm_modules_Preset_Wind",    "wind",     3],
            ["storm_modules_Preset_Fog",     "fog",      3],
            ["storm_modules_Preset_AiSkill", "ai_skill", 9],
            ["storm_modules_Preset_Lightning", "lightning", 14]
        ];

        {
            private _config = configFile >> "CfgVehicles" >> "storm_modules_Storm" >> "Attributes" >> _x;
            ["storm module: " + _x, isClass (configFile >> "Cfg3DEN" >> "Attributes" >> getText (_config >> "control"))] call autotest_fnc_check;
        } forEach ["Weather", "Wind", "Fog", "AiSkill", "Lightning"];
    }],

    ["Only valid presets are added", {
        storm_core_addedPresets = nil;
        {
            _x params ["_name", "_arguments"];
            [_name, _arguments call storm_core_fnc_addEffectPreset, false] call autotest_fnc_checkEqual;
        } forEach [
            ["no name",                  ["", FOG]],
            ["number at the start",      ["1fog", FOG]],
            ["space in the name",        ["my fog", FOG]],
            ["name of the mod",          [toUpper FOG, FOG]],
            ["no preset to start from",  ["autotest_own", ""]],
            ["unknown preset",           ["autotest_own", "autotest_unknown"]]
        ];
        ["nothing was added", isNil "storm_core_addedPresets"] call autotest_fnc_check;

        private _changes = createHashMapFromArray [["VIEWDISTANCE", 200], ["typo", 1], ["halfHeight", 1e39], ["altitude", objNull]];
        ["a valid one is added", ["autotest_own", toUpper FOG, _changes] call storm_core_fnc_addEffectPreset, true] call autotest_fnc_checkEqual;
        private _preset = [ROOT, "AUTOTEST_OWN"] call storm_core_fnc_getPreset;
        ["only good values are used", ["classname", "effect", "viewdistance", "halfheight", "altitude"] apply { _preset get _x }, ["autotest_own", "fog", 200, 0, ""]] call autotest_fnc_checkEqual;
        ["no entry for the typo", "typo" in _preset, false] call autotest_fnc_checkEqual;
        ["the source stays as it is", ([ROOT, FOG] call storm_core_fnc_loadClass) get "viewdistance", 1000] call autotest_fnc_checkEqual;
        ["it is in the list", ["autotest_own", "autotest_own"] in ([ROOT] call storm_core_fnc_listPresets)] call autotest_fnc_check;

        // entries that make it another preset
        _changes = createHashMapFromArray [["effect", "weather"], ["Slot", "autotest"], ["scope", 0], ["classname", "autotest_x"], ["displayname", "autotest_x"], ["viewdistance", 100]];
        ["fixed entries: the rest still works", ["autotest_fixed", FOG, _changes] call storm_core_fnc_addEffectPreset, true] call autotest_fnc_checkEqual;
        _preset = [ROOT, "autotest_fixed"] call storm_core_fnc_loadClass;
        ["fixed entries stay", ["effect", "scope", "classname", "displayname", "viewdistance"] apply { _preset get _x }, ["fog", 2, "autotest_fixed", "autotest_fixed", 100]] call autotest_fnc_checkEqual;
        ["no slot of its own", "slot" in _preset, false] call autotest_fnc_checkEqual;

        // types and limits of CfgStorm_Effects >> <effect> >> entries, more in fn_entries.sqf
        {
            _x params ["_test", "_base", "_entry", "_value", "_expected"];
            private _name = format ["autotest_type_%1", _forEachIndex];
            [_name, _base, createHashMapFromArray [[_entry, _value]]] call storm_core_fnc_addEffectPreset;
            ["type: " + _test, ([ROOT, _name] call storm_core_fnc_loadClass) get _entry, _expected] call autotest_fnc_checkEqual;
        } forEach [
            ["string for a number",               FOG,                         "viewdistance", "100",  1000],
            ["array for a number",                FOG,                         "viewdistance", [100],  1000],
            ["empty string for a number",         FOG,                         "viewdistance", "",     1000],
            ["number above the limit",            FOG,                         "viewdistance", 6000,   1000],
            ["number for an unset value",         "storm_fx_wind_Default",     "speed",    12,        12 ],
            ["string for an unset value",         "storm_fx_wind_Default",     "speed",    "12",      "" ],
            ["number below the limit",            "storm_fx_wind_Default",     "speed",    -1,        "" ],
            ["unset a value of the weather",      "storm_fx_weather_ClearSky", "rain",     "",        "" ],
            ["text of a list",                    "storm_core_sound_base",       "type",     "corner",  "corner"],
            ["text that isn't in the list",       "storm_core_sound_base",       "type",     "autotest", "around"],
            ["fixed entry",                       "storm_core_particle_base",    "cloudlet", "autotest", ""]
        ];
        // a blur value does nothing on a colour correction
        ["autotest_other_kind", "storm_presets_CC_01", createHashMapFromArray [["blurriness", 0.5]]] call storm_core_fnc_addEffectPreset;
        ["entry the preset doesn't have", "blurriness" in ([ROOT, "autotest_other_kind"] call storm_core_fnc_loadClass), false] call autotest_fnc_checkEqual;
        ["the name can't be used again", ["Autotest_Own", FOG] call storm_core_fnc_addEffectPreset, false] call autotest_fnc_checkEqual;
        storm_core_addedPresets = nil;
    }],

    ["Values of a module", {
        private _logics = [
            ["Fog", [["Name", " autotest_fog "], ["StartFrom", "fogtest_fx_13"], ["ViewDistance", "35,5"], ["HalfHeight", ""], ["Altitude", "1e3"]]],
            ["Weather", [["Name", "autotest_weather"], ["StartFrom", ""], ["Rain", "1.5"], ["Temperature", "-7.5"], ["Overcast", "much"]]],
            ["Wind", [["Name", "autotest_wind"], ["StartFrom", ""], ["Speed", "12"], ["Gusts", "strong"], ["GustPause", "20"]]],
            ["Fog", [["Name", "autotest fog"], ["ViewDistance", "100"]]]
        ] apply { _x call autotest_helper_fnc_createPreset };

        ["presets arrive without a storm module", [{ count (missionNamespace getVariable ["storm_core_addedPresets", createHashMap]) isEqualTo 3 }, 10] call autotest_fnc_waitFor] call autotest_fnc_check;

        private _fog = [ROOT, "autotest_fog"] call storm_core_fnc_getPreset;
        ["fog: changed, empty and wrong values", ["viewdistance", "halfheight", "altitude"] apply { _fog get _x }, [35.5, 44, ""]] call autotest_fnc_checkEqual;

        private _weather = [ROOT, "autotest_weather"] call storm_core_fnc_getPreset;
        private _base = [ROOT, "storm_fx_weather_base"] call storm_core_fnc_loadClass;
        ["weather: good value", _weather get "temperature", -7.5] call autotest_fnc_checkEqual;
        ["weather: the others stay", ["rain", "waves", "overcast"] apply { _weather get _x }, ["rain", "waves", "overcast"] apply { _base get _x }] call autotest_fnc_checkEqual;

        private _wind = [ROOT, "autotest_wind"] call storm_core_fnc_getPreset;
        ["wind: good and wrong values", ["speed", "gusts", "gustpause"] apply { _wind get _x }, [12, "", 20]] call autotest_fnc_checkEqual;

        private _problems = _logics apply { count (([_x] call storm_modules_fnc_readPreset) select 3) };
        ["texts for the wrong values", _problems, [1, 2, 1, 0]] call autotest_fnc_checkEqual;

        private _before = keys (missionNamespace getVariable ["storm_core_addedPresets", createHashMap]);
        [] call storm_modules_fnc_addPresets;
        ["a second run adds nothing", keys (missionNamespace getVariable ["storm_core_addedPresets", createHashMap]), _before] call autotest_fnc_checkEqual;

        { deleteVehicle _x } forEach _logics;
        storm_core_addedPresets = nil;
    }],

    ["Storm module runs before the preset modules", {
        params ["_ctx"];
        private _fogBefore = fogParams select 0;
        _ctx set ["fog", _fogBefore];

        private _logics = [];
        // all in one frame, the storm module first
        isNil {
            private _storm = [["START", "fogtest_Static", 0, 1]] call autotest_helper_fnc_createModule;
            { _storm setVariable [_x select 0, _x select 1, true] } forEach [["Weather", ""], ["Fog", "autotest_fog"], ["AiSkill", "autotest_skill"]];
            _logics = [
                _storm,
                ["Fog", [["Name", "autotest_fog"], ["ViewDistance", "35.5"]]] call autotest_helper_fnc_createPreset,
                ["AiSkill", [["Name", "autotest_skill"], ["StartFrom", SKILL], ["General", "0.5"]]] call autotest_helper_fnc_createPreset
            ];
        };
        ["storm starts", [{ !isNil "storm_core_state" }, 10] call autotest_fnc_waitFor] call autotest_fnc_check;
        // the fog of the storm is replaced, the AI skill isn't in this storm and is added
        ["effect presets", call autotest_presets_used, ["autotest_fog", "autotest_skill"]] call autotest_fnc_checkEqual;
        ["values are in the state", call autotest_presets_sent, ["autotest_fog", "autotest_skill"]] call autotest_fnc_checkEqual;

        ["fog of the module", [{ abs (([storm_fx_fog_transition get "altitude"] call storm_core_fnc_getVisibility) - 35.5) < 2 }, 10] call autotest_fnc_waitFor, fogParams] call autotest_fnc_check;
        private _fnc_general = { ((missionNamespace getVariable ["storm_fx_skill_factors", []]) param [0, -1]) };
        ["skill of the module", [{ abs ((call (_this select 0)) - 0.5) < 0.01 }, 5, [_fnc_general]] call autotest_fnc_waitFor, call _fnc_general] call autotest_fnc_check;
        ["skill of the preset it starts from", abs ((storm_fx_skill_factors param [1, -1]) - 0.3) < 0.01, storm_fx_skill_factors] call autotest_fnc_check;

        { deleteVehicle _x } forEach _logics;
    }],

    ["A machine that only has the state", {
        // like a client that has just joined
        private _state = +storm_core_state;
        _state set ["revision", storm_core_revision + 1];
        storm_core_addedPresets = nil;
        [_state] call storm_core_fnc_handleUpdate;
        ["fog", ([ROOT, "autotest_fog"] call storm_core_fnc_getPreset) getOrDefault ["viewdistance", -1], 35.5] call autotest_fnc_checkEqual;
        ["skill", ([ROOT, "autotest_skill"] call storm_core_fnc_getPreset) getOrDefault ["general", -1], 0.5] call autotest_fnc_checkEqual;
    }],

    ["Only presets in use are sent", {
        // the storm has its own fog again, the skills fade out with the preset of the module
        ["fogtest_Static", 4, 1] call storm_core_fnc_request;
        ["effect presets", call autotest_presets_used, ["autotest_skill", "fogtest_fx_55"]] call autotest_fnc_checkEqual;
        ["the one that fades out is sent", call autotest_presets_sent, ["autotest_skill"]] call autotest_fnc_checkEqual;
        uiSleep 6;
        ["fogtest_Static", 0, 0.9] call storm_core_fnc_request;
        ["no presets in the state any more", "presets" in storm_core_state, false] call autotest_fnc_checkEqual;

        private _revision = storm_core_revision;
        ["fogtest_Static", 0, 1, "autotest_fog"] call storm_core_fnc_request;
        ["fogtest_Static", 0, 1, createHashMapFromArray [["fog", "autotest_fog"]]] call storm_core_fnc_request;
        ["no array of modifiers is rejected", storm_core_revision, _revision] call autotest_fnc_checkEqual;
        ["fogtest_Static", 0, 1, [createHashMapFromArray [["fog", "autotest_unknown"]]]] call storm_core_fnc_request;
        ["unknown preset: the storm keeps its own", call autotest_presets_used, ["fogtest_fx_55"]] call autotest_fnc_checkEqual;
    }],

    ["Dialog of Zeus", {
        disableSerialization;
        private _curator = (createGroup [sideLogic, true]) createUnit ["ModuleCurator_F", [0, 0, 0], [], 0, "NONE"];
        player assignCurator _curator;
        ["the player is a Zeus", [{ !isNull getAssignedCuratorLogic player }, 10] call autotest_fnc_waitFor] call autotest_fnc_check;

        storm_modules_lastInput = [false, "fogtest_Static", 0, 1];
        private _logic = [] call autotest_helper_fnc_createModule;
        private _display = [_logic] call autotest_helper_fnc_openDialog;
        ["dialog is open", !isNull _display] call autotest_fnc_check;

        private _combo = _display displayCtrl IDC_FOG;
        private _entries = [_combo] call autotest_presets_entries;
        ["fog: as in the storm, then the module", _entries select [0, 2], ["", "autotest_fog"]] call autotest_fnc_checkEqual;
        ["fog: presets of the mission", "fogtest_fx_55" in _entries] call autotest_fnc_check;
        ["fog: not the default preset, a storm changes its entries", FOG in _entries, false] call autotest_fnc_checkEqual;
        ["fog: no other effect", _entries findIf { _x in ["autotest_skill", SKILL, "storm_fx_weather_SnowStorm"] }, -1] call autotest_fnc_checkEqual;
        ["weather: presets of the mod", "storm_fx_weather_SnowStorm" in ([_display displayCtrl IDC_WEATHER] call autotest_presets_entries)] call autotest_fnc_check;
        ["lightning: distant strikes", "storm_fx_lightning_Distant" in ([_display displayCtrl IDC_LIGHTNING] call autotest_presets_entries)] call autotest_fnc_check;
        ["starts with: as in the storm", [IDC_WEATHER, IDC_WIND, IDC_FOG, IDC_AI_SKILL, IDC_LIGHTNING] apply { lbCurSel (_display displayCtrl _x) }, [0, 0, 0, 0, 0]] call autotest_fnc_checkEqual;

        (_display displayCtrl IDC_ACTION) lbSetCurSel 1;
        [_display] call storm_modules_fnc_zeusUpdate;
        ["off for the end of the storm", [IDC_WEATHER, IDC_WIND, IDC_FOG, IDC_AI_SKILL, IDC_LIGHTNING] apply { ctrlEnabled (_display displayCtrl _x) }, [false, false, false, false, false]] call autotest_fnc_checkEqual;
        (_display displayCtrl IDC_ACTION) lbSetCurSel 0;
        [_display] call storm_modules_fnc_zeusUpdate;

        _combo lbSetCurSel 1;
        private _revision = storm_core_revision;
        (_display displayCtrl IDC_OK) ctrlActivate true;
        ["request arrives", [{ storm_core_revision > (_this select 0) }, 5, [_revision]] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["fog of the module", call autotest_presets_used, ["autotest_fog"]] call autotest_fnc_checkEqual;
        ["dialog is closed", [{ isNull (_this select 0) }, 5, [_display]] call autotest_fnc_waitFor] call autotest_fnc_check;

        _logic = [] call autotest_helper_fnc_createModule;
        _display = [_logic] call autotest_helper_fnc_openDialog;
        _combo = _display displayCtrl IDC_FOG;
        ["remembers the fog", _combo lbData lbCurSel _combo, "autotest_fog"] call autotest_fnc_checkEqual;
        _display closeDisplay 2;
        [{ isNull (_this select 0) }, 5, [_logic]] call autotest_fnc_waitFor;

        unassignCurator _curator;
        deleteVehicle _curator;
    }],

    ["Everything is as before", {
        params ["_ctx"];
        [0] call storm_core_fnc_stop;
        ["effects have ended", [{ isNil "storm_core_state" && { isNil "storm_fx_skill_handle" } }, 20] call autotest_fnc_waitFor] call autotest_fnc_check;

        // they stay until the mission ends, a Zeus may use them again. Here the next suites need a clean mission
        ["the presets are still there", isNil "storm_core_addedPresets", false] call autotest_fnc_checkEqual;
        storm_core_addedPresets = nil;
        storm_core_classCache = createHashMap;
        storm_modules_lastInput = nil;
        [5] call autotest_helper_fnc_checkClean;

        private _fog = _ctx getOrDefault ["fog", 0];
        ["fog of the mission", [{ abs ((fogParams select 0) - (_this select 0)) < 0.02 }, 10, [_fog]] call autotest_fnc_waitFor, [fogParams, _fog]] call autotest_fnc_check;
        storm_core_classCache = nil;
        autotest_presets_used = nil;
        autotest_presets_sent = nil;
        autotest_presets_entries = nil;
    }]
]
