/*
* Author: Zorn
* The lightning part of the scenario (dedicated server, scheduled): two clients get the same strikes, and a lethal strike harms
* every unit once, wherever it is local. Only with the word "lightning" in the options of tools\mptest-local.ps1.
* The players are protected (mptest_fnc_protectPlayer): a strike reaches them, but only the AI units are wounded.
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
* call mptest_fnc_scenarioLightning;
*
* Public: No
*/

#define JOIN_TIMEOUT 180
#define SITE [2300, 5200, 0]
// the same as in storm_core_fnc_addDamage: what ACE gets for damage 1
#define ACE_FACTOR 1.2
// ACE makes a wound up to this share larger or smaller by chance
#define ACE_CHANCE 0.1
// metres that a unit may be somewhere else for the machine where it is local
#define DISTANCE_OFF 0.1
// a smaller wound says nothing: the unit is nearly out of reach
#define WOUND_MIN 0.1

if ( isNull _player1 ) exitWith { ["L01", false, "client 1 is there | no"] call _fnc_check };
[{ isNil "storm_core_state" }, 15] call _fnc_waitFor;

// ---------------------------------------------------------------- a second client, if no other part has left one behind
if ( count (call _fnc_players) < 2 ) then {
    "START client9" call _fnc_runner;
    [{ count (call _fnc_players) >= 2 }, JOIN_TIMEOUT] call _fnc_waitFor;
};
private _player2 = ((call _fnc_players) - [_player1]) param [0, objNull];
["L01", !isNull _player2, format ["second client | %1", _player2]] call _fnc_check;
if ( isNull _player2 ) exitWith {};
[_player2] call _fnc_clientUp;
uiSleep 5;

private _clients = [[_player1, "client 1"], [_player2, "client 2"]];
private _fnc_start = {
    ["start"] call mptest_fnc_lightningClient;
    { [_x select 0, "lightning", ["start"]] call _fnc_ask } forEach _clients;
};

// ---------------------------------------------------------------- the same strikes for everyone
call _fnc_start;
["mptest_storm_Lightning", 0, 1] call storm_core_fnc_request;
uiSleep 11;
[0] call storm_core_fnc_stop;
// the storm ends with the next run of the loop
[{ isNil "storm_core_state" }, 5] call _fnc_waitFor;
uiSleep 2;

private _allMarks = [];
private _strikes = (["read"] call mptest_fnc_lightningClient) select 0;
// both players are in one group: together they get one strike per second, not two
["L01", count _strikes >= 6 && { count _strikes <= 13 }, format ["strikes in 11 s | %1", count _strikes]] call _fnc_check;
{
    _x params ["_unit", "_name"];
    ([_unit, "lightning", ["read"]] call _fnc_ask) params [["_got", []], "", ["_objects", -1], ["_marks", []]];

    private _same = count _got isEqualTo count _strikes && {
        _got findIf {
            private _expected = _strikes select (_got find _x);
            (_x select 0) vectorDistance (_expected select 0) > 0.1
            || { (_x select 1) isNotEqualTo (_expected select 1) }
            || { abs ((_x select 2) - (_expected select 2)) > 0.1 }
            || { (_x select 3) isNotEqualTo (_expected select 3) }
        } isEqualTo -1
    };
    ["L01", _same, format ["%1 got the same strikes | %2 of %3", _name, count _got, count _strikes]] call _fnc_check;
    ["L01", _objects isEqualTo 0, format ["%1 no bolt or light left, except for fires | %2", _name, _objects]] call _fnc_check;
    // every client places them on its own. Only strikes on the ground leave one
    private _wrong = _marks select { private _mark = _x; _strikes findIf { (_x select 0) distance2D _mark < 0.5 } < 0 };
    _allMarks pushBack _marks;
    ["L01", _marks isNotEqualTo [] && { _wrong isEqualTo [] }, format ["%1 burnt spots at the strikes | %2, wrong: %3", _name, count _marks, _wrong]] call _fnc_check;
} forEach _clients;
["L01", count (_allMarks select 0) isEqualTo count (_allMarks select 1), format ["both clients have the same number of burnt spots | %1", _allMarks apply { count _x }]] call _fnc_check;

private _stored = allVariables cba_events_eventNamespaceJIP select { "lightning" in toLowerANSI _x };
["L01", _stored isEqualTo [], format ["nothing stored for late joiners | %1", _stored]] call _fnc_check;

uiSleep 5;
private _later = count ((["read"] call mptest_fnc_lightningClient) select 0);
["L01", _later isEqualTo count _strikes, format ["no strike after the storm | %1, before %2", _later, count _strikes]] call _fnc_check;

