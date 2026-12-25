/*
* Author: Zorn
* Looks at a battle: who has noticed the enemy, and is it over? A battle ends when a side is out, after the time limit, or when
* nobody has fired for too long.
*
* Arguments:
* 0: Battle <HASHMAP>
* 1: Seconds since the start <NUMBER>
*
* Return Value:
* None
*
* Example:
* [_battle, 12.5] call aibattle_fnc_check;
*
* Public: No
*/

params ["_battle", "_now"];

(_battle get "units") params ["_west", "_east"];
private _living = [_west, _east] apply { _x select { !(_x getVariable ["aibattle_out", false]) } };

{
    if ( _x select 0 >= 0 ) then { continue };
    private _side = _forEachIndex;
    private _enemies = _living select (1 - _side);
    {
        private _group = _x;
        private _seen = _enemies select { _group knowsAbout _x > 0 };
        if ( _seen isEqualTo [] ) then { continue };
        private _own = units _group select { alive _x };
        if ( _own isEqualTo [] ) then { continue };
        private _distance = selectMin (_seen apply { private _enemy = _x; selectMin (_own apply { _x distance _enemy }) });
        (_battle get "noticed") set [_side, [_now, _distance]];
        break
    } forEach ((_battle get "groups") select _side);
} forEach +(_battle get "noticed");

(_living apply { count _x }) params ["_westLeft", "_eastLeft"];
switch ( true ) do {
    case ( _westLeft isEqualTo 0 && { _eastLeft isEqualTo 0 } ): { [_battle, "both out", "eliminated", _now] call aibattle_fnc_battleOver };
    case ( _eastLeft isEqualTo 0 ): { [_battle, "west", "eliminated", _now] call aibattle_fnc_battleOver };
    case ( _westLeft isEqualTo 0 ): { [_battle, "east", "eliminated", _now] call aibattle_fnc_battleOver };
    case ( _now >= aibattle_options get "timeLimit" ): { [_battle, "undecided", "time limit", _now] call aibattle_fnc_battleOver };
    case ( _now - (_battle get "lastShot") >= aibattle_options get "silence" ): { [_battle, "undecided", "no shots", _now] call aibattle_fnc_battleOver };
};
