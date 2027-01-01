/*
* Author: Zorn
* The debris part of the scenario (dedicated server, scheduled): two clients see the same objects at the same places, and a
* dangerous one harms every unit once, wherever it is local. Only with the word "debris" in the options of tools\mptest-local.ps1.
* The players are protected (mptest_fnc_protectPlayer): a rock reaches them, but only the AI units are wounded.
* Runs at the end, because it moves client 2 away.
* Called by mptest_fnc_scenario and uses its helpers (_fnc_ask, _fnc_check, _fnc_waitFor, _fnc_runner, _fnc_players, _fnc_clientUp)
* and _player1.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* call mptest_fnc_scenarioDebris;
*
* Public: No
*/

#define JOIN_TIMEOUT 180
#define SITE [2600, 5200, 0]

if ( isNull _player1 ) exitWith { ["D01", false, "client 1 is there | no"] call _fnc_check };
[{ isNil "storm_core_state" }, 15] call _fnc_waitFor;

// ---------------------------------------------------------------- a second client, if no other part has left one behind
if ( count (call _fnc_players) < 2 ) then {
    "START client9" call _fnc_runner;
    [{ count (call _fnc_players) >= 2 }, JOIN_TIMEOUT] call _fnc_waitFor;
};
private _player2 = ((call _fnc_players) - [_player1]) param [0, objNull];
["D01", !isNull _player2, format ["second client | %1", _player2]] call _fnc_check;
if ( isNull _player2 ) exitWith {};
[_player2] call _fnc_clientUp;
uiSleep 5;

private _clients = [[_player1, "client 1"], [_player2, "client 2"]];
private _fnc_start = {
    ["start"] call mptest_fnc_debrisClient;
    { [_x select 0, "debris", ["start"]] call _fnc_ask } forEach _clients;
};

// ---------------------------------------------------------------- the same objects for everyone
// the scenario before this one has moved client 2 away
[_player2, "debris", ["move", (getPosASL _player1) vectorAdd [5, 0, 0]]] call _fnc_ask;
uiSleep 2;
call _fnc_start;
["mptest_storm_Debris", 0, 1] call storm_core_fnc_request;
uiSleep 11;

// while the storm is running: where the objects lie on each client
{
    _x params ["_unit", "_name"];
    private _landed = ([_unit, "debris", ["read"]] call _fnc_ask) param [3, []];
    private _wrong = _landed select { (_x select 0) vectorDistance (_x select 1) > 1 };
    ["D01", count _landed > 3 && { _wrong isEqualTo [] }, format ["%1 objects lie at their impacts | %2, wrong: %3", _name, count _landed, _wrong]] call _fnc_check;
} forEach _clients;

[0] call storm_core_fnc_stop;
[{ isNil "storm_core_state" }, 5] call _fnc_waitFor;
uiSleep 2;

(["read"] call mptest_fnc_debrisClient) params ["_flights", "", "_serverObjects"];
// both players are in one group: together they get two objects per second, not four
["D01", count _flights >= 12 && { count _flights <= 32 }, format ["objects in about 12 s | %1", count _flights]] call _fnc_check;
["D01", _serverObjects isEqualTo 0, format ["the server draws nothing | %1", _serverObjects]] call _fnc_check;
{
    _x params ["_unit", "_name"];
    ([_unit, "debris", ["read"]] call _fnc_ask) params [["_got", []], "", ["_objects", -1]];

    private _same = count _got isEqualTo count _flights;
    if ( _same ) then {
        {
            private _expected = _flights select _forEachIndex;
            if ( (_x select 0) vectorDistance (_expected select 0) > 0.1 || { (_x select 1) vectorDistance (_expected select 1) > 0.1 } || { (_x select 2) isNotEqualTo (_expected select 2) } || { abs ((_x select 3) - (_expected select 3)) > 0.01 } ) then { _same = false };
        } forEach _got;
    };
    ["D01", _same, format ["%1 got the same objects | %2 of %3", _name, count _got, count _flights]] call _fnc_check;
    ["D01", _objects isEqualTo 0, format ["%1 no object left after the storm | %2", _name, _objects]] call _fnc_check;
} forEach _clients;

