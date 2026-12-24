/*
* Author: Zorn
* Suite: STORM is loaded, with its version and the mods it needs.
*
* storm_main has skipWhenMissingDependencies: without CBA or ACE the game drops the whole addon and only writes
* an RPT line. A missing dependency therefore shows up here as a missing storm_main.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["main"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

[
    ["STORM is loaded with its version", {
        private _main = configFile >> "CfgPatches" >> "storm_main";
        private _version = getText (_main >> "versionStr");
        private _numbers = getArray (_main >> "versionAr");

        ["storm_main exists", isClass _main] call autotest_fnc_check;
        ["version has four numbers", count _numbers, 4] call autotest_fnc_checkEqual;
        ["version text matches the numbers", _version, _numbers joinString "."] call autotest_fnc_checkEqual;
        [format ["STORM %1", _version]] call autotest_fnc_log;
    }],

    ["CBA and ACE are loaded", {
        private _required = getArray (configFile >> "CfgPatches" >> "storm_main" >> "requiredAddons");

        {
            private _patch = configFile >> "CfgPatches" >> _x;
            [format ["%1 is loaded", _x], isClass _patch] call autotest_fnc_check;
            [format ["storm_main requires %1", _x], _x in _required, _required] call autotest_fnc_check;
            [format ["%1 %2", _x, getText (_patch >> "versionStr")]] call autotest_fnc_log;
        } forEach ["cba_main", "ace_main"];
    }],

    ["CBA settings are ready", {
        private _ready = [{ missionNamespace getVariable ["cba_settings_ready", false] }, 10] call autotest_fnc_waitFor;
        ["settings ready within 10 s", _ready] call autotest_fnc_check;
    }, 30]
]
