/*
* Author: Zorn
* What this machine knows about the AI units of the skill scenario, and one step it can do with them.
* Used on the clients (action "skills" of mptest_fnc_scenarioClient) and on the server.
*
* Arguments:
* 0: "read", or "create" to create a unit that is local to this machine, like a Zeus does it <STRING> (default: "read")
*
* Return Value:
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