private _stored = allVariables cba_events_eventNamespaceJIP select { "debris" in toLowerANSI _x };
["D01", _stored isEqualTo [], format ["nothing stored for late joiners | %1", _stored]] call _fnc_check;

// a dedicated server has to know what stops an object
private _house = createVehicle ["Land_i_House_Small_01_V1_F", SITE, [], 0, "CAN_COLLIDE"];
uiSleep 1;
private _above = (getPosASL _house) vectorAdd [0, 0, 100];
private _roof = ([_above, _above vectorDiff [0, 0, 110]] call storm_sfx_debris_fnc_traceLine) param [0, [0, 0, 0]];
private _height = (_roof select 2) - getTerrainHeightASL SITE;
["D01", _height > 2 && { _height < 15 }, format ["a roof stops an object on the server | %1 m high", _height]] call _fnc_check;
deleteVehicle _house;
uiSleep 1;

// ---------------------------------------------------------------- damage once, AI of the server and of client 1
private _fnc_unit = {
    params ["_offset"];
    private _unit = createGroup [east, true] createUnit ["O_Soldier_F", SITE, [], 0, "CAN_COLLIDE"];
    _unit disableAI "MOVE";
    _unit setPosATL (SITE vectorAdd _offset);
    _unit
};
private _units = [[0, 2, 0], [0, -2, 0]] apply { [_x] call _fnc_unit };
_units params ["", "_unitClient"];

// not in the same moment as the unit was created, see mptest_fnc_scenarioLightning
private _ownerClient = owner _player1;
private _attempts = 0;
while { owner _unitClient isNotEqualTo _ownerClient && { _attempts < 10 } } do {
    uiSleep 2;
    _attempts = _attempts + 1;
    (group _unitClient) setGroupOwner _ownerClient;
    [{ owner _unitClient isEqualTo _ownerClient }, 2] call _fnc_waitFor;
};
["D02", owner _unitClient isEqualTo _ownerClient, format ["one unit belongs to client 1 | owners %1, client 1 is %2, attempts %3", _units apply { owner _x }, _ownerClient, _attempts]] call _fnc_check;
uiSleep 3;

// [machine, object] for every damage event, from all machines
private _fnc_hits = {
    private _all = ((["read"] call mptest_fnc_debrisClient) select 1) apply { ["server", _x] };
    {
        _x params ["_client", "_machine"];
        _all append ((([_client, "debris", ["read"]] call _fnc_ask) param [1, []]) apply { [_machine, _x] });
    } forEach _clients;
    _all
};

call _fnc_start;
[_player2, "debris", ["drop", AGLToASL SITE]] call _fnc_ask;
uiSleep 9;
private _hits = call _fnc_hits;
{
    private _unit = _x;
    private _machines = (_hits select { (_x select 1) isEqualTo _unit }) apply { _x select 0 };
    private _wounds = 0;
    { _wounds = _wounds + _x } forEach (_unit getVariable ["ace_medical_bodyPartDamage", []]);
    // where it really is, so a unit that has stayed on the server isn't reported as one of the client
    private _machine = ["server", "client 1"] select (owner _unit isEqualTo _ownerClient);
    private _name = "AI of " + _machine;

    ["D02", _machines isEqualTo [_machine], format ["%1 one damage event and only there | %2", _name, _machines]] call _fnc_check;
    // damage 1.5 at the impact, 0.5 at 2 m, with the factor for ACE and some chance
    ["D02", _wounds > 0.1 && { _wounds < 1 }, format ["%1 wounds in ACE | %2", _name, _wounds]] call _fnc_check;
} forEach _units;
{ deleteVehicle _x } forEach _units;

// ---------------------------------------------------------------- one damage event for a player, client 2 alone. It is sent to a protected player too
[_player2, "debris", ["move", AGLToASL (SITE vectorAdd [100, 0, 0])]] call _fnc_ask;
uiSleep 3;
call _fnc_start;
[_player1, "debris", ["drop", (getPosASL _player2) vectorAdd [2, 0, 0]]] call _fnc_ask;
uiSleep 9;
_hits = call _fnc_hits;
["D02", _hits isEqualTo [["client 2", _player2]], format ["a rock near client 2 reaches only this player and once | %1", _hits]] call _fnc_check;
