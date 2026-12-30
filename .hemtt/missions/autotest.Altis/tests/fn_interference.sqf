/*
* Author: Zorn
* The effect "interference": compass, radios and devices are disturbed as strongly as the storm, and normal afterwards.
* The game can't return what the needle does. So this checks the values that were set, the look has to be seen.
* ACRE2 and TFAR aren't loaded in a normal run. Then the tests put small stand-ins in place of the parts that we use.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["interference"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

// [angle, shortest pause, longest pause], or [] for a normal compass
autotest_helper_fnc_compass = { missionNamespace getVariable ["storm_sfx_interference_compass", []] };

autotest_helper_fnc_checkCompass = {
    params ["_name", "_expected"];
    private _got = call autotest_helper_fnc_compass;
    private _same = count _got isEqualTo count _expected;
    if ( _same ) then { { if ( abs (_x - (_expected select _forEachIndex)) > 0.01 ) then { _same = false } } forEach _got };
    [_name, _same, format ["got %1, expected %2", _got, _expected]] call autotest_fnc_check;
};

autotest_helper_fnc_interferenceFailure = { !isNil "storm_sfx_interference_failure" };
autotest_helper_fnc_interferenceDisplay = { uiNamespace getVariable ["storm_sfx_interference_display", displayNull] };

// timers in the list of CBA. Newer versions have a list of their own for handlers that run every frame
autotest_helper_fnc_interferenceHandlers = {
    params ["_function"];
    private _handlers = cba_common_perFrameHandlerArray + (missionNamespace getVariable ["cba_common_eachFrameHandlerArray", []]);
    { (_x select 0) isEqualTo _function } count _handlers
};

// visible parts of the noise layer: how dark it is, 0 without a layer
autotest_helper_fnc_interferenceDark = {
    private _display = call autotest_helper_fnc_interferenceDisplay;
    if ( isNull _display ) exitWith { 0 };
    (ctrlBackgroundColor (_display displayCtrl 1)) select 3
};

// all electronic components of the two panels of the player that are on
autotest_helper_fnc_interferencePanels = {
    params ["_target"];
    private _on = [];
    {
        private _panel = _x;
        { if ( _target infoPanelComponentEnabled [_panel, _x select 0] ) then { _on pushBack [_panel, _x select 0] } } forEach (_target infoPanelComponents _panel);
    } forEach ["left", "right"];
    _on
};

// openGPS false closes one of the two panels. It returns true even if none is open, so a loop until false never ends
autotest_helper_fnc_interferenceCloseGPS = {
    for "_i" from 1 to 2 do { openGPS false };
    ["condition: the GPS is closed", [{ !visibleGPS }, 2] call autotest_fnc_waitFor] call autotest_fnc_check;
};

autotest_helper_fnc_interferenceClear = {
    params ["_name"];
    [_name + ": no failure", call autotest_helper_fnc_interferenceFailure, false] call autotest_fnc_checkEqual;
    [_name + ": the noise is gone", [{ isNull (call autotest_helper_fnc_interferenceDisplay) }, 1] call autotest_fnc_waitFor] call autotest_fnc_check;
    [_name + ": no handler for every frame", [storm_sfx_interference_fnc_failureFrame] call autotest_helper_fnc_interferenceHandlers, 0] call autotest_fnc_checkEqual;
};

[
    ["Set up", {
        storm_core_classCache = createHashMap;
        {
            storm_core_classCache set ["cfgstorm_presets/interference_" + toLowerANSI _x, createHashMapFromArray [
                ["classname", "interference_" + _x], ["scope", 2], ["displayname", ""],
                ["interference", createHashMapFromArray [ ["presets", ["storm_sfx_interference_" + _x]], ["coef", 1] ]]
            ]];
        } forEach ["Light", "Heavy", "Bare", "Often", "Quiet", "Radio", "Fading"];
        // like a class in a mission that doesn't inherit from the base class
        storm_core_classCache set ["cfgstorm_effectpresets/storm_sfx_interference_bare", createHashMapFromArray [
            ["classname", "storm_sfx_interference_Bare"], ["scope", 2], ["effect", "interference"]
        ]];

        // asks for more than the limits allow
        storm_core_classCache set ["cfgstorm_effectpresets/storm_sfx_interference_often", createHashMapFromArray [
            ["classname", "storm_sfx_interference_Often"], ["scope", 2], ["effect", "interference"],
            ["panels", 1], ["vision", 1], ["failurepausemin", 0], ["failurepausemax", 0], ["failuretimemin", 0], ["failuretimemax", 0]
        ]];
        // steady, so that the values can be calculated here. More than the limit allows
        storm_core_classCache set ["cfgstorm_effectpresets/storm_sfx_interference_radio", createHashMapFromArray [
            ["classname", "storm_sfx_interference_Radio"], ["scope", 2], ["effect", "interference"], ["radioloss", 1]
        ]];
        storm_core_classCache set ["cfgstorm_effectpresets/storm_sfx_interference_fading", createHashMapFromArray [
            ["classname", "storm_sfx_interference_Fading"], ["scope", 2], ["effect", "interference"], ["radioloss", 0.8], ["radiofading", 0.5]
        ]];
        // no failure of its own during a test
        storm_core_classCache set ["cfgstorm_effectpresets/storm_sfx_interference_quiet", createHashMapFromArray [
            ["classname", "storm_sfx_interference_Quiet"], ["scope", 2], ["effect", "interference"],
            ["panels", 1], ["vision", 1], ["failurepausemin", 10000], ["failurepausemax", 10000]
        ]];

        ["the settings are on by default",
            [storm_sfx_interference_set_compass, storm_sfx_interference_set_radio, storm_sfx_interference_set_devices], [true, true, true]
        ] call autotest_fnc_checkEqual;

        private _base = ["CfgStorm_EffectPresets", "storm_sfx_interference_base"] call storm_core_fnc_loadClass;
        {
            private _preset = ["CfgStorm_EffectPresets", "storm_sfx_interference_" + _x] call storm_core_fnc_getPreset;
            private _wrong = keys _base select { (_base get _x) isEqualType 0 && { !((_preset getOrDefault [_x, ""]) isEqualType 0) } };
            [_x + ": all values are numbers", _wrong, []] call autotest_fnc_checkEqual;
            [_x + ": failures stay within the limits",
                (_preset get "failurepausemin") * 0.5 >= 3 && { (_preset get "failuretimemin") >= 0.2 } && { (_preset get "failuretimemax") <= 5 }
            ] call autotest_fnc_check;
        } forEach ["Light", "Heavy"];

        ["normal compass", []] call autotest_helper_fnc_checkCompass;
    }],

    ["The compass follows the intensity", {
        ["interference_Heavy", 0, 0.5] call storm_core_fnc_request;
        uiSleep 1.5;
        ["half", [90, 0.5, 2]] call autotest_helper_fnc_checkCompass;

        ["interference_Heavy", 0, 1] call storm_core_fnc_request;
        uiSleep 1.5;
        ["not changed again right away, so that the needle can move", [90, 0.5, 2]] call autotest_helper_fnc_checkCompass;
        // two of the longest pauses after the last command
        uiSleep 4.5;
        ["full", [180, 0.5, 2]] call autotest_helper_fnc_checkCompass;

        ["interference_Light", 0, 1] call storm_core_fnc_request;
        uiSleep 1.5;
        ["another preset", [25, 2, 6]] call autotest_helper_fnc_checkCompass;
    }],

    ["The setting turns it off during a storm", {
        storm_sfx_interference_set_compass = false;
        uiSleep 1.5;
        ["off", []] call autotest_helper_fnc_checkCompass;
        storm_sfx_interference_set_compass = true;
        uiSleep 1.5;
        ["on again", [25, 2, 6]] call autotest_helper_fnc_checkCompass;
    }],

    ["A preset without values changes nothing", {
        ["interference_Bare", 0, 1] call storm_core_fnc_request;
        uiSleep 1.5;
        ["normal compass", []] call autotest_helper_fnc_checkCompass;
    }],

    ["Pause between failures", {
        private _preset = createHashMapFromArray [ ["failurepausemin", 10], ["failurepausemax", 50] ];
        {
            _x params ["_intensity", "_variation", "_expected"];
            private _got = [_preset, _intensity, _variation] call storm_sfx_interference_fnc_getFailurePause;
            [format ["intensity %1, factor %2", _intensity, _variation], abs (_got - _expected) < 0.001, _got] call autotest_fnc_check;
        } forEach [ [1, 1, 10], [0, 1, 50], [0.5, 1, 30], [1, 0.5, 5], [1, 0.1, 3] ];
    }],

    ["Radio: the signal rises and falls", {
        private _values = [];
        private _end = diag_tickTime + 12;
        while { diag_tickTime < _end } do {
            _values pushBack ([] call storm_sfx_interference_fnc_getRadioFade);
            uiSleep 0.1;
        };
        ["from 0 to 1", selectMin _values >= 0 && { selectMax _values <= 1 }] call autotest_fnc_check;
        ["it changes", selectMax _values - selectMin _values > 0.1, [selectMin _values, selectMax _values]] call autotest_fnc_check;
        private _jumps = [];
        { if ( _forEachIndex > 0 && { abs (_x - (_values select (_forEachIndex - 1))) > 0.3 } ) then { _jumps pushBack _forEachIndex } } forEach _values;
        ["without jumps", _jumps, []] call autotest_fnc_checkEqual;
    }],

    ["Radio: ACRE2", {
        if ( isClass (configFile >> "CfgPatches" >> "acre_main") ) then {
            ["the parts of ACRE2 are there", !isNil "acre_api_fnc_setCustomSignalFunc" && { !isNil "acre_sys_signal_fnc_getSignalCore" }] call autotest_fnc_check;
        } else {
            // what the function of ACRE2 does. The calculation returns fixed values
            acre_api_fnc_setCustomSignalFunc = {
                params [["_code", {}, [{}]]];
                acre_sys_signal_customSignalFunc = [_code, nil] select (_code isEqualTo {});
            };
            acre_sys_signal_fnc_getSignalCore = { [0.8, -70] };
            autotest_interference_fakeACRE = true;
        };
        private _checkSignal = {
            params ["_name", "_expected"];
            private _got = [30, 5000, "receiver", "transmitter"] call acre_sys_signal_customSignalFunc;
            [_name, abs ((_got select 0) - (_expected select 0)) < 0.001 && { (_got select 1) isEqualTo (_expected select 1) }, _got] call autotest_fnc_check;
        };

        ["interference_Quiet", 0, 1] call storm_core_fnc_request;
        uiSleep 1.5;
        ["a preset without radioLoss changes nothing", isNil "acre_sys_signal_customSignalFunc"] call autotest_fnc_check;

        ["interference_Radio", 0, 0.5] call storm_core_fnc_request;
        uiSleep 1.5;
        ["our function is set", !isNil "acre_sys_signal_customSignalFunc" && { acre_sys_signal_customSignalFunc isEqualTo storm_sfx_interference_acreFunction }] call autotest_fnc_check;
        ["it doesn't lock the variable of ACRE2", isFinal acre_sys_signal_customSignalFunc, false] call autotest_fnc_checkEqual;
        if ( !isNil "autotest_interference_fakeACRE" ) then {
            ["half of the quality, the strength for the squelch stays", [0.4, -70]] call _checkSignal;
        };

        ["interference_Radio", 0, 1] call storm_core_fnc_request;
        uiSleep 1.5;
        if ( !isNil "autotest_interference_fakeACRE" ) then {
            ["never weaker than 95 %", [0.04, -70]] call _checkSignal;
        };

        storm_sfx_interference_set_radio = false;
        uiSleep 1.5;
        ["the setting takes it away", isNil "acre_sys_signal_customSignalFunc"] call autotest_fnc_check;
        storm_sfx_interference_set_radio = true;

        if ( !isNil "autotest_interference_fakeACRE" ) then {
            ["interference_Fading", 0, 1] call storm_core_fnc_request;
            uiSleep 1.5;
            private _losses = [];
            for "_i" from 1 to 8 do {
                _losses pushBack storm_sfx_interference_acreLoss;
                uiSleep 1;
            };
            ["the signal comes and goes within its limits", selectMin _losses >= 0.399 && { selectMax _losses <= 0.801 } && { selectMax _losses - selectMin _losses > 0.02 }, _losses] call autotest_fnc_check;
        };

        // a function of the mission from before the storm
        [0] call storm_core_fnc_stop;
        [5] call autotest_helper_fnc_checkClean;
        autotest_interference_signal = { params ["", "_power"]; [1, _power] };
        [autotest_interference_signal] call acre_api_fnc_setCustomSignalFunc;
        ["interference_Radio", 0, 0.5] call storm_core_fnc_request;
        uiSleep 1.5;
        ["the function of the mission is called with the same values", [0.5, 5000]] call _checkSignal;

        [0] call storm_core_fnc_stop;
        [5] call autotest_helper_fnc_checkClean;
        ["the function of the mission is back", (missionNamespace getVariable ["acre_sys_signal_customSignalFunc", {}]) isEqualTo autotest_interference_signal] call autotest_fnc_check;
        ["nothing of ours is left", isNil "storm_sfx_interference_acreBefore" && { isNil "storm_sfx_interference_acreFunction" }] call autotest_fnc_check;

        // another mod that wraps ours during the storm
        ["interference_Radio", 0, 0.5] call storm_core_fnc_request;
        uiSleep 1.5;
        autotest_interference_inner = acre_sys_signal_customSignalFunc;
        autotest_interference_wrapper = { _this call autotest_interference_inner };
        [autotest_interference_wrapper] call acre_api_fnc_setCustomSignalFunc;
        uiSleep 1.5;
        ["a wrapper of another mod stays", acre_sys_signal_customSignalFunc isEqualTo autotest_interference_wrapper] call autotest_fnc_check;
        ["the signal is weaker once", [0.5, 5000]] call _checkSignal;
        [0] call storm_core_fnc_stop;
        [5] call autotest_helper_fnc_checkClean;
        ["after the storm the wrapper has a normal signal", [1, 5000]] call _checkSignal;

        // a mod that was there before us registers again during the storm, so both call each other
        if ( !isNil "autotest_interference_fakeACRE" ) then {
            [{}] call acre_api_fnc_setCustomSignalFunc;
            storm_sfx_interference_acreBefore = nil;
            autotest_interference_inner = { _this call acre_sys_signal_fnc_getSignalCore };
            [autotest_interference_wrapper] call acre_api_fnc_setCustomSignalFunc;
            ["interference_Radio", 0, 0.5] call storm_core_fnc_request;
            uiSleep 1.5;
            autotest_interference_inner = acre_sys_signal_customSignalFunc;
            [autotest_interference_wrapper] call acre_api_fnc_setCustomSignalFunc;
            ["no endless calls", [0.4, -70]] call _checkSignal;
            uiSleep 1.5;
            ["no endless calls after an update", [0.4, -70]] call _checkSignal;
            [0] call storm_core_fnc_stop;
            [5] call autotest_helper_fnc_checkClean;
        };

        storm_sfx_interference_acreBefore = nil;
        storm_sfx_interference_acreFunction = nil;
        autotest_interference_inner = nil;
        autotest_interference_wrapper = nil;
        [{}] call acre_api_fnc_setCustomSignalFunc;
        autotest_interference_signal = nil;
        if ( !isNil "autotest_interference_fakeACRE" ) then {
            acre_api_fnc_setCustomSignalFunc = nil;
            acre_sys_signal_fnc_getSignalCore = nil;
            autotest_interference_fakeACRE = nil;
        };
    }],

    ["Radio: TFAR", {
        private _isReal = isClass (configFile >> "CfgPatches" >> "tfar_core");
        if ( _isReal ) then {
            ["TFAR knows the unit", [{ !isNil "TFAR_currentUnit" }, 10] call autotest_fnc_waitFor] call autotest_fnc_check;
        } else {
            TFAR_currentUnit = player;
        };
        private _unit = TFAR_currentUnit;
        private _factor = { _this getVariable ["tf_receivingDistanceMultiplicator", -1] };
        private _other = createAgent [typeOf player, autotest_base vectorAdd [50, 50, 0], [], 0, "NONE"];

        ["interference_Radio", 0, 0.5] call storm_core_fnc_request;
        uiSleep 1.5;
        ["half of the signal is twice the distance", _unit call _factor, 2] call autotest_fnc_checkEqual;
        ["interference_Radio", 0, 1] call storm_core_fnc_request;
        uiSleep 1.5;
        ["at most twice the distance", abs ((_unit call _factor) - 2) < 0.001, _unit call _factor] call autotest_fnc_check;

        // TFAR sets the unit itself, so only the function can be checked with it
        if ( !_isReal ) then {
            ["interference_Radio", 0, 0.5] call storm_core_fnc_request;
            uiSleep 1.5;
            // a respawn: the new unit has the variables of the old one
            _other setVariable ["tf_receivingDistanceMultiplicator", _unit call _factor];
            TFAR_currentUnit = _other;
            uiSleep 1.5;
            ["respawn: the old unit is normal", _unit call _factor, -1] call autotest_fnc_checkEqual;
            ["respawn: the new unit isn't disturbed twice", _other call _factor, 2] call autotest_fnc_checkEqual;
            TFAR_currentUnit = _unit;
            uiSleep 1.5;
            ["back in the old unit: the other one is normal", _other call _factor, -1] call autotest_fnc_checkEqual;
        };

        storm_sfx_interference_set_radio = false;
        uiSleep 1.5;
        ["the setting takes it away", _unit call _factor, -1] call autotest_fnc_checkEqual;
        storm_sfx_interference_set_radio = true;

        // a value of the mission
        _unit setVariable ["tf_receivingDistanceMultiplicator", 0.5];
        ["interference_Radio", 0, 0.5] call storm_core_fnc_request;
        uiSleep 1.5;
        ["it is combined with the value of the mission", _unit call _factor, 1] call autotest_fnc_checkEqual;

        [0] call storm_core_fnc_stop;
        [5] call autotest_helper_fnc_checkClean;
        ["the value of the mission is back", _unit call _factor, 0.5] call autotest_fnc_checkEqual;

        _unit setVariable ["tf_receivingDistanceMultiplicator", nil];
        deleteVehicle _other;
        if ( !_isReal ) then { TFAR_currentUnit = nil };
    }],

    ["Devices: GPS on foot", {
        params ["_ctx"];
        _ctx set ["loadout", getUnitLoadout player];
        player linkItem "ItemGPS";
        ["interference_Quiet", 0, 1] call storm_core_fnc_request;
        uiSleep 1;

        private _before = [player] call autotest_helper_fnc_interferencePanels;
        [format ["panels of the player: %1 %2", player infoPanelComponents "left", player infoPanelComponents "right"]] call autotest_fnc_log;
        ["condition: the GPS is open", openGPS true && { [{ visibleGPS }, 2] call autotest_fnc_waitFor }] call autotest_fnc_check;
        private _open = [infoPanel "left", infoPanel "right"];

        isNil { [1.5] call storm_sfx_interference_fnc_startFailure };
        uiSleep 0.3;
        ["the GPS is closed", visibleGPS, false] call autotest_fnc_checkEqual;
        ["it can't be opened", openGPS true, false] call autotest_fnc_checkEqual;
        ["crackling", (storm_sfx_interference_failure get "sound") >= 0] call autotest_fnc_check;
        ["no noise without electronic picture", call autotest_helper_fnc_interferenceDark, 0] call autotest_fnc_checkEqual;

        ["it ends by itself", [{ !(call autotest_helper_fnc_interferenceFailure) }, 3] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["after the failure"] call autotest_helper_fnc_interferenceClear;
        ["the GPS is open again", [{ visibleGPS }, 2] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["the same panels are open", [infoPanel "left", infoPanel "right"], _open] call autotest_fnc_checkEqual;
        ["the same components are on", [player] call autotest_helper_fnc_interferencePanels, _before] call autotest_fnc_checkEqual;
    }],

    ["Devices: what the mission has turned off stays off", {
        call autotest_helper_fnc_interferenceCloseGPS;
        player enableInfoPanelComponent ["left", "MinimapDisplayComponent", false];
        private _before = [player] call autotest_helper_fnc_interferencePanels;
        isNil { [0.5] call storm_sfx_interference_fnc_startFailure };
        uiSleep 0.2;
        ["nothing noticed, no crackling", storm_sfx_interference_failure get "sound", -1] call autotest_fnc_checkEqual;
        uiSleep 1.2;
        ["the same components are on", [player] call autotest_helper_fnc_interferencePanels, _before] call autotest_fnc_checkEqual;
        player enableInfoPanelComponent ["left", "MinimapDisplayComponent", true];
    }],

    ["Devices: vehicle", {
        // next to the start: [20, 20] is open sea on Altis, and the player drowned there after the test
        private _vehicle = createVehicle ["B_MRAP_01_F", autotest_base vectorAdd [20, 20, 0], [], 0, "NONE"];
        player moveInDriver _vehicle;
        ["condition: in the vehicle", [{ !isNull objectParent player }, 3] call autotest_fnc_waitFor] call autotest_fnc_check;
        uiSleep 0.5;
        private _target = [_vehicle, [-1]];
        private _before = [_target] call autotest_helper_fnc_interferencePanels;
        ["condition: it has a GPS", _before findIf { "Minimap" in (_x select 1) } >= 0, _before] call autotest_fnc_check;
        private _wasDisabled = equipmentDisabled _vehicle;
        ["condition: the panel can be opened", setInfoPanel ["left", "MinimapDisplayComponent"], true] call autotest_fnc_checkEqual;
        uiSleep 0.3;
        private _open = infoPanel "left";
        ["condition: the GPS is open", _open param [1, ""], "MinimapDisplayComponent"] call autotest_fnc_checkEqual;

        isNil { [1] call storm_sfx_interference_fnc_startFailure };
        uiSleep 0.3;
        private _during = [_target] call autotest_helper_fnc_interferencePanels;
        ["the GPS is off", _during findIf { "Minimap" in (_x select 1) }, -1] call autotest_fnc_checkEqual;
        uiSleep 1.5;
        ["the same components are on", [_target] call autotest_helper_fnc_interferencePanels, _before] call autotest_fnc_checkEqual;
        ["the same panel is open", infoPanel "left", _open] call autotest_fnc_checkEqual;
        ["the sights of the vehicle weren't touched", equipmentDisabled _vehicle, _wasDisabled] call autotest_fnc_checkEqual;

        // the player leaves the vehicle during a failure
        isNil { [1] call storm_sfx_interference_fnc_startFailure };
        uiSleep 0.3;
        moveOut player;
        uiSleep 1.5;
        ["left during a failure: the vehicle is normal", [_target] call autotest_helper_fnc_interferencePanels, _before] call autotest_fnc_checkEqual;

        // a passenger has no turret, only the own GPS
        player moveInCargo _vehicle;
        ["condition: passenger", [{ (assignedVehicleRole player) param [0, ""] == "cargo" && { !isNull objectParent player } }, 3] call autotest_fnc_waitFor, assignedVehicleRole player] call autotest_fnc_check;
        uiSleep 0.5;
        call autotest_helper_fnc_interferenceCloseGPS;
        ["condition: the passenger has the GPS open", openGPS true && { [{ visibleGPS }, 2] call autotest_fnc_waitFor }] call autotest_fnc_check;
        _open = [infoPanel "left", infoPanel "right"];
        isNil { [1] call storm_sfx_interference_fnc_startFailure };
        uiSleep 0.3;
        [format ["passenger: turret %1, stored %2", _vehicle unitTurret player, storm_sfx_interference_failure get "panels"]] call autotest_fnc_log;
        ["passenger: the GPS is closed", visibleGPS, false] call autotest_fnc_checkEqual;
        uiSleep 1.5;
        ["passenger: the same panels are open", [infoPanel "left", infoPanel "right"], _open] call autotest_fnc_checkEqual;
        moveOut player;
        deleteVehicle _vehicle;
        player setPosATL autotest_base;
        player setVelocity [0, 0, 0];
    }],

    ["Devices: night vision", {
        params ["_ctx"];
        player linkItem "NVGoggles";
        player action ["nvGoggles", player];
        ["condition: night vision is on", [{ currentVisionMode player isEqualTo 1 }, 3] call autotest_fnc_waitFor] call autotest_fnc_check;

        isNil { [2] call storm_sfx_interference_fnc_startFailure };
        ["the picture is dark", [{ (call autotest_helper_fnc_interferenceDark) > 0.99 }, 1] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["crackling", (storm_sfx_interference_failure get "sound") >= 0] call autotest_fnc_check;
        ["the goggles stay on", currentVisionMode player, 1] call autotest_fnc_checkEqual;

        player action ["nvGogglesOff", player];
        ["no noise without night vision", [{ (call autotest_helper_fnc_interferenceDark) isEqualTo 0 }, 1.5] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["it ends by itself", [{ !(call autotest_helper_fnc_interferenceFailure) }, 3] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["after the failure"] call autotest_helper_fnc_interferenceClear;

        player setUnitLoadout (_ctx get "loadout");
        ["no item lost", getUnitLoadout player, _ctx get "loadout"] call autotest_fnc_checkEqual;
    }],

    ["Devices: timer, limits and setting", {
        ["interference_Often", 0, 1] call storm_core_fnc_request;
        private _starts = [];
        private _ends = [];
        private _last = false;
        private _until = diag_tickTime + 11;
        while { diag_tickTime < _until } do {
            isNil {
                private _now = call autotest_helper_fnc_interferenceFailure;
                if ( _now && !_last ) then { _starts pushBack diag_tickTime };
                if ( _last && !_now ) then { _ends pushBack diag_tickTime };
                _last = _now;
            };
            uiSleep 0.02;
        };
        ["failures come by themselves", count _starts >= 2, count _starts] call autotest_fnc_check;
        private _tooSoon = [];
        { if ( _forEachIndex > 0 && { _x - (_ends select (_forEachIndex - 1)) < 2.9 } ) then { _tooSoon pushBack _forEachIndex } } forEach _starts;
        ["at least 3 seconds between two", _tooSoon, []] call autotest_fnc_checkEqual;

        isNil { [] call storm_sfx_interference_fnc_endFailure; [100] call storm_sfx_interference_fnc_startFailure };
        ["never longer than 5 seconds", (storm_sfx_interference_failure get "end") - diag_tickTime <= 5] call autotest_fnc_check;
        storm_sfx_interference_set_devices = false;
        uiSleep 0.6;
        ["turned off during a failure"] call autotest_helper_fnc_interferenceClear;
        uiSleep 4;
        ["no new one", call autotest_helper_fnc_interferenceFailure, false] call autotest_fnc_checkEqual;
        storm_sfx_interference_set_devices = true;
    }],

    ["Normal after the storm", {
        ["interference_Heavy", 0, 1] call storm_core_fnc_request;
        uiSleep 1.5;
        ["condition: disturbed", [180, 0.5, 2]] call autotest_helper_fnc_checkCompass;

        // the storm ends in the middle of a failure
        isNil { [5] call storm_sfx_interference_fnc_startFailure };
        ["condition: failure", call autotest_helper_fnc_interferenceFailure, true] call autotest_fnc_checkEqual;

        [2] call storm_core_fnc_stop;
        [5] call autotest_helper_fnc_checkClean;
        ["normal compass", []] call autotest_helper_fnc_checkCompass;
        ["after the storm"] call autotest_helper_fnc_interferenceClear;
        ["no timer left", [storm_sfx_interference_fnc_tick] call autotest_helper_fnc_interferenceHandlers, 0] call autotest_fnc_checkEqual;
        private _variables = allVariables missionNamespace select {
            (_x select [0, 23]) == "storm_sfx_interference_" && { !("_fnc_" in toLowerANSI _x) } && { !("_set_" in toLowerANSI _x) } && { !isNil { missionNamespace getVariable _x } }
        };
        ["no variables left", _variables, []] call autotest_fnc_checkEqual;
        storm_core_classCache = nil;
    }]
]
