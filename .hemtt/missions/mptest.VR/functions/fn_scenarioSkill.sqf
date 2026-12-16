/*
* Author: Zorn
* The AI skill part of the scenario (dedicated server, scheduled): AI of the server and of client 1, units that change the
* owner during the storm and in the moment it ends, and the cleanup on every machine.
* A client with own AI stands in for a headless client: the effect makes no difference between them.
* Called by mptest_fnc_scenario and uses its helpers (_fnc_ask, _fnc_check, _fnc_waitFor, _fnc_players) and _player1.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* call mptest_fnc_scenarioSkill;
*
* Public: No
*/

// factors of storm_fx_ai_skill_reducedVisibility at intensity 1, written down here on purpose
#define FACTORS [0.4, 0.3, 0.15, 0.5, 0.4, 0.4, 0.1, 0.1, 0.5]
// 0.01 is not set, plus the rounding of the game: up to 0.004 for a new owner, up to 0.002 after setSkill
#define TOLERANCE 0.016
// an original skill that went over the network
#define TOLERANCE_ORIGINAL 0.005

private _names = ["general", "courage", "aimingAccuracy", "aimingShake", "aimingSpeed", "commanding", "spotDistance", "spotTime", "reloadSpeed"];

private _fnc_skillGroup = {
    params ["_skill", "_position"];
    private _group = createGroup [east, true];
    for "_i" from 1 to 2 do {
        private _unit = _group createUnit ["O_Soldier_F", _position, [], 5, "NONE"];
        _unit disableAI "MOVE";
        // every skill has another value, so mixed up skills are found
        { _unit setSkill [_x, _skill - 0.05 * _forEachIndex] } forEach _names;
    };
    _group
};

// hands a group over and waits until the server sees the new owner
private _fnc_skillOwner = {
    params ["_group", "_owner"];
    _group setGroupOwner _owner;
    [{ (units _group) findIf { owner _x isNotEqualTo _owner } isEqualTo -1 }, 15] call _fnc_waitFor
};

// compares the skills with the expected ones, each unit on the machine that owns it
private _fnc_skillCompare = {
    params ["_test", "_name", "_intensity"];
    private _server = (["read"] call mptest_fnc_skillClient) select 0;
    private _client = ([_player1, "skills", ["read"]] call _fnc_ask) param [0, []];
    {
        private _original = _x;
        private _index = _forEachIndex;
        private _onServer = _server select _index;
        private _onClient = _client param [_index, [false, [], []]];
        private _owner = [["nobody", "client 1"] select (_onClient select 0), "server"] select (_onServer select 0);
        private _skills = ([_onClient, _onServer] select (_onServer select 0)) select 2;

        private _error = [0, 1] select (_skills isEqualTo []);
        {
            private _expected = (_original select _forEachIndex) * (1 + (_x - 1) * _intensity);
            _error = _error max abs ((_skills param [_forEachIndex, -1]) - _expected);
        } forEach FACTORS;

        private _ok = _error < ([TOLERANCE, TOLERANCE_ORIGINAL] select (_intensity isEqualTo 0)) && { _owner isNotEqualTo "nobody" };
        [_test, _ok, format ["%1, unit %2 of %3 | largest difference %4, skills %5", _name, _index, _owner, _error, _skills]] call _fnc_check;

        // both machines need the originals, the other one can get the unit at any time
        if ( _intensity > 0 ) then {
            private _stored = [_onServer select 1, _onClient select 1];
            private _same = _stored findIf { count _x isNotEqualTo count _original || { (_x vectorDiff _original) findIf { abs _x > TOLERANCE_ORIGINAL } isNotEqualTo -1 } } isEqualTo -1;
            [_test, _same, format ["%1, unit %2 stored skills | server %3, client 1 %4, expected %5", _name, _index, _stored select 0, _stored select 1, _original]] call _fnc_check;
        };
    } forEach _originals;
};

