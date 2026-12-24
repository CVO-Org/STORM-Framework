/*
* Author: Zorn
* Finds the places the player can switch between, around the town next to the middle of the map:
*   field    open land, with vehicles in 25, 50, 100, 200 and 400 m to see how far one can see
*   car      the same place, in the driver's seat of a car
*   town     a road in the town, between houses
*   forest   among trees
*   hill     a hill with a view over the land
* The places are searched at the start, so the mission also works on another terrain (copy it to feedback.<world>).
*
* Arguments:
* None
*
* Return Value:
* None. Sets feedback_spots: [key, position ATL, direction] per place
*
* Example:
* call feedback_fnc_spots;
*
* Public: No
*/

private _center = [worldSize / 2, worldSize / 2, 0];
private _towns = nearestLocations [_center, ["NameCityCapital", "NameCity", "NameVillage"], worldSize];
private _townPos = if ( _towns isEqualTo [] ) then { _center } else { locationPosition (_towns select 0) };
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

// --- field, and the car on it. The view goes away from the town
private _field = ["meadow - houses - forest - trees"] call _fnc_best;
private _fieldDir = _townPos getDir _field;
{
    private _vehicle = createVehicle [_x select 1, _field getPos [_x select 0, _fieldDir] getPos [6, _fieldDir + 90], [], 0, "CAN_COLLIDE"];
    _vehicle setDir (_fieldDir + 60);
    _vehicle allowDamage false;
    _vehicle lock true;
} forEach [ [25, "C_Offroad_01_red_F"], [50, "C_Offroad_01_blue_F"], [100, "B_MRAP_01_F"], [200, "B_Truck_01_covered_F"], [400, "B_Truck_01_covered_F"] ];

// --- town: a road near the middle, the view along the road
private _roads = _townPos nearRoads 250;
private _town = +_townPos;
private _townDir = 0;
if ( _roads isNotEqualTo [] ) then {
    private _road = _roads select 0;
    _town = getPosATL _road;
    _town set [2, 0];
    private _next = roadsConnectedTo _road;
    if ( _next isNotEqualTo [] ) then { _townDir = _road getDir (_next select 0) };
};

// --- forest and hill, the view away from the town
private _forest = ["forest + trees - meadow - houses"] call _fnc_best;
private _hill = ["hills - houses - forest"] call _fnc_best;

feedback_spots = [
    ["field", _field, _fieldDir],
    ["car", _field getPos [10, _fieldDir - 90], _fieldDir],
    ["town", _town, _townDir],
    ["forest", _forest, _townPos getDir _forest],
    ["hill", _hill, _townPos getDir _hill]
];
feedback_car = objNull;

["spots", feedback_round, (feedback_spots apply { (_x select 0) + " " + str ((_x select 1) apply { round _x }) }) joinString ", "] call feedback_fnc_log;
