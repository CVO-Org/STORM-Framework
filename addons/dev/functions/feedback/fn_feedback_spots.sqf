#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Finds the places the player can switch between, around the largest town near the middle of the map:
*   field    open land, with vehicles in 25, 50, 100, 200 and 400 m to see how far one can see
*   car      a road near the field, in the driver's seat of a car
*   heli     above the field, next to the pilot of a hovering helicopter
*   town     a road in the town, between houses
*   forest   among trees
*   hill     a hill with a view over the land
* The places are searched at the start, so the scenario also works on every other terrain.
*
* Arguments:
* None
*
* Return Value:
* None. Sets storm_dev_feedback_spots: [key, position ATL, direction, name, text at the top of the screen] per place
*
* Example:
* call storm_dev_fnc_feedback_spots;
*
* Public: No
*/

private _center = [worldSize / 2, worldSize / 2, 0];
private _towns = nearestLocations [_center, ["NameCityCapital", "NameCity", "NameVillage"], worldSize];
private _fnc_houses = {
    params ["_position", "_radius"];
    count nearestTerrainObjects [_position, ["HOUSE", "BUILDING"], _radius, false, true]
};

// the largest of the ten places nearest to the middle of the map
private _townPos = _center;
private _most = -1;
{
    private _position = locationPosition _x;
    private _count = [_position, 200] call _fnc_houses;
    if ( _count > _most ) then { _most = _count; _townPos = _position };
} forEach (_towns select [0, 10]);
_townPos set [2, 0];

// the best place for an expression within 1.5 km of the town, never on water
private _fnc_best = {
    params ["_expression"];
    private _places = selectBestPlaces [_townPos, 1500, _expression + " - 10 * sea", 50, 10];
    private _index = _places findIf { !surfaceIsWater (_x select 0) };
    if ( _index isEqualTo -1 ) exitWith { +_townPos };
    private _position = (_places select _index) select 0;
    [_position select 0, _position select 1, 0]
};

// --- field, the view goes away from the town
private _field = ["meadow - houses - forest - trees"] call _fnc_best;
private _fieldDir = _townPos getDir _field;
{
    private _vehicle = createVehicle [_x select 1, _field getPos [_x select 0, _fieldDir] getPos [6, _fieldDir + 90], [], 0, "CAN_COLLIDE"];
    _vehicle setDir (_fieldDir + 60);
    _vehicle allowDamage false;
    _vehicle lock true;
} forEach [ [25, "C_Offroad_01_red_F"], [50, "C_Offroad_01_blue_F"], [100, "B_MRAP_01_F"], [200, "B_Truck_01_covered_F"], [400, "B_Truck_01_covered_F"] ];

// --- car: the nearest road for cars, the view along it. Beside a road, bushes and fences stop the car
private _car = _field getPos [10, _fieldDir - 90];
private _carDir = _fieldDir;
private _carRoads = (_field nearRoads 1000) select {
    (getRoadInfo _x) params ["_type", "", "_isPedestrian", "", "", "", "", "", "_isBridge"];
    _type in ["ROAD", "MAIN ROAD", "TRACK"] && { !_isPedestrian } && { !_isBridge } && { count roadsConnectedTo _x > 1 }
};
if ( _carRoads isNotEqualTo [] ) then {
    _carRoads = [_carRoads, [_field], { _x distance2D _input0 }, "ASCEND"] call BIS_fnc_sortBy;
    private _road = _carRoads select 0;
    _car = getPosATL _road;
    _car set [2, 0];
    _carDir = _road getDir ((roadsConnectedTo _road) select 0);
};

// --- town: the road with the most houses around it, the view along the road to the side with more houses
private _roads = _townPos nearRoads 250;
private _town = +_townPos;
private _townDir = 0;
if ( _roads isNotEqualTo [] ) then {
    private _road = _roads select 0;
    _most = -1;
    {
        private _count = [getPosATL _x, 40] call _fnc_houses;
        if ( _count > _most ) then { _most = _count; _road = _x };
    } forEach _roads;
    _town = getPosATL _road;
    _town set [2, 0];
    private _next = roadsConnectedTo _road;
    _most = -1;
    {
        private _dir = _road getDir _x;
        private _count = [_road getPos [50, _dir], 40] call _fnc_houses;
        if ( _count > _most ) then { _most = _count; _townDir = _dir };
    } forEach _next;
};

// --- forest and hill, the view away from the town
private _forest = ["forest + trees - meadow - houses"] call _fnc_best;
private _hill = ["hills - houses - forest"] call _fnc_best;

GVAR(feedback_spots) = [
    ["field", _field, _fieldDir, LLSTRING(feedback_place_field), LLSTRING(feedback_view_field)],
    ["car", _car, _carDir, LLSTRING(feedback_place_car), LLSTRING(feedback_view_car)],
    ["heli", [_field select 0, _field select 1, 80], _fieldDir, LLSTRING(feedback_place_heli), LLSTRING(feedback_view_heli)],
    ["town", _town, _townDir, LLSTRING(feedback_place_town), LLSTRING(feedback_view_town)],
    ["forest", _forest, _townPos getDir _forest, LLSTRING(feedback_place_forest), LLSTRING(feedback_view_forest)],
    ["hill", _hill, _townPos getDir _hill, LLSTRING(feedback_place_hill), LLSTRING(feedback_view_hill)]
];
GVAR(feedback_vehicle) = objNull;

["spots", GVAR(feedback_round), (GVAR(feedback_spots) apply { (_x select 0) + " " + str ((_x select 1) apply { round _x }) }) joinString ", "] call FUNC(feedback_log);
