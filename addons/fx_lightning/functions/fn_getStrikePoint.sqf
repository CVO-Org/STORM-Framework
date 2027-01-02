#include "..\script_component.hpp"

// Map types of tall terrain objects. nearestObjects would miss buildings of the terrain that aren't loaded near the server
#define TALL_TERRAIN ["TREE", "HOUSE", "BUILDING", "HOSPITAL", "RUIN", "CHURCH", "CHAPEL", "LIGHTHOUSE", "TRANSMITTER", "WATERTOWER", "VIEW-TOWER", "STACK", "POWER LINES", "POWERWIND"]

// metres above the ground from which an object counts as tall
#define TALL_HEIGHT 5

// metres above the ground where the search for the surface starts. Higher than any mast
#define SKY 500

/*
* Author: Zorn
* Finds the point a strike hits: the top of the tallest object nearby, otherwise what is highest at the given place.
*
* Arguments:
* 0: Position, the height doesn't matter <ARRAY>
* 1: Radius in metres in which tall objects draw the strike, 0 for none <NUMBER>
*
* Return Value:
* Position ASL, at sea not below the surface <ARRAY>
*
* Example:
* [getPosASL player, 50] call storm_sfx_lightning_fnc_getStrikePoint
*
* Public: No
*/

params ["_position", "_radius"];
_position params ["_posX", "_posY"];

private _tallest = objNull;
private _top = -1e6;

if ( _radius > 0 ) then {
    private _objects = nearestTerrainObjects [[_posX, _posY], TALL_TERRAIN, _radius, false, true];
    // buildings of the mission
    _objects append nearestObjects [[_posX, _posY, 0], ["House"], _radius, true];
    {
        if ( isObjectHidden _x || { damage _x >= 1 } ) then { continue };

        // the visual box: the other ones can be much higher than a building
        private _peak = (_x modelToWorldWorld [0, 0, (0 boundingBoxReal _x) select 1 select 2]) select 2;
        if ( _peak > _top && { _peak - getTerrainHeightASL getPosASL _x >= TALL_HEIGHT } ) then {
            _tallest = _x;
            _top = _peak;
        };
    } forEach _objects;
};

if ( !isNull _tallest ) then {
    (getPosASL _tallest) params ["_objectX", "_objectY"];
    _posX = _objectX;
    _posY = _objectY;
};

private _ground = (getTerrainHeightASL [_posX, _posY]) max 0;
private _hits = lineIntersectsSurfaces [[_posX, _posY, _ground + SKY], [_posX, _posY, _ground - 1], objNull, objNull, true, 1, "VIEW", "FIRE"];

private _height = _ground;
private _object = objNull;
if ( _hits isNotEqualTo [] ) then {
    (_hits select 0) params ["_point", "", "_hitObject", "_parent"];
    _height = (_point select 2) max _ground;
    _object = [_parent, _hitObject] select (isNull _parent);
};

// the line can miss the object, for example between the bars of a mast
if ( !isNull _tallest && { _object isNotEqualTo _tallest } ) then { _height = _height max _top };

[_posX, _posY, _height]
