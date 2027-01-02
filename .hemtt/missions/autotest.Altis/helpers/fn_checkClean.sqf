/*
* Author: Zorn
* Waits for the end of the storm and checks that core left nothing behind.
*
* Arguments:
* 0: Timeout in seconds <NUMBER> (default: 3)
*
* Return Value:
* None
*
* Example:
* [5] call autotest_helper_fnc_checkClean;
*
* Public: No
*/

params [ ["_timeout", 3, [0]] ];

["storm has ended", [{ isNil "storm_core_state" }, _timeout] call autotest_fnc_waitFor] call autotest_fnc_check;

// the marks on the ground stay for a while on purpose
call storm_core_fnc_clearMarks;

// the revision and the list of the signals stay on purpose, see DESIGN.md. The class cache belongs to the preset loader. Settings always exist
// The engines core_placement, core_particle, core_sound and core_post are addons of their own, and the suites of the effects check them
private _engines = ["storm_core_placement_", "storm_core_particle_", "storm_core_sound_", "storm_core_post_"];
private _variables = allVariables missionNamespace select {
    (_x select [0, 11]) == "storm_core_" && { !("_fnc_" in toLowerANSI _x) } && { (_x select [0, 15]) != "storm_core_set_" } && { private _name = toLowerANSI _x; _engines findIf { (_name find _x) isEqualTo 0 } isEqualTo -1 } && { !isNil { missionNamespace getVariable _x } }
};
_variables = _variables apply { toLowerANSI _x };
// core keeps the presets that it has derived for a storm, like the class cache. One that was added by a script has to be gone
if ( values (missionNamespace getVariable ["storm_core_addedPresets", createHashMap]) findIf { !(_x getOrDefault ["derived", false]) } isEqualTo -1 ) then {
    _variables = _variables - ["storm_core_addedpresets"];
};
_variables sort true;
["no variables left", _variables, ["storm_core_classcache", "storm_core_revision", "storm_core_signals"]] call autotest_fnc_checkEqual;

["no loop left", call autotest_helper_fnc_loops, 0] call autotest_fnc_checkEqual;
["no JIP event left", isNil { cba_events_eventNamespaceJIP getVariable "storm_core_update" }] call autotest_fnc_check;
