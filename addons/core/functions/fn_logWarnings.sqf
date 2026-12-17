#include "..\script_component.hpp"

// seconds to wait for the answers of the clients
#define ANSWER_TIME 3

/*
* Author: Zorn
* Server: writes the warnings for a request to the log.
* In multiplayer it first asks all clients for their overcast and uses the lowest, which is the worst case.
*
* Arguments:
* 0: Storm preset <STRING>
* 1: Duration in seconds <NUMBER>
* 2: Intensity, 0..1 <NUMBER>
* 3: Effect presets that are used instead of those of the same effect in the storm <ARRAY>
*
* Return Value:
* None
*
* Example:
* ["storm_presets_SnowStorm", 600, 0.75] call storm_core_fnc_logWarnings
*
* Public: No
*/

params ["_storm", "_duration", "_intensity", ["_effectPresets", []]];

if ( !isMultiplayer ) exitWith {
    { WARNING_2("Storm '%1': %2",_storm,_x) } forEach ([_storm, _duration, _intensity, overcast, _effectPresets] call FUNC(getWarnings));
};

// an own variable per request. The overcast of the server is for the case that nobody is there
private _variable = format [QGVAR(overcast_%1), GVAR(revision)];
missionNamespace setVariable [_variable, []];
[QGVAR(askOvercast), [_variable]] call CBA_fnc_globalEvent;

[{
    params ["_storm", "_duration", "_intensity", "_effectPresets", "_variable", "_overcast"];

    private _answers = missionNamespace getVariable [_variable, []];
    missionNamespace setVariable [_variable, nil];
    if ( _answers isNotEqualTo [] ) then { _overcast = selectMin _answers };

    { WARNING_2("Storm '%1': %2",_storm,_x) } forEach ([_storm, _duration, _intensity, _overcast, _effectPresets] call FUNC(getWarnings));
}, [_storm, _duration, _intensity, _effectPresets, _variable, overcast], ANSWER_TIME] call CBA_fnc_waitAndExecute;
