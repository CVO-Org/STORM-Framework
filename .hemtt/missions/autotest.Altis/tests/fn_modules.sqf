/*
* Author: Zorn
* The storm module: as in Eden with and without triggers, and the dialog of Zeus with its warnings. Uses the fake effects of the storm suite.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["modules"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

#define SLOT_A "autotest_client_client_A"

// the Zeus dialog, see addons\modules\script_component.hpp
#define IDC_OK 1
#define IDC_CANCEL 2
#define IDC_TITLE 30002
#define IDC_ACTION 58101
#define IDC_PRESET 58102
#define IDC_DURATION 58103
#define IDC_DURATION_EDIT 58104
#define IDC_INTENSITY 58105
#define IDC_INTENSITY_EDIT 58106
#define IDC_MODIFIERS 58111
#define IDC_VIEW_DISTANCE 58112

// the message of BIS_fnc_guiMessage
#define MESSAGE (uiNamespace getVariable ["RscDisplayCommonMessage_display", displayNull])
#define IDC_MESSAGE_TEXT 235102
#define IDC_MESSAGE_OK 235106
#define IDC_MESSAGE_CANCEL 235107

[
    ["Config of the module", {
        private _config = configFile >> "CfgVehicles" >> "storm_modules_Storm";

        ["visible in Eden", getNumber (_config >> "scope"), 2] call autotest_fnc_checkEqual;
        ["visible in Zeus", getNumber (_config >> "scopeCurator"), 2] call autotest_fnc_checkEqual;
        ["listed in CfgPatches, Zeus needs it", "storm_modules_Storm" in getArray (configFile >> "CfgPatches" >> "storm_modules" >> "units")] call autotest_fnc_check;
        ["category exists", isClass (configFile >> "CfgFactionClasses" >> getText (_config >> "category"))] call autotest_fnc_check;
        ["function exists", !isNil { missionNamespace getVariable getText (_config >> "function") }] call autotest_fnc_check;
        ["dialog exists", isClass (configFile >> getText (_config >> "curatorInfoType"))] call autotest_fnc_check;
        {
            private _control = getText (_config >> "Attributes" >> _x >> "control");
            ["control of " + _x, isClass (configFile >> "Cfg3DEN" >> "Attributes" >> _control)] call autotest_fnc_check;
        } forEach ["Action", "Preset", "Modifiers", "Duration", "Intensity", "ViewDistance"];

        private _default = call compile getText (_config >> "Attributes" >> "Preset" >> "defaultValue");
        ["the default is the first storm of the list", _default, (["CfgStorms"] call storm_core_fnc_listPresets) select 0 select 0] call autotest_fnc_checkEqual;
    }],

    ["Module from Eden without a trigger", {
        call autotest_helper_fnc_fakeEffects;

        private _logic = [["START", "fake_Sand", 5, 0.8]] call autotest_helper_fnc_createModule;
        ["storm starts", [{ !isNil "storm_core_state" }, 10] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["preset", storm_core_state get "storm", "fake_Sand"] call autotest_fnc_checkEqual;
        ["intensity", ((storm_core_state get "slots") get SLOT_A) select 3, 0.8] call autotest_fnc_checkEqual;
        private _duration = (storm_core_state get "timeEnd") - (storm_core_state get "timeStart");
        ["duration in seconds", abs (_duration - 5) < 0.01, _duration] call autotest_fnc_check;

        private _revision = storm_core_revision;
        uiSleep 3;
        ["only one request", storm_core_revision, _revision] call autotest_fnc_checkEqual;
        deleteVehicle _logic;
    }],

    ["Module from Eden with modifiers", {
        private _revision = storm_core_revision;
        private _logic = [["START", "fake_Sand", 0, 1, "full, NoAll"]] call autotest_helper_fnc_createModule;
        ["request arrives", [{ storm_core_revision > (_this select 0) }, 10, [_revision]] call autotest_fnc_waitFor] call autotest_fnc_check;
        private _slots = storm_core_state get "slots";
        ["coefficient of the modifier", (_slots get "autotest_excl") select 3, 1] call autotest_fnc_checkEqual;
        ["the other one takes an effect out", (_slots getOrDefault ["autotest_all_all_A", [0, 0, 0, 0]]) select 3, 0] call autotest_fnc_checkEqual;
        deleteVehicle _logic;
    }],

    ["A second module ends the storm", {
        private _logic = [["STOP", "fake_Sand", 1, 1]] call autotest_helper_fnc_createModule;
        ["stop arrives", [{ isNil "storm_core_state" || { (storm_core_state get "storm") isEqualTo "" } }, 10] call autotest_fnc_waitFor] call autotest_fnc_check;
        [5] call autotest_helper_fnc_checkClean;
        deleteVehicle _logic;
    }],

    ["View distance of a module", {
        private _fnc_read = { ["fog", "viewDistance", "View distance", _this] call storm_modules_fnc_readNumber };
        ["numbers and an empty field", ["60", " 60,5 ", ""] apply { _x call _fnc_read }, [[60, ""], [60.5, ""], ["", ""]]] call autotest_fnc_checkEqual;
        {
            (_x call _fnc_read) params ["_number", "_problem"];
            [format ["'%1' is ignored with a text", _x], [_number, _x in _problem], ["", true]] call autotest_fnc_checkEqual;
        } forEach ["abc", "0", "-5", "6000"];

        // what the storm makes of it: the field wins over the modifier and over the list of fog presets
        {
            _x params ["_text", "_effectPresets", "_viewDistance", "_expected"];
            private _modifiers = [["LessFog"], _effectPresets, _viewDistance] call storm_modules_fnc_joinModifiers;
            private _fog = ((["Sandstorm", _modifiers] call storm_core_fnc_getStormSlots) getOrDefault ["fog", ["", ""]]) select 1;
            [_text, (["CfgStorm_EffectPresets", _fog] call storm_core_fnc_loadClass) getOrDefault ["viewdistance", -1], _expected] call autotest_fnc_checkEqual;
        } forEach [
            ["empty: the value of LessFog", ["", "", "", "", ""], "", 100],
            ["filled in: it wins over LessFog", ["", "", "", "", ""], 60, 60],
            ["also over a fog preset", ["", "", "fogtest_fx_13", "", ""], 60, 60]
        ];

        // an unknown storm: the request is only read here, core rejects it
        private _handler = ["storm_core_request", { autotest_modules_request = _this }] call CBA_fnc_addEventHandler;
        {
            _x params ["_text", "_expected"];
            autotest_modules_request = nil;
            private _logic = [["START", "autotest_noStorm", 0, 1, "Red", _text]] call autotest_helper_fnc_createModule;
            ["request arrives", [{ !isNil "autotest_modules_request" }, 10] call autotest_fnc_waitFor] call autotest_fnc_check;
            private _modifiers = (missionNamespace getVariable ["autotest_modules_request", [0, 0, 0, []]]) select 3;
            [format ["modifiers with '%1'", _text], _modifiers apply { if ( _x isEqualType "" ) then { _x } else { _x get "fog_viewDistance" } }, _expected] call autotest_fnc_checkEqual;
            deleteVehicle _logic;
        } forEach [["77", ["Red", 77]], ["abc", ["Red"]], ["", ["Red"]]];
        ["storm_core_request", _handler] call CBA_fnc_removeEventHandler;
        autotest_modules_request = nil;
    }],

    ["Module without attributes does nothing", {
        private _revision = storm_core_revision;
        private _logic = [] call autotest_helper_fnc_createModule;
        ["the module ran", [{ _logic getVariable ["bis_fnc_moduleInit_status", false] }, 10] call autotest_fnc_waitFor] call autotest_fnc_check;
        uiSleep 2;
        ["no request", storm_core_revision, _revision] call autotest_fnc_checkEqual;
        deleteVehicle _logic;
    }],

    ["Modules with triggers, one after another", {
        call autotest_helper_fnc_fakeEffects;
        autotest_triggerStart = false;
        autotest_triggerStop = false;

        private _triggers = ["autotest_triggerStart", "autotest_triggerStop"] apply {
            private _trigger = createTrigger ["EmptyDetector", [0, 0, 0], false];
            _trigger setTriggerActivation ["NONE", "PRESENT", true];
            _trigger setTriggerStatements [_x, "", ""];
            _trigger
        };
        private _revision = storm_core_revision;
        private _modules = [
            [["START", "fake_Sand", 2, 0.6], [_triggers select 0]] call autotest_helper_fnc_createModule,
            [["STOP", "", 2, 1], [_triggers select 1]] call autotest_helper_fnc_createModule
        ];

        uiSleep 4;
        ["nothing happens before the trigger", storm_core_revision, _revision] call autotest_fnc_checkEqual;

        autotest_triggerStart = true;
        ["the first trigger starts the storm", [{ !isNil "storm_core_state" }, 15] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["preset", (missionNamespace getVariable ["storm_core_state", createHashMap]) get "storm", "fake_Sand"] call autotest_fnc_checkEqual;

        autotest_triggerStart = false;
        uiSleep 5;
        ["the storm goes on when the trigger is inactive", storm_core_revision, _revision + 1] call autotest_fnc_checkEqual;

        autotest_triggerStop = true;
        ["the second trigger ends it", [{ isNil "storm_core_state" }, 15] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["with one request", storm_core_revision, _revision + 2] call autotest_fnc_checkEqual;

        autotest_triggerStart = true;
        ["a repeatable trigger starts it again", [{ !isNil "storm_core_state" }, 15] call autotest_fnc_waitFor] call autotest_fnc_check;

        { deleteVehicle _x } forEach (_modules + _triggers);
        autotest_triggerStart = nil;
        autotest_triggerStop = nil;
        [0] call storm_core_fnc_stop;
        [5] call autotest_helper_fnc_checkClean;
    }],

    // from here on the player is a Zeus, but the interface of Zeus stays closed
    ["Dialog opens with all storms", {
        params ["_ctx"];
        disableSerialization;
        private _curator = (createGroup [sideLogic, true]) createUnit ["ModuleCurator_F", [0, 0, 0], [], 0, "NONE"];
        player assignCurator _curator;
        _ctx set ["curator", _curator];
        ["the player is a Zeus", [{ !isNull getAssignedCuratorLogic player }, 10] call autotest_fnc_waitFor] call autotest_fnc_check;

        storm_modules_lastInput = nil;
        private _logic = [] call autotest_helper_fnc_createModule;
        private _display = [_logic] call autotest_helper_fnc_openDialog;
        ["dialog is open", !isNull _display] call autotest_fnc_check;

        private _combo = _display displayCtrl IDC_PRESET;
        private _entries = [];
        for "_i" from 0 to (lbSize _combo - 1) do { _entries pushBack [_combo lbData _i, _combo lbText _i] };
        ["same list as core", _entries, ["CfgStorms"] call storm_core_fnc_listPresets] call autotest_fnc_checkEqual;
        ["storm of the mission with its display name", ["autotest_storm_A", "Storm A"] in _entries] call autotest_fnc_check;
        ["no base class", _entries findIf { (_x select 0) == "autotest_storm_base" }, -1] call autotest_fnc_checkEqual;
        private _wrong = [];
        for "_i" from 0 to (lbSize _combo - 1) do {
            private _name = _combo lbData _i;
            private _lines = (_combo lbTooltip _i) splitString toString [10];
            // the storms of the mod also say what they are like
            private _isOurs = "storm_presets" in configSourceAddonList (configFile >> "CfgStorms" >> _name);
            if ( (_lines param [count _lines - 1, ""]) isNotEqualTo _name || { _isOurs && { count _lines < 2 } } ) then { _wrong pushBack [_name, _lines] };
        };
        ["tooltip: description and class name", _wrong, []] call autotest_fnc_checkEqual;

        ["title", ctrlText (_display displayCtrl IDC_TITLE) isNotEqualTo ""] call autotest_fnc_check;
        ["starts with: first storm", lbCurSel _combo, 0] call autotest_fnc_checkEqual;
        ["starts with: 10 minutes", sliderPosition (_display displayCtrl IDC_DURATION), 10] call autotest_fnc_checkEqual;
        ["starts with: 100 percent", sliderPosition (_display displayCtrl IDC_INTENSITY), 100] call autotest_fnc_checkEqual;
        ["numbers next to the sliders", [IDC_DURATION_EDIT, IDC_INTENSITY_EDIT] apply { ctrlText (_display displayCtrl _x) }, ["10", "100"]] call autotest_fnc_checkEqual;

        // everything is on the screen
        (ctrlPosition (_display displayCtrl IDC_TITLE)) params ["_left", "_top", "_width"];
        (ctrlPosition (_display displayCtrl IDC_OK)) params ["", "_okTop", "", "_okHeight"];
        private _fits = _left >= safeZoneX && { _left + _width <= safeZoneX + safeZoneW } && { _top >= safeZoneY } && { _okTop + _okHeight <= safeZoneY + safeZoneH };
        ["fits on the screen", _fits, [_left, _top, _width, _okTop, _okHeight]] call autotest_fnc_check;

        private _revision = storm_core_revision;
        (_display displayCtrl IDC_CANCEL) ctrlActivate true;
        ["cancel closes the dialog", [{ isNull _display }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["the module is gone", [{ isNull _logic }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        uiSleep 1;
        ["no request", storm_core_revision, _revision] call autotest_fnc_checkEqual;
    }],

    ["Dialog starts a storm", {
        disableSerialization;
        call autotest_helper_fnc_fakeEffects;
        // not in the config, so it is at the end of the list as "not found". It can be requested all the same
        storm_modules_lastInput = [false, "fake_Sand", 600, 1];

        private _logic = [] call autotest_helper_fnc_createModule;
        private _display = [_logic] call autotest_helper_fnc_openDialog;
        private _combo = _display displayCtrl IDC_PRESET;
        ["last storm is selected", _combo lbData lbCurSel _combo, "fake_Sand"] call autotest_fnc_checkEqual;
        ["unknown storm is marked", (_combo lbText lbCurSel _combo) isNotEqualTo "fake_Sand"] call autotest_fnc_check;

        // the check marks follow the storm
        private _list = _display displayCtrl IDC_MODIFIERS;
        private _modifiers = [];
        for "_i" from 0 to (lbSize _list - 1) do { _modifiers pushBack [_list lbData _i, _list lbText _i] };
        ["modifiers of the storm", _modifiers, [["Full", "Fake Full"], ["NoAll", "Fake NoAll"]]] call autotest_fnc_checkEqual;
        ["none is chosen", [_list] call storm_modules_fnc_readModifiers, []] call autotest_fnc_checkEqual;
        [_list, 0] call storm_modules_fnc_checkModifier;
        [_list, 1] call storm_modules_fnc_checkModifier;
        ["both are chosen", [_list] call storm_modules_fnc_readModifiers, ["Full", "NoAll"]] call autotest_fnc_checkEqual;
        [_list, 1] call storm_modules_fnc_checkModifier;
        ["the second one is off again", [_list] call storm_modules_fnc_readModifiers, ["Full"]] call autotest_fnc_checkEqual;
        private _storm = lbCurSel _combo;
        _combo lbSetCurSel 0;
        ["another storm has other modifiers", [_list] call storm_modules_fnc_readModifiers, []] call autotest_fnc_checkEqual;
        _combo lbSetCurSel _storm;
        ["and they are off when it comes back", [_list] call storm_modules_fnc_readModifiers, []] call autotest_fnc_checkEqual;
        [_list, 0] call storm_modules_fnc_checkModifier;

        (_display displayCtrl IDC_DURATION) sliderSetPosition 2;
        (_display displayCtrl IDC_INTENSITY) sliderSetPosition 60;
        (_display displayCtrl IDC_OK) ctrlActivate true;

        ["storm starts", [{ !isNil "storm_core_state" }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["preset", storm_core_state get "storm", "fake_Sand"] call autotest_fnc_checkEqual;
        private _duration = (storm_core_state get "timeEnd") - (storm_core_state get "timeStart");
        ["2 minutes", abs (_duration - 120) < 0.1, _duration] call autotest_fnc_check;
        private _to = ((storm_core_state get "slots") get SLOT_A) select 3;
        ["60 percent", abs (_to - 0.6) < 0.001, _to] call autotest_fnc_check;
        _to = ((storm_core_state get "slots") get "autotest_excl") select 3;
        ["modifier: no coefficient of 0.5 any more", abs (_to - 0.6) < 0.001, _to] call autotest_fnc_check;
        ["dialog is closed", [{ isNull _display }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["the module is gone", [{ isNull _logic }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
    }],

    ["Dialog ends the storm", {
        disableSerialization;
        private _logic = [] call autotest_helper_fnc_createModule;
        private _display = [_logic] call autotest_helper_fnc_openDialog;
        ["remembers the duration", sliderPosition (_display displayCtrl IDC_DURATION), 2] call autotest_fnc_checkEqual;
        ["remembers the modifiers", [_display displayCtrl IDC_MODIFIERS] call storm_modules_fnc_readModifiers, ["Full"]] call autotest_fnc_checkEqual;

        (_display displayCtrl IDC_ACTION) lbSetCurSel 1;
        [_display] call storm_modules_fnc_zeusUpdate;
        ["storm, modifiers, view distance and intensity are off", [IDC_PRESET, IDC_MODIFIERS, IDC_VIEW_DISTANCE, IDC_INTENSITY, IDC_INTENSITY_EDIT] apply { ctrlEnabled (_display displayCtrl _x) }, [false, false, false, false, false]] call autotest_fnc_checkEqual;
        ["duration is on", ctrlEnabled (_display displayCtrl IDC_DURATION)] call autotest_fnc_check;

        (_display displayCtrl IDC_DURATION) sliderSetPosition 0;
        (_display displayCtrl IDC_OK) ctrlActivate true;
        ["dialog is closed", [{ isNull _display }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        [5] call autotest_helper_fnc_checkClean;
    }],

    ["Warning: cancel, then continue", {
        disableSerialization;
        call autotest_helper_fnc_fakeEffects;
        autotest_fnc_fakeWarnings = { params ["", "_target", "_duration"]; [[], [format ["Warning %1 %2", _target, _duration]]] select (_duration < 600) };
        (storm_core_classCache get "cfgstorm_effects/autotest_server") set ["getwarnings", "autotest_fnc_fakeWarnings"];
        ["a modifier changes the warning", ["fake_Sand", 60, 0.5, overcast, ["Full"]] call storm_core_fnc_getWarnings, ["Warning 0.5 60"]] call autotest_fnc_checkEqual;
        storm_modules_lastInput = [false, "fake_Sand", 60, 0.5];

        private _logic = [] call autotest_helper_fnc_createModule;
        private _display = [_logic] call autotest_helper_fnc_openDialog;
        private _revision = storm_core_revision;

        (_display displayCtrl IDC_OK) ctrlActivate true;
        ["message opens", [{ !isNull MESSAGE }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        uiSleep 0.5;
        // coef 0.5 of the storm times 50 percent
        private _text = ctrlText (MESSAGE displayCtrl IDC_MESSAGE_TEXT);
        ["it shows the warning", "Warning 0.25 60" in _text, _text] call autotest_fnc_check;
        ["no request yet", storm_core_revision, _revision] call autotest_fnc_checkEqual;

        (MESSAGE displayCtrl IDC_MESSAGE_CANCEL) ctrlActivate true;
        ["cancel closes the message", [{ isNull MESSAGE }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        uiSleep 1;
        ["cancel changes nothing", storm_core_revision, _revision] call autotest_fnc_checkEqual;
        ["the dialog is still open", !isNull _display] call autotest_fnc_check;

        (_display displayCtrl IDC_OK) ctrlActivate true;
        ["message opens again", [{ !isNull MESSAGE }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        uiSleep 0.5;
        (MESSAGE displayCtrl IDC_MESSAGE_OK) ctrlActivate true;
        ["continue starts the storm", [{ !isNil "storm_core_state" }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["one request", storm_core_revision, _revision + 1] call autotest_fnc_checkEqual;
        ["dialog is closed", [{ isNull _display }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["the module is gone", [{ isNull _logic }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
    }],

    ["No message without a warning", {
        disableSerialization;
        storm_modules_lastInput = [false, "fake_Sand", 600, 0.5];
        private _revision = storm_core_revision;
        private _display = [[] call autotest_helper_fnc_createModule] call autotest_helper_fnc_openDialog;
        // a view distance that can't be used asks first
        (_display displayCtrl IDC_VIEW_DISTANCE) ctrlSetText "abc";
        (_display displayCtrl IDC_OK) ctrlActivate true;
        ["question about the view distance", [{ !isNull MESSAGE }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        uiSleep 0.5;
        private _text = ctrlText (MESSAGE displayCtrl IDC_MESSAGE_TEXT);
        ["it names the input", "abc" in _text, _text] call autotest_fnc_check;
        (MESSAGE displayCtrl IDC_MESSAGE_CANCEL) ctrlActivate true;
        ["cancel closes it", [{ isNull MESSAGE }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        uiSleep 0.5;
        ["no request", storm_core_revision, _revision] call autotest_fnc_checkEqual;

        (_display displayCtrl IDC_VIEW_DISTANCE) ctrlSetText "";
        (_display displayCtrl IDC_OK) ctrlActivate true;
        ["request without a question", [{ storm_core_revision isEqualTo (_revision + 1) }, 3] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["no message", isNull MESSAGE] call autotest_fnc_check;

        // also when the storm that ends would have a warning
        storm_modules_lastInput = [false, "fake_Sand", 0, 0.5, [createHashMapFromArray [["fog_viewDistance", 60]]]];
        _display = [[] call autotest_helper_fnc_createModule] call autotest_helper_fnc_openDialog;
        ["remembers the view distance", ctrlText (_display displayCtrl IDC_VIEW_DISTANCE), "60"] call autotest_fnc_checkEqual;
        (_display displayCtrl IDC_ACTION) lbSetCurSel 1;
        (_display displayCtrl IDC_OK) ctrlActivate true;
        [5] call autotest_helper_fnc_checkClean;
        ["no message for the end", isNull MESSAGE] call autotest_fnc_check;
    }],

    ["A module from Eden stays after the dialog", {
        params ["_ctx"];
        disableSerialization;

        // its trigger never becomes active
        private _trigger = createTrigger ["EmptyDetector", [0, 0, 0], false];
        _trigger setTriggerStatements ["false", "", ""];
        private _logic = [["START", "fake_Sand", 5, 1], [_trigger]] call autotest_helper_fnc_createModule;
        private _display = [_logic] call autotest_helper_fnc_openDialog;
        ["dialog is open", !isNull _display] call autotest_fnc_check;
        (_display displayCtrl IDC_CANCEL) ctrlActivate true;
        ["dialog is closed", [{ isNull _display }, 5] call autotest_fnc_waitFor] call autotest_fnc_check;
        uiSleep 1;
        ["the module is still there", !isNull _logic] call autotest_fnc_check;

        unassignCurator (_ctx get "curator");
        { deleteVehicle _x } forEach [_logic, _trigger, _ctx get "curator"];
        storm_modules_lastInput = nil;
        autotest_fnc_fakeWarnings = nil;
        autotest_calls = nil;
        // later suites load everything from config again
        storm_core_classCache = nil;
    }]
]
