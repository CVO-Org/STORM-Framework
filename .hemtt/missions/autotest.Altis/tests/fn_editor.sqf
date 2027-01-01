/*
* Author: Zorn
* The preset editor (#141): its action, the dialog with the storm area, Start, Live and Stop, the effects area and the storms it
* builds, the library with config export and import. The scenario itself isn't started here. The library uses a test variable in
* the profile, never the real one.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["editor"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

// see addons\dev\script_component.hpp
#define IDD_EDITOR 58200
#define IDC_EDITOR_BASE 58201
#define IDC_EDITOR_INTENSITY_TEXT 58204
#define IDC_EDITOR_EFFECTS 58220
#define IDC_EDITOR_VALUES 58229
#define IDC_EDITOR_LIB_LIST 58240
#define IDC_EDITOR_LIB_TEXT 58252
#define LIBRARY "autotest_editor_presets"
#define IDC_EDITOR_DATE 58260
#define IDC_EDITOR_TIME_TEXT 58262

#define STORM "editortest_Static"
#define FOG "storm_fx_weather_fog"
#define SNOW "storm_fx_particle_Snow_25"
#define BLUR "storm_fx_post_DB_20"

// rows of values in the effects area: [entry, control that holds the value]
autotest_editor_rows = {
    private _box = (findDisplay IDD_EDITOR) displayCtrl IDC_EDITOR_VALUES;
    (allControls findDisplay IDD_EDITOR) select { ctrlParentControlsGroup _x isEqualTo _box && { !isNil { _x getVariable "storm_dev_editor_row" } } }
        apply { [(_x getVariable "storm_dev_editor_row") select 1, _x] }
};

[
    ["Nothing runs by itself", {
        // the first test that touches the add-on dev (#246): until now it has set no variable, only its functions are there
        {
            _x params ["_name", "_namespace"];
            private _variables = (allVariables _namespace) select { (_x select [0, 10]) isEqualTo "storm_dev_" && { (_x select [0, 14]) isNotEqualTo "storm_dev_fnc_" } };
            ["no variables of dev in the " + _name, _variables, []] call autotest_fnc_checkEqual;
        } forEach [["mission namespace", missionNamespace], ["ui namespace", uiNamespace], ["local namespace", localNamespace]];
        ["its functions are there", !isNil "storm_dev_fnc_editor_open" && { !isNil "storm_dev_fnc_feedback_run" }] call autotest_fnc_check;
    }],

    ["Scenarios", {
        // the preset editor and the feedback scenario, as the list of scenarios sees them
        {
            private _scenario = configFile >> "CfgMissions" >> "Missions" >> _x;
            [_x + " is there", isClass _scenario] call autotest_fnc_check;
            private _folder = getText (_scenario >> "directory");
            [_x + ": mission files", ["mission.sqm", "description.ext", "init.sqf"] select { !fileExists (_folder + "\" + _x) }, []] call autotest_fnc_checkEqual;
            private _name = getText (_scenario >> "briefingName");
            [_x + ": name", _name isNotEqualTo "" && { !("STR_" in _name) }, _name] call autotest_fnc_check;
        } forEach ["storm_dev_editor_Scenario", "storm_dev_feedback_Scenario"];
        private _text = getText (configFile >> "CfgMissions" >> "Missions" >> "storm_dev_feedback_Scenario" >> "overviewText");
        ["overview text of the feedback scenario", _text isNotEqualTo "" && { !("STR_" in _text) }, _text] call autotest_fnc_check;
    }],

    ["Action and settings", {
        uiNamespace setVariable ["storm_dev_editor_settings", nil];
        private _before = count actionIDs player;
        [] call storm_dev_fnc_editor_init;
        ["action is added", [{ count actionIDs player > (_this select 0) }, 5, [_before]] call autotest_fnc_waitFor] call autotest_fnc_check;

        private _settings = uiNamespace getVariable ["storm_dev_editor_settings", createHashMap];
        ["settings", ["name", "intensity", "duration", "live"] apply { _settings get _x }, ["myStorm", 0.75, 60, true]] call autotest_fnc_checkEqual;
        ["a base storm is chosen", (_settings get "base") isNotEqualTo ""] call autotest_fnc_check;
        _settings set ["base", STORM];
        // the effects of that storm, as choosing it in the dialog does
        _settings set ["effects", [STORM] call storm_dev_fnc_editor_baseEffects];
        _settings set ["duration", 0];
    }],

    ["Dialog", {
        disableSerialization;
        ["it opens", [] call storm_dev_fnc_editor_open] call autotest_fnc_check;
        ["only once", [] call storm_dev_fnc_editor_open, false] call autotest_fnc_checkEqual;
        private _display = findDisplay IDD_EDITOR;
        ["it is there", !isNull _display] call autotest_fnc_check;

        private _combo = _display displayCtrl IDC_EDITOR_BASE;
        ["base storm of the settings", _combo lbData lbCurSel _combo, STORM] call autotest_fnc_checkEqual;
        ["storms of the mod are listed", lbSize _combo > 5, lbSize _combo] call autotest_fnc_check;
        ["intensity as percent", ctrlText (_display displayCtrl IDC_EDITOR_INTENSITY_TEXT), "75 %"] call autotest_fnc_checkEqual;

        // the dialog doesn't send anything while it is filled
        uiSleep 0.5;
        ["no storm yet", isNil "storm_core_state"] call autotest_fnc_check;

        ["duration", "abc"] call storm_dev_fnc_editor_changed;
        ["wrong duration is ignored", (uiNamespace getVariable "storm_dev_editor_settings") get "duration", 0] call autotest_fnc_checkEqual;
        ["duration", " 30 "] call storm_dev_fnc_editor_changed;
        ["duration in seconds", (uiNamespace getVariable "storm_dev_editor_settings") get "duration", 30] call autotest_fnc_checkEqual;
        ["duration", "0"] call storm_dev_fnc_editor_changed;

        ["intensity", 0.5] call storm_dev_fnc_editor_changed;
        uiSleep 4;
        ["Live waits for a storm of the editor", isNil "storm_core_state"] call autotest_fnc_check;
    }],

    ["Start, Live and Stop", {
        ["start is sent", ["start"] call storm_dev_fnc_editor_request] call autotest_fnc_check;
        ["storm runs", [{ !isNil "storm_core_state" }, 10] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["its storm", storm_core_state get "storm", STORM] call autotest_fnc_checkEqual;
        ["status follows the storm", !isNil "storm_dev_editor_statusHandle"] call autotest_fnc_check;

        // three quick changes: one request after the last one
        private _revision = storm_core_revision;
        { ["intensity", _x] call storm_dev_fnc_editor_changed; uiSleep 0.5 } forEach [0.6, 0.7, 0.8];
        uiSleep 1;
        ["nothing while changing", storm_core_revision, _revision] call autotest_fnc_checkEqual;
        ["Live sends once", [{ storm_core_revision > (_this select 0) }, 6, [_revision]] call autotest_fnc_waitFor] call autotest_fnc_check;
        uiSleep 4;
        ["only once", storm_core_revision, _revision + 1] call autotest_fnc_checkEqual;
        ["with a short transition", round ((storm_core_state get "timeEnd") - (storm_core_state get "timeStart")), 3] call autotest_fnc_checkEqual;

        // a change right before Start is part of it: the short transition of Live must not replace the one of the dialog
        ["duration", "20"] call storm_dev_fnc_editor_changed;
        ["intensity", 0.5] call storm_dev_fnc_editor_changed;
        ["start"] call storm_dev_fnc_editor_request;
        uiSleep 4;
        ["Start isn't replaced", round ((storm_core_state get "timeEnd") - (storm_core_state get "timeStart")), 20] call autotest_fnc_checkEqual;
        ["duration", "0"] call storm_dev_fnc_editor_changed;

        ["stop is sent", ["stop"] call storm_dev_fnc_editor_request] call autotest_fnc_check;
        ["storm has ended", [{ isNil "storm_core_state" }, 20] call autotest_fnc_waitFor] call autotest_fnc_check;
        _revision = storm_core_revision;
        ["intensity", 0.4] call storm_dev_fnc_editor_changed;
        uiSleep 4;
        ["no Live after Stop", storm_core_revision, _revision] call autotest_fnc_checkEqual;
    }],

    ["Effects area", {
        disableSerialization;
        ["base", STORM] call storm_dev_fnc_editor_changed;
        private _settings = uiNamespace getVariable "storm_dev_editor_settings";
        ["effects of the base storm", ((_settings get "effects") get "fog") get "presets", [FOG]] call autotest_fnc_checkEqual;
        ["every loaded effect is listed", lbSize ((findDisplay IDD_EDITOR) displayCtrl IDC_EDITOR_EFFECTS), count ("true" configClasses (configFile >> "CfgStorm_Effects"))] call autotest_fnc_checkEqual;
        ["no change: the base storm", [] call storm_dev_fnc_editor_buildStorm, STORM] call autotest_fnc_checkEqual;

        ["effect", "fog"] call storm_dev_fnc_editor_changed;
        private _rows = call autotest_editor_rows;
        ["a row per value of the fog", _rows apply { _x select 0 }, ["viewdistance", "halfheight", "altitude"]] call autotest_fnc_checkEqual;

        private _sight = (_rows select { (_x select 0) isEqualTo "viewdistance" }) select 0 select 1;
        ["a value that fits is kept", [_sight, 200] call storm_dev_fnc_editor_setValue] call autotest_fnc_check;
        ["one outside the limits isn't", [_sight, 6000] call storm_dev_fnc_editor_setValue, false] call autotest_fnc_checkEqual;
        ["changes of the preset", (_settings get "values") get toLowerANSI FOG, createHashMapFromArray [["viewdistance", 200]]] call autotest_fnc_checkEqual;
        hintSilent "";

        ["coef", 0.5] call storm_dev_fnc_editor_changePresets;
        private _storm = [] call storm_dev_fnc_editor_buildStorm;
        ["a storm of the editor", "storm_dev_editor_" in _storm, _storm] call autotest_fnc_check;
        ["named as in the dialog", (["CfgStorms", _storm] call storm_core_fnc_getPreset) get "displayname", "myStorm"] call autotest_fnc_checkEqual;
        private _fog = ([_storm] call storm_core_fnc_getStormSlots) get "fog";
        ["fog with the changed value", (["CfgStorm_EffectPresets", _fog select 1] call storm_core_fnc_loadClass) get "viewdistance", 200] call autotest_fnc_checkEqual;
        ["coef of the fog", _fog select 2, 0.5] call autotest_fnc_checkEqual;

        // back to the value of the preset, and the fog off
        // through the code of the button of the row. ctrlActivate doesn't raise its ButtonClick event
        _sight sliderSetPosition 0.4;
        [(_sight getVariable "storm_dev_editor_row") select 5] call storm_dev_fnc_editor_resetRow;
        ["the row still exists", ctrlShown _sight] call autotest_fnc_check;
        ["the slider is back at the value of the storm", [(_sight getVariable "storm_dev_editor_row") select 2, sliderPosition _sight] call storm_dev_fnc_editor_sliderValue, 55] call autotest_fnc_checkEqual;
        ["the tooltip has the limits", ctrlTooltip _sight regexMatch "[\s\S]*0\.5 (to|bis) 5000[\s\S]*", ctrlTooltip _sight] call autotest_fnc_check;
        ["no changes left", toLowerANSI FOG in (_settings get "values"), false] call autotest_fnc_checkEqual;
        ["preset", ""] call storm_dev_fnc_editor_changePresets;
        _storm = [] call storm_dev_fnc_editor_buildStorm;
        ["fog off", "fog" in ([_storm] call storm_core_fnc_getStormSlots), false] call autotest_fnc_checkEqual;
        ["no rows without a preset", count call autotest_editor_rows, 0] call autotest_fnc_checkEqual;

        // a stackable effect
        ["effect", "particle"] call storm_dev_fnc_editor_changed;
        ["add", "storm_fx_particle_Snow_25"] call storm_dev_fnc_editor_changePresets;
        ["added to the storm", ((_settings get "effects") get "particle") get "presets", ["storm_fx_particle_Snow_25"]] call autotest_fnc_checkEqual;
        ["its values are shown", count call autotest_editor_rows > 5] call autotest_fnc_check;
        // a list can't have changed values, so the storm gets an effect preset of its own
        (_settings get "values") set [toLowerANSI SNOW, createHashMapFromArray [["interval", 0.5]]];
        private _slots = values ([[] call storm_dev_fnc_editor_buildStorm] call storm_core_fnc_getStormSlots);
        private _snow = (_slots select { (_x select 0) == "particle" }) param [0, ["", ""]] select 1;
        ["an own effect preset in the list", "storm_dev_editor_" in _snow, _snow] call autotest_fnc_check;
        ["with the changed value", (["CfgStorm_EffectPresets", _snow] call storm_core_fnc_loadClass) get "interval", 0.5] call autotest_fnc_checkEqual;
        ["remove", ""] call storm_dev_fnc_editor_changePresets;
        ["removed", ((_settings get "effects") get "particle") get "presets", []] call autotest_fnc_checkEqual;

        // an effect with types: one effect preset per type
        ["effect", "post"] call storm_dev_fnc_editor_changed;
        { ["add", _x] call storm_dev_fnc_editor_changePresets } forEach ["storm_fx_post_DB_30", BLUR, "storm_fx_post_FG_Storm"];
        ["the second blur replaces the first", ((_settings get "effects") get "post") get "presets", [BLUR, "storm_fx_post_FG_Storm"]] call autotest_fnc_checkEqual;
        _slots = values ([[] call storm_dev_fnc_editor_buildStorm] call storm_core_fnc_getStormSlots) select { (_x select 0) == "post" } apply { _x select 1 };
        _slots sort true;
        ["both are in the storm", _slots, [BLUR, "storm_fx_post_FG_Storm"]] call autotest_fnc_checkEqual;

        ["base", STORM] call storm_dev_fnc_editor_changed;
        ["a new base storm drops the changes", [] call storm_dev_fnc_editor_buildStorm, STORM] call autotest_fnc_checkEqual;
    }],

    ["Library, export and import", {
        disableSerialization;
        storm_dev_editor_libraryVariable = LIBRARY;
        profileNamespace setVariable [LIBRARY, nil];
        private _display = findDisplay IDD_EDITOR;
        [_display, "library"] call storm_dev_fnc_editor_showTab;
        ["the library is shown", ctrlShown (_display displayCtrl IDC_EDITOR_LIB_LIST)] call autotest_fnc_check;
        ["the effects aren't", ctrlShown (_display displayCtrl IDC_EDITOR_EFFECTS), false] call autotest_fnc_checkEqual;

        // a known change: fog thinner and weaker
        ["base", STORM] call storm_dev_fnc_editor_changed;
        private _settings = uiNamespace getVariable "storm_dev_editor_settings";
        (_settings get "values") set [toLowerANSI FOG, createHashMapFromArray [["viewdistance", 200]]];
        ((_settings get "effects") get "fog") set ["coef", 0.5];

        ["the dialog holds no entry", _settings get "entry", ""] call autotest_fnc_checkEqual;
        ["save", ["save"] call storm_dev_fnc_editor_library] call autotest_fnc_check;
        // otherwise the next save would ask
        ["it holds the saved one", _settings get "entry", "myStorm"] call autotest_fnc_checkEqual;
        private _library = profileNamespace getVariable [LIBRARY, []];
        ["one entry", count _library, 1] call autotest_fnc_checkEqual;
        private _entry = _library select 0;
        ["entry", _entry select [0, 5], [1, "myStorm", STORM, [["fog", [FOG], 0.5]], [[FOG, [["viewdistance", 200]]]]]] call autotest_fnc_checkEqual;
        ["save again replaces it", ["save"] call storm_dev_fnc_editor_library && { count (profileNamespace getVariable [LIBRARY, []]) isEqualTo 1 }] call autotest_fnc_check;

        private _config = [[_entry], "custom_"] call storm_dev_fnc_editor_exportConfig;
        {
            [format ["config text: %1", _x], _x in _config, _config] call autotest_fnc_check;
        } forEach [
            "import editortest_Static from CfgStorms;",
            "class custom_myStorm: editortest_Static {",
            "displayName = ""myStorm"";",
            "fog_viewDistance = 200;",
            "fog_coef = 0.5;"
        ];
        ["no effect preset for a single value", "CfgStorm_EffectPresets" in _config, false] call autotest_fnc_checkEqual;

        // a list with changed values, an effect with types, and the fog off
        private _mixed = [1, "mixed", STORM, [["fog", [], 1], ["particle", [SNOW], 1], ["post", [BLUR], 0.5]], [[SNOW, [["interval", 0.5]]]], ""];
        _config = [[_mixed], "custom_"] call storm_dev_fnc_editor_exportConfig;
        {
            [format ["config text: %1", _x], _x in _config, _config] call autotest_fnc_check;
        } forEach [
            "import storm_fx_particle_Snow_25 from CfgStorm_EffectPresets;",
            "class custom_mixed_fx_particle_Snow_25: storm_fx_particle_Snow_25 {",
            "particles[] = {""custom_mixed_fx_particle_Snow_25""};",
            "class postProcessing { blur = ""storm_fx_post_DB_20""; };",
            "postProcessing_coef = 0.5;",
            "fog = """";"
        ];
        private _twice = ([[_entry, _entry], "custom_"] call storm_dev_fnc_editor_exportConfig) splitString toString [10];
        ["two storms import each class once", count (_twice select { "import editortest_Static" in _x }), 1] call autotest_fnc_checkEqual;
        private _classes = (_twice select { "class custom_" in _x }) apply { toLowerANSI ((_x splitString " :") select 1) };
        ["every class once", count _classes, count (_classes arrayIntersect _classes)] call autotest_fnc_checkEqual;

        // editor text survives export and import unchanged
        ["exportText"] call storm_dev_fnc_editor_library;
        private _text = ctrlText (_display displayCtrl IDC_EDITOR_LIB_TEXT);
        ["editor text reads back", parseSimpleArray _text, _entry] call autotest_fnc_checkEqual;
        ["import", ["import"] call storm_dev_fnc_editor_library] call autotest_fnc_check;
        _library = profileNamespace getVariable [LIBRARY, []];
        ["imported under a free name", _library apply { _x select 1 }, ["myStorm", "myStorm_2"]] call autotest_fnc_checkEqual;
        ["same content", (_library select 1) select [2, 3], _entry select [2, 3]] call autotest_fnc_checkEqual;

        // the export is still in the field, but the player has copied the text of another storm, with an umlaut
        private _other = +_entry;
        _other set [1, "Stürmchen"];
        // the game only reads the clipboard while its window has the focus
        if ( isGameFocused ) then {
            forceUnicode 1;
            copyToClipboard str _other;
            forceUnicode 1;
            private _clipboard = copyFromClipboard;
            ["condition: the clipboard holds it", _clipboard isEqualTo str _other, _clipboard] call autotest_fnc_check;
            ["import from the clipboard", ["import"] call storm_dev_fnc_editor_library] call autotest_fnc_check;
            _library = profileNamespace getVariable [LIBRARY, []];
            ["it is the text from there", (_library select -1) select 1, "Stürmchen"] call autotest_fnc_checkEqual;
            _library deleteAt (count _library - 1);
            profileNamespace setVariable [LIBRARY, _library];
        } else {
            ["the window has no focus: import from the clipboard not tested"] call autotest_fnc_log;
        };
        (_display displayCtrl IDC_EDITOR_LIB_TEXT) ctrlSetText str _other;
        ["import with an umlaut from the field", ["import"] call storm_dev_fnc_editor_library] call autotest_fnc_check;
        _library = profileNamespace getVariable [LIBRARY, []];
        ["it has the name", (_library select -1) select 1, "Stürmchen"] call autotest_fnc_checkEqual;
        _library deleteAt (count _library - 1);
        profileNamespace setVariable [LIBRARY, _library];

        // what doesn't fit
        private _wrong = +_entry;
        _wrong set [0, 99];
        ["another format version", ([_wrong, true] call storm_dev_fnc_editor_fromEntry) select 0, false] call autotest_fnc_checkEqual;
        _wrong = +_entry;
        _wrong set [4, [[FOG, [["viewdistance", 7000], ["halfheight", 50]]], ["autotest_unknown", [["value", 1]]]]];
        ([_wrong, true] call storm_dev_fnc_editor_fromEntry) params ["_fits", "_messages"];
        ["values that don't fit are left out", [_fits, count _messages], [true, 2]] call autotest_fnc_checkEqual;
        _wrong = +_entry;
        _wrong set [3, [["fog", [FOG, "fogtest_fx_13"], 5]]];
        ([_wrong, true] call storm_dev_fnc_editor_fromEntry) params ["", "_exclusiveMessages", "_exclusive"];
        ["one preset for an exclusive effect, and the coef of the base storm", _exclusive select 3, [["fog", [FOG], 1]]] call autotest_fnc_checkEqual;
        ["with a message for both", count _exclusiveMessages, 2] call autotest_fnc_checkEqual;

        // pasted text is only stored as far as it fits: no config from it, no wrong types in the library
        _wrong = +_entry;
        _wrong set [3, [["fog"" }; class evil { x = 1", [FOG], 0.5], ["fog", [FOG], 0.5]]];
        _wrong set [4, [[FOG, [["viewdistance", 7000], ["blurriness", 1], ["halfheight", 50]]]]];
        _wrong set [5, [1, 2]];
        (_display displayCtrl IDC_EDITOR_LIB_TEXT) ctrlSetText str _wrong;
        ["import with wrong parts", ["import"] call storm_dev_fnc_editor_library] call autotest_fnc_check;
        private _stored = (profileNamespace getVariable [LIBRARY, []]) select -1;
        ["only what fits is stored", _stored select [3, 3], [[["fog", [FOG], 0.5]], [[FOG, [["halfheight", 50]]]], ""]] call autotest_fnc_checkEqual;
        ["its config text has no foreign class", "evil" in ([[_stored]] call storm_dev_fnc_editor_exportConfig), false] call autotest_fnc_checkEqual;
        // deleteAt takes no negative index
        private _kept = profileNamespace getVariable [LIBRARY, []];
        _kept deleteAt (count _kept - 1);
        profileNamespace setVariable [LIBRARY, _kept];
        {
            (_display displayCtrl IDC_EDITOR_LIB_TEXT) ctrlSetText _x;
            [format ["broken text isn't imported: %1", _x], ["import"] call storm_dev_fnc_editor_library, false] call autotest_fnc_checkEqual;
        } forEach [
            "[1, ""x""", "nothing", "[1, 2, 3]", "[[1, 5, 7, 8, 9, 10]]",
            // elements without a value
            "[nil]", "[1, nil, ""fogtest_Static"", [], [], """"]", "[1, ""x"", ""fogtest_Static"", [[nil, [], 1]], [], """"]"
        ];
        ["the library is unchanged", count (profileNamespace getVariable [LIBRARY, []]), 2] call autotest_fnc_checkEqual;

        // load into the dialog
        ["base", "Sandstorm"] call storm_dev_fnc_editor_changed;
        (_display displayCtrl IDC_EDITOR_LIB_LIST) lbSetCurSel 0;
        ["load", ["load"] call storm_dev_fnc_editor_library] call autotest_fnc_check;
        ["base storm is back", _settings get "base", STORM] call autotest_fnc_checkEqual;
        ["values are back", (_settings get "values") get toLowerANSI FOG, createHashMapFromArray [["viewdistance", 200]]] call autotest_fnc_checkEqual;
        ["coef is back", ((_settings get "effects") get "fog") get "coef", 0.5] call autotest_fnc_checkEqual;
        ["the built storm has them", (([[] call storm_dev_fnc_editor_buildStorm] call storm_core_fnc_getStormSlots) get "fog") select 2, 0.5] call autotest_fnc_checkEqual;

        (_display displayCtrl IDC_EDITOR_LIB_LIST) lbSetCurSel 1;
        ["duplicate"] call storm_dev_fnc_editor_library;
        _settings set ["name", "autotestRenamed"];
        ["rename", ["rename"] call storm_dev_fnc_editor_library] call autotest_fnc_check;
        ["names", (profileNamespace getVariable [LIBRARY, []]) apply { _x select 1 }, ["myStorm", "myStorm_2", "autotestRenamed"]] call autotest_fnc_checkEqual;

        // an entry with an effect of a mod that isn't loaded: the config text for a mission must not name it
        private _foreign = +_entry;
        _foreign set [1, "autotestForeign"];
        _foreign set [3, [["autotest_noEffect", ["autotest_noPreset"], 1], ["fog", [FOG], 0.5]]];
        private _withForeign = profileNamespace getVariable [LIBRARY, []];
        _withForeign pushBack _foreign;
        profileNamespace setVariable [LIBRARY, _withForeign];
        [_display, 3] call storm_dev_fnc_editor_fillLibrary;
        ["config text of an entry", ["exportConfig"] call storm_dev_fnc_editor_library] call autotest_fnc_check;
        _text = ctrlText (_display displayCtrl IDC_EDITOR_LIB_TEXT);
        ["only what is loaded", ["custom_autotestForeign" in _text, "autotest_no" in _text], [true, false]] call autotest_fnc_checkEqual;

        // new: the base storm without changes, under a free name
        ["new", ["new"] call storm_dev_fnc_editor_library] call autotest_fnc_check;
        ["free name, no entry", [_settings get "name", _settings get "entry"], ["myStorm_3", ""]] call autotest_fnc_checkEqual;
        ["no changes", [] call storm_dev_fnc_editor_buildStorm, STORM] call autotest_fnc_checkEqual;

        [_display, "effects"] call storm_dev_fnc_editor_showTab;
        hintSilent "";
    }],

    ["Time, place and weather", {
        params ["_ctx"];
        disableSerialization;
        private _display = findDisplay IDD_EDITOR;
        private _date = date;
        private _weather = [overcast, rain, fogParams, wind];
        private _position = getPosATL player;
        [_display, "place"] call storm_dev_fnc_editor_showTab;
        ["the area is shown", ctrlShown (_display displayCtrl IDC_EDITOR_DATE)] call autotest_fnc_check;

        // config of all mods
        private _editor = configFile >> "CfgStorm_Editor";
        {
            private _world = configName _x;
            {
                [format ["spot %1 %2", _world, configName _x], count getArray (_x >> "position") isEqualTo 3 && { getText (_x >> "displayName") isNotEqualTo "" }] call autotest_fnc_check;
            } forEach ("true" configClasses _x);
        } forEach ("true" configClasses (_editor >> "Spots"));
        {
            private _time = getNumber (_x >> "time");
            [format ["time %1", configName _x], _time >= 0 && { _time < 24 }, _time] call autotest_fnc_check;
        } forEach ("true" configClasses (_editor >> "Times"));
        {
            private _values = [getNumber (_x >> "overcast"), getNumber (_x >> "rain")] + getArray (_x >> "fog");
            [format ["weather %1", configName _x], count getArray (_x >> "wind") isEqualTo 2 && { count _values isEqualTo 5 } && { _values findIf { _x < 0 || _x > 1 } isEqualTo -1 }, _values] call autotest_fnc_check;
        } forEach ("true" configClasses (_editor >> "Weather"));
        ["spots of Altis", count (["Altis"] call storm_dev_fnc_editor_spots) > 0] call autotest_fnc_check;

        // date and time through setDate
        ["date", ["date", "2031-03-07"] call storm_dev_fnc_editor_place] call autotest_fnc_check;
        ["date is set", date select [0, 3], [2031, 3, 7]] call autotest_fnc_checkEqual;
        ["a wrong date isn't", ["date", "2031-13-07"] call storm_dev_fnc_editor_place, false] call autotest_fnc_checkEqual;
        ["the field shows the date", ctrlText (_display displayCtrl IDC_EDITOR_DATE), "2031-03-07"] call autotest_fnc_checkEqual;
        ["time", ["time", 18.5] call storm_dev_fnc_editor_place] call autotest_fnc_check;
        ["time is set", date select [3, 2], [18, 30]] call autotest_fnc_checkEqual;
        ["the field shows the time", ctrlText (_display displayCtrl IDC_EDITOR_TIME_TEXT), "18:30"] call autotest_fnc_checkEqual;
        ["quick pick", ["times", "Dawn"] call storm_dev_fnc_editor_place] call autotest_fnc_check;
        ["time of the quick pick", date select [3, 2], [5, 30]] call autotest_fnc_checkEqual;

        // weather before the storm: only without a storm
        ["no storm runs", [{ isNil "storm_core_state" }, 15] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["kept at the start", count ((uiNamespace getVariable "storm_dev_editor_settings") get "weather"), 4] call autotest_fnc_checkEqual;
        ["template", ["weatherApply", "Rain"] call storm_dev_fnc_editor_place] call autotest_fnc_check;
        ["clouds of the template", abs (overcast - 0.9) < 0.01, overcast] call autotest_fnc_check;
        ["take current", ["weatherTake"] call storm_dev_fnc_editor_place] call autotest_fnc_check;
        ["weatherApply", "Clear"] call storm_dev_fnc_editor_place;
        ["reset", ["weatherReset"] call storm_dev_fnc_editor_place] call autotest_fnc_check;
        ["the kept weather is back", abs (overcast - 0.9) < 0.01, overcast] call autotest_fnc_check;
        hintSilent "";

        // terrain change: only the checks, loading would end the autotest
        private _terrains = ([] call storm_dev_fnc_editor_terrains) apply { toLowerANSI (_x select 0) };
        ["terrains include Altis and this one", "altis" in _terrains && { toLowerANSI worldName in _terrains }, _terrains] call autotest_fnc_check;
        ["no change to this terrain", [worldName, false] call storm_dev_fnc_editor_changeTerrain, false] call autotest_fnc_checkEqual;
        ["no change to an unknown one", ["autotest_noTerrain", false] call storm_dev_fnc_editor_changeTerrain, false] call autotest_fnc_checkEqual;

        setDate _date;
        _weather params ["_overcast", "_rain", "_fog", "_wind"];
        0 setOvercast _overcast;
        0 setRain _rain;
        0 setFog _fog;
        setWind [_wind select 0, _wind select 1, true];
        forceWeatherChange;
        player setPosATL _position;
        [_display, "effects"] call storm_dev_fnc_editor_showTab;
    }, 40],

    ["Export of a storm of a mission", {
        // a storm of the mission without a storm of a mod as parent
        private _text = ["fogtest_Static", false] call storm_dev_fnc_editor_exportPreset;
        private _entry = parseSimpleArray _text;
        ["editor text", count _entry, 6] call autotest_fnc_checkEqual;
        ["starts from a storm of a mod", isClass (configFile >> "CfgStorms" >> (_entry select 2)), _entry select 2] call autotest_fnc_check;
        ([_entry, true] call storm_dev_fnc_editor_fromEntry) params ["_fits", "_messages"];
        ["the editor can load it", [_fits, _messages], [true, []]] call autotest_fnc_checkEqual;

        // a storm added by script, with a changed preset
        private _modStorm = configName (("getNumber (_x >> 'scope') isEqualTo 2" configClasses (configFile >> "CfgStorms")) select 0);
        ["autotest_export_fog", FOG, createHashMapFromArray [["viewdistance", 200]]] call storm_core_fnc_addEffectPreset;
        ["autotest_export", _modStorm, createHashMapFromArray [["fog", "autotest_export_fog"], ["fog_coef", 0.5]]] call storm_core_fnc_addStorm;
        _entry = parseSimpleArray (["autotest_export", false] call storm_dev_fnc_editor_exportPreset);
        ["base storm it was added from", _entry select 2, _modStorm] call autotest_fnc_checkEqual;
        ["fog with the preset of the mod", (_entry select 3) select { (_x select 0) == "fog" }, [["fog", [FOG], 0.5]]] call autotest_fnc_checkEqual;
        ["and the changed value", _entry select 4, [[FOG, [["viewdistance", 200]]]]] call autotest_fnc_checkEqual;
        ["unknown storm", ["autotest_noStorm", false] call storm_dev_fnc_editor_exportPreset, ""] call autotest_fnc_checkEqual;

        storm_core_addedPresets deleteAt "autotest_export_fog";
        storm_core_addedStorms deleteAt "autotest_export";
    }],

    ["Everything is as before", {
        (findDisplay IDD_EDITOR) closeDisplay 2;
        ["dialog is closed", [{ isNull findDisplay IDD_EDITOR }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["status stops", isNil "storm_dev_editor_statusHandle"] call autotest_fnc_check;
        { if ( (player actionParams _x) select 0 regexMatch ".*STORM.*" ) then { player removeAction _x } } forEach actionIDs player;
        uiNamespace setVariable ["storm_dev_editor_settings", nil];
        storm_dev_editor_running = nil;
        storm_core_addedPresets = nil;
        storm_core_addedStorms = nil;
        autotest_editor_rows = nil;
        profileNamespace setVariable [LIBRARY, nil];
        storm_dev_editor_libraryVariable = nil;
        [5] call autotest_helper_fnc_checkClean;
    }]
]