if ( isNull _player1 ) exitWith { ["K01", false, "client 1 is there | no"] call _fnc_check };
[{ isNil "storm_core_state" }, 15] call _fnc_waitFor;

// ---------------------------------------------------------------- what the game does with the skills of a client's own unit
// The effect takes a difference of more than 0.01 for a change by someone else. No storm is running here
([_player1, "skills", ["probe"]] call _fnc_ask) params [["_probe", []]];
private _moved = _probe apply { _x select 2 };
["K01", _moved isNotEqualTo [] && { selectMax _moved < 0.01 }, format ["the game changes set skills only a little | largest %1, [set, after s, difference]: %2", selectMax (_moved + [0]), _probe]] call _fnc_check;

// ---------------------------------------------------------------- AI of the server and of a client
private _groupA = [0.9, [2000, 5200, 0]] call _fnc_skillGroup;
private _groupB = [0.7, [2000, 5300, 0]] call _fnc_skillGroup;
private _units = units _groupA + units _groupB;
missionNamespace setVariable ["mptest_skillUnits", _units, true];
private _originals = _units apply { private _unit = _x; _names apply { _unit skill _x } };

private _movedB = [_groupB, owner _player1] call _fnc_skillOwner;
["K01", _movedB, format ["group B belongs to client 1 | owners %1", _units apply { owner _x }]] call _fnc_check;
uiSleep 5;
// condition of the test: the new owner has to know the skills before STORM does anything
["K01", "before the storm", 0] call _fnc_skillCompare;

["mptest_storm_Skill", 0, 1] call storm_core_fnc_request;
uiSleep 6;
["K01", "storm", 1] call _fnc_skillCompare;

// ---------------------------------------------------------------- change of the owner, and a unit created by the client
private _movedA = [_groupA, owner _player1] call _fnc_skillOwner;
_movedB = [_groupB, 2] call _fnc_skillOwner;
["K02", _movedA && _movedB, format ["owners swapped | %1", _units apply { owner _x }]] call _fnc_check;

[_player1, "skills", ["create"]] call _fnc_ask;
[{ !isNil "mptest_skillCreated" }, 10] call _fnc_waitFor;
private _created = missionNamespace getVariable ["mptest_skillCreated", objNull];
["K02", !isNull _created && { owner _created isEqualTo owner _player1 }, format ["client 1 created a unit | %1", _created]] call _fnc_check;
_units pushBack _created;
_originals pushBack (_names apply { 0.8 });
missionNamespace setVariable ["mptest_skillUnits", _units, true];

// longer than the time in which a new owner doesn't look for changes by others
uiSleep 10;
["K02", "after the change of the owner", 1] call _fnc_skillCompare;

["mptest_storm_Skill", 5, 0.5] call storm_core_fnc_request;
uiSleep 9;
["K02", "new intensity", 0.5] call _fnc_skillCompare;

// ---------------------------------------------------------------- the owner changes in the moment the storm ends
[0] call storm_core_fnc_stop;
private _ownerClient = owner _player1;
_groupA setGroupOwner 2;
_groupB setGroupOwner _ownerClient;
["K03", [{ isNil "storm_fx_ai_skill_handle" && { isNil "storm_core_state" } }, 70] call _fnc_waitFor, "effect has ended | on the server"] call _fnc_check;
uiSleep 5;
["K03", format ["after the storm, owners %1", _units apply { owner _x }], 0] call _fnc_skillCompare;

private _leftServer = (["read"] call mptest_fnc_skillClient) select 1;
["K03", _leftServer isEqualTo [], format ["server cleanup | left: %1", _leftServer]] call _fnc_check;
{
    private _left = ([_x, "skills", ["read"]] call _fnc_ask) param [1, ["no answer"]];
    ["K03", _left isEqualTo [], format ["%1 cleanup | left: %2", name _x, _left]] call _fnc_check;
} forEach (call _fnc_players);

{ deleteVehicle _x } forEach _units;
