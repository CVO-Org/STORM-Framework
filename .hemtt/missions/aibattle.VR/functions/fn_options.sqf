#include "..\script_macros.hpp"

/*
* Author: Zorn
* Reads the options of the run (JSON) from options.txt in the mission folder, which tools\aibattle.ps1 writes and deletes again.
* Without the file, or for a key that is missing: the full run.
*   passes       [[condition, intensity], ...]. Condition: "clear", "skill", "fog" or "both"
*   battles      battles at the same time
*   timeLimit    seconds after which a battle is stopped
*   silence      seconds without a shot after which a battle is stopped
*
* Arguments:
* None
*
* Return Value:
* Options <HASHMAP>
*
* Example:
* private _options = call aibattle_fnc_options;
*
* Public: No
*/

// Without a storm all three conditions are the same, so "clear" replaces their 0 %. The two passes this saves go to repeats:
// "clear" again at the very end shows whether the results drift during the run, "both" at 100 % is the real sandstorm.
private _options = createHashMapFromArray [
    ["passes", [
        ["clear", 0],
        ["skill", 0.25], ["skill", 0.5], ["skill", 0.75], ["skill", 1],
        ["fog",   0.25], ["fog",   0.5], ["fog",   0.75], ["fog",   1],
        ["both",  0.25], ["both",  0.5], ["both",  0.75], ["both",  1],
        ["both",  1],
        ["clear", 0]
    ]],
    ["battles", 6],
    ["timeLimit", 600],
    ["silence", 300]
];

if ( fileExists "options.txt" ) then {
    private _file = fromJSON loadFile "options.txt";
    if ( isNil "_file" || { !(_file isEqualType createHashMap) } ) exitWith {
        ["warning", aibattle_run, "options.txt can't be read, this is the full run"] call aibattle_fnc_log;
    };
    {
        private _value = _file get _x;
        if ( !isNil "_value" && { _value isEqualType _y } ) then { _options set [_x, _value] };
    } forEach +_options;
};

_options set ["battles", (round (_options get "battles")) max 1 min BATTLES_MAX];
_options
