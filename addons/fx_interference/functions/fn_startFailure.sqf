#include "..\script_component.hpp"

// seconds, all three sounds have the same length
#define SOUND_LENGTH 5.7
#define VOLUME 0.7

/*
* Author: Zorn
* The devices of the player fail for a moment: panels close, and there is noise over electronic pictures.
*
* Notes:
* - The crackling is only heard if the player notices something of the failure.
*
* Arguments:
* 0: Duration in seconds, limited to 0.2 to 5 <NUMBER>
*
* Return Value:
* None
*
* Example:
* [2] call storm_sfx_interference_fnc_startFailure
*
* Public: No
*/

params ["_duration"];

if ( !isNil QGVAR(failure) ) exitWith {};

_duration = (_duration max MIN_DURATION) min MAX_DURATION;

GVAR(failure) = createHashMapFromArray [
    ["end",    diag_tickTime + _duration],
    ["vision", ((GVAR(preset) get "vision") max 0) min 1],
    ["panels", []],
    ["sound",  -1]
];

private _isNoticed = false;
if ( (GVAR(preset) get "panels") > 0 ) then { _isNoticed = [] call FUNC(closePanels) };

if ( GVAR(failure) get "vision" > 0 ) then {
    // not on the map. The game divides the duration of the layer by the third value, so it has to be 1
    QGVAR(layer) cutRsc [QGVAR(Failure), "PLAIN", 1, false];
    GVAR(failure) set ["handle", [FUNC(failureFrame)] call CBA_fnc_addPerFrameHandler];
    _isNoticed = _isNoticed || { [] call FUNC(isPictureDisturbed) };
};

if ( !_isNoticed ) exitWith {};

// Radio noise of the base game, Dubbing_Radio_F. It is longer than a failure, so it starts somewhere and endFailure stops it
private _file = format ["A3\Dubbing_Radio_F\Sfx\radionoise%1.ogg", 1 + floor random 3];
GVAR(failure) set ["sound", playSoundUI [_file, VOLUME, 1, true, random (SOUND_LENGTH - _duration)]];
