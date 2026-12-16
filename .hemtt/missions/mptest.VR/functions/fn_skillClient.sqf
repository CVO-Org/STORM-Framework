/*
* Author: Zorn
* What this machine knows about the AI units of the skill scenario, and one step it can do with them.
* Used on the clients (action "skills" of mptest_fnc_scenarioClient) and on the server.
*
* Arguments:
* 0: "read", "create" to create a unit that is local to this machine, like a Zeus does it, or "probe" to measure what the
*    game does with skills after setSkill. That takes 8 s, scheduled only <STRING> (default: "read")
*
* Return Value:
* "probe": [[[value set, seconds since then, difference], ...]], the largest difference per value <ARRAY>
* Otherwise:
* 0: Per unit in mptest_skillUnits: [local here, stored original skills ([] without), skills] <ARRAY>
* 1: What is left of the effect on this machine: names of variables, units with the variable <ARRAY>
*
* Example:
* ["read"] call mptest_fnc_skillClient;
*
* Public: No
*/

params [ ["_mode", "read", [""]] ];

private _names = ["general", "courage", "aimingAccuracy", "aimingShake", "aimingSpeed", "commanding", "spotDistance", "spotTime", "reloadSpeed"];

if ( _mode isEqualTo "probe" ) exitWith {
    private _unit = (createGroup [east, true]) createUnit ["O_Soldier_F", [2000, 5500, 0], [], 5, "NONE"];
    _unit disableAI "MOVE";
    private _result = [];
    // one step per second, like the effect in a fast transition
    {
        private _value = _x;
        { _unit setSkill [_x, _value] } forEach _names;
        private _start = diag_tickTime;
        private _worst = [_value, 0, 0];
        while { diag_tickTime < _start + 1 } do {
            uiSleep 0.05;
            private _difference = 0;
            { _difference = _difference max abs ((_unit skill _x) - _value) } forEach _names;
            if ( _difference > (_worst select 2) ) then { _worst = [_value, diag_tickTime - _start, _difference] };
        };
        _result pushBack _worst;
    } forEach [0.9, 0.81, 0.72, 0.64, 0.55, 0.46, 0.37, 0.28];
    deleteVehicle _unit;
    [_result]
};

if ( _mode isEqualTo "create" ) then {
    private _unit = (createGroup [east, true]) createUnit ["O_Soldier_F", [2000, 5400, 0], [], 5, "NONE"];
    _unit disableAI "MOVE";
    { _unit setSkill [_x, 0.8] } forEach _names;
    missionNamespace setVariable ["mptest_skillCreated", _unit, true];
};

private _units = (missionNamespace getVariable ["mptest_skillUnits", []]) apply {
    private _unit = _x;
    [local _unit, _unit getVariable ["storm_fx_ai_skill_original", []], _names apply { _unit skill _x }]
};

private _left = ["transition", "factors", "records", "queue", "nextRound", "handle", "restoreStart"] select {
    !isNil { missionNamespace getVariable ("storm_fx_ai_skill_" + _x) }
};
{
    if ( !isNil { _x getVariable "storm_fx_ai_skill_original" } ) then { _left pushBack str _x };
} forEach (entities [["CAManBase"], [], true, false]);

[_units, _left]
