#include "..\script_component.hpp"

// Tries per wanted plant
#define TRIES 4
// Metres around a random point in which plants are looked at, and how many of them. So a forest costs no more than a field
#define SAMPLE_RADIUS 30
#define LOOKS 5

/*
* Author: Zorn
* Server: picks plants of the terrain around a place in which a flock of a kind can sit: tall enough, not destroyed and not hidden.
* Of the plants around a random point the tallest one is taken, because birds prefer the tall ones.
*
* Arguments:
* 0: Position <ARRAY>
* 1: Radius in metres <NUMBER>
* 2: How many at most <NUMBER>
* 3: Request, "kind" is the kind of flock in lower case, see CfgStorm_Avifauna >> Kinds <HASHMAP>
*
* Return Value:
* [plant, [where the birds sit ASL, height of the plant in metres]] for each <ARRAY>
*
* Example:
* [getPosATL player, 400, 3, createHashMapFromArray [["kind", "group"]]] call storm_fx_avifauna_fnc_findPlants
*
* Public: No
*/

params ["_position", "_radius", "_count", "_request"];

private _kind = ([] call FUNC(getConfig)) get "kinds" get (_request get "kind");
private _types = _kind get "plants";
private _heightMin = _kind get "heightmin";
private _perch = _kind get "perch";

private _found = [];
private _plants = [];
for "_try" from 1 to (_count * TRIES) do {
    if ( count _found >= _count ) exitWith {};

    private _point = _position getPos [_radius * sqrt random 1, random 360];
    private _near = nearestTerrainObjects [_point, _types, SAMPLE_RADIUS, false, true];

    private _best = objNull;
    private _bestPerch = [];
    for "_i" from 1 to (LOOKS min count _near) do {
        private _plant = _near deleteAt floor random count _near;
        if ( damage _plant >= 1 || { isObjectHidden _plant } || { _plant in _plants } ) then { continue };

        private _plantPerch = [_plant, _perch] call FUNC(getPerch);
        private _height = _plantPerch select 1;
        if ( _height >= _heightMin && { _bestPerch isEqualTo [] || { _height > _bestPerch select 1 } } ) then {
            _best = _plant;
            _bestPerch = _plantPerch;
        };
    };

    if ( !isNull _best ) then {
        _plants pushBack _best;
        _found pushBack [_best, _bestPerch];
    };
};

_found
