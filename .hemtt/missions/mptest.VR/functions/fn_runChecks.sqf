/*
* Author: Zorn
* The checks every machine can do alone, at the start (scheduled). A line "<check> | <value>" per check:
* the report compares the line "versions" of all machines and reports a difference as a conflict.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] spawn mptest_fnc_runChecks;
*
* Public: No
*/

if ( !canSuspend ) exitWith {};

// the session id comes from the server, the unit a moment after the mission start
waitUntil { uiSleep 0.5; !isNil "mptest_session" && { !hasInterface || { !isNull player } } };
uiSleep 2;

// storm_main has skipWhenMissingDependencies: without CBA or ACE the game drops it and only writes an RPT line
private _versions = ["storm_main", "cba_main", "ace_main"] apply {
    private _patch = configFile >> "CfgPatches" >> _x;
    private _loaded = isClass _patch;
    private _version = ["missing", getText (_patch >> "versionStr")] select _loaded;

    ["E01", ["FAIL", "PASS"] select _loaded, format ["%1 loaded | %2", _x, _version]] call mptest_fnc_log;
    format ["%1 %2", _x, _version]
};
["E01", "PASS", format ["versions | %1", _versions joinString ", "]] call mptest_fnc_log;

mptest_checksDone = true;
