/*
* Author: Zorn
* What this machine knows about the places of the placement scenario, about the trees with leaves, the fires, the streamers and the
* plumes.
* Used on the clients (action "placement" of mptest_fnc_scenarioClient) and on the server.
*
* Arguments:
* None
*
* Return Value:
* 0: Client loop runs <BOOL>
* 1: List from the server <ARRAY>
* 2: Places that are shown right now <NUMBER>
* 3: Places that were ever shown <NUMBER>
* 4: Number of the last change of the list that this machine has as a client, 0 for none <NUMBER>
* 5: The same for the leaves: [client loop runs, [tree is null, getPosWorld, particle sources] for each entry of the list,
*    particle sources in the world] <ARRAY>
* 6: The player: [can be hurt, is over water, deaths] <ARRAY>
* 7: The fires: [client loop runs, list from the server, fires that are shown right now, lights] <ARRAY>
* 8: The streamers: [client loop runs, list from the server, bursts that blow right now] <ARRAY>
* 9: The same for the plumes <ARRAY>
*
* Example:
* call mptest_fnc_placementClient;
*
* Public: No
*/

private _state = storm_core_placement_client getOrDefault ["mptest_places", createHashMap];

private _fnc_bursts = {
    params ["_type"];
    private _data = storm_core_placement_client getOrDefault [_type, createHashMap];
    [_type in storm_core_placement_client, _data getOrDefault ["list", []], count (_data getOrDefault ["shown", createHashMap])]
};
private _fires = storm_core_placement_client getOrDefault ["fires", createHashMap];
private _leafabscission = storm_core_placement_client getOrDefault ["leafabscission", createHashMap];
private _sources = _leafabscission getOrDefault ["shown", createHashMap];
private _trees = (_leafabscission getOrDefault ["list", []]) apply {
    private _tree = _x select 0;
    private _shown = (_sources getOrDefault [[_tree] call storm_core_placement_fnc_getKey, []]) param [1, []];
    [isNull _tree, getPosWorld _tree, { !isNull (_x select 0) } count _shown]
};

[
    "mptest_places" in storm_core_placement_client,
    _state getOrDefault ["list", []],
    count (_state getOrDefault ["shown", createHashMap]),
    mptest_placementShows,
    (missionNamespace getVariable ["storm_core_placement_received", createHashMap]) getOrDefault ["mptest_places", 0],
    [
        "leafabscission" in storm_core_placement_client,
        _trees,
        count allMissionObjects "#particlesource"
    ],
    [isDamageAllowed player, surfaceIsWater getPosATL player, missionNamespace getVariable ["mptest_deaths", 0]],
    [
        "fires" in storm_core_placement_client,
        _fires getOrDefault ["list", []],
        count (_fires getOrDefault ["shown", createHashMap]),
        count (missionNamespace getVariable ["storm_fx_fires_lights", createHashMap])
    ],
    ["streamers"] call _fnc_bursts,
    ["plumes"] call _fnc_bursts
]
