#include "..\script_component.hpp"

/*
* Author: Zorn
* Splits players into groups of those close to each other, and returns one random player per group. A group shares its strikes,
* so a hundred players in one place don't get a hundred times as many.
*
* Arguments:
* 0: Players <ARRAY>
* 1: Everyone within this many metres of the chosen player is in its group <NUMBER>
*
* Return Value:
* One player per group <ARRAY>
*
* Example:
* [allPlayers, 600] call storm_sfx_lightning_fnc_groupTargets
*
* Public: No
*/

params ["_players", "_radius"];

private _chosen = [];
while { _players isNotEqualTo [] } do {
    private _player = selectRandom _players;
    _chosen pushBack _player;
    _players = _players select { _x isNotEqualTo _player && { _x distance2D _player > _radius } };
};

_chosen