// a dedicated server draws nothing, but it has to know how tall objects are
private _tower = createVehicle ["Land_TTowerBig_2_F", SITE, [], 0, "CAN_COLLIDE"];
uiSleep 1;
private _point = [SITE vectorAdd [30, 0, 0], 50] call storm_sfx_lightning_fnc_getStrikePoint;
private _height = (_point select 2) - getTerrainHeightASL _point;
["L01", _point distance2D _tower < 1 && { _height > 20 } && { _height < 100 }, format ["a mast draws the strike | %1 m high, %2", _height, _point]] call _fnc_check;
deleteVehicle _tower;

// ---------------------------------------------------------------- damage once, AI of the server and of client 1
private _fnc_unit = {
    params ["_offset"];
    private _unit = createGroup [east, true] createUnit ["O_Soldier_F", SITE, [], 0, "CAN_COLLIDE"];
    _unit disableAI "MOVE";
    _unit setPosATL (SITE vectorAdd _offset);
    _unit
};
private _units = [[0, 8, 0], [0, -8, 0]] apply { [_x] call _fnc_unit };
_units params ["_unitServer", "_unitClient"];

// once, in the same moment as the unit was created, didn't work: wait for the unit, then try again until the owner has changed
private _ownerClient = owner _player1;
private _attempts = 0;
while { owner _unitClient isNotEqualTo _ownerClient && { _attempts < 10 } } do {
    uiSleep 2;
    _attempts = _attempts + 1;
    (group _unitClient) setGroupOwner _ownerClient;
    [{ owner _unitClient isEqualTo _ownerClient }, 2] call _fnc_waitFor;
};
private _moved = owner _unitClient isEqualTo _ownerClient;
["L02", _moved, format ["one unit belongs to client 1 | owners %1, client 1 is %2, attempts %3", _units apply { owner _x }, _ownerClient, _attempts]] call _fnc_check;
uiSleep 3;

// [machine, object] for every damage event, from all machines
private _fnc_hits = {
    private _all = ((["read"] call mptest_fnc_lightningClient) select 1) apply { ["server", _x] };
    {
        _x params ["_client", "_machine"];
        _all append ((([_client, "lightning", ["read"]] call _fnc_ask) param [1, []]) apply { [_machine, _x] });
    } forEach _clients;
    _all
};

call _fnc_start;
private _lethal = ["storm_sfx_lightning_Lethal"] call storm_sfx_lightning_fnc_getValues;
private _woundMost = (_lethal get "damage") * ACE_FACTOR;
private _reach = _lethal get "damageradius";
// measured, because on a slope the units are further away than 8 m. The strike is on the ground, so nothing of it is closer to them
private _distances = _units apply { (getPosASL _x) vectorDistance (AGLToASL SITE) };
[_player2, "lightning", ["strike", AGLToASL SITE]] call _fnc_ask;
uiSleep 4;
private _hits = call _fnc_hits;
{
    private _unit = _x;
    private _machines = (_hits select { (_x select 1) isEqualTo _unit }) apply { _x select 0 };
    private _wounds = 0;
    { _wounds = _wounds + _x } forEach (_unit getVariable ["ace_medical_bodyPartDamage", []]);
    // where it really is, so a unit that has stayed on the server isn't reported as one of the client
    private _machine = ["server", "client 1"] select (owner _unit isEqualTo _ownerClient);
    private _name = "AI of " + _machine;

    ["L02", _machines isEqualTo [_machine], format ["%1 one damage event and only there | %2", _name, _machines]] call _fnc_check;
    // the full damage at the strike, going down to 0 at the reach
    private _distance = _distances select _forEachIndex;
    private _expected = _woundMost * (0 max (1 - _distance / _reach));
    private _margin = _expected * ACE_CHANCE + _woundMost * DISTANCE_OFF / _reach;
    ["L02", _expected >= WOUND_MIN && { abs (_wounds - _expected) <= _margin }, format ["%1 wounds in ACE | %2, expected %3 +- %4 (at least %5) at %6 m from the strike",
        _name, _wounds, _expected, _margin, WOUND_MIN, _distance]] call _fnc_check;
} forEach _units;
{ deleteVehicle _x } forEach _units;

// ---------------------------------------------------------------- one damage event for a player, client 2 alone. It is sent to a protected player too
[_player2, "lightning", ["move", AGLToASL (SITE vectorAdd [100, 0, 0])]] call _fnc_ask;
uiSleep 3;
call _fnc_start;
[_player1, "lightning", ["strike", (getPosASL _player2) vectorAdd [8, 0, 0]]] call _fnc_ask;
uiSleep 4;
_hits = call _fnc_hits;
["L02", _hits isEqualTo [["client 2", _player2]], format ["a strike near client 2 reaches only this player and once | %1", _hits]] call _fnc_check;
