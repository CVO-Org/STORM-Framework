/*
* Author: Zorn
* What this machine knows about the places of the placement scenario, about the trees with leaves, the fires and the streamers.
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
* 4: Something is stored for late joiners <BOOL>
* 5: The same for the leaves: [client loop runs, [tree is null, getPosWorld, particle sources] for each entry of the list,
*    particle sources in the world, something is stored for late joiners] <ARRAY>
* 6: The player: [can be hurt, is over water, deaths] <ARRAY>
* 7: The fires: [client loop runs, list from the server, fires that are shown right now, lights, something is stored for late joiners] <ARRAY>
* 8: The streamers: [client loop runs, list from the server, bursts that blow right now, something is stored for late joiners] <ARRAY>
*
* Example:
* call mptest_fnc_placementClient;
*
* Public: No
*/

private _state = storm_core_placement_client getOrDefault ["mptest_places", createHashMap];

private _streamers = storm_core_placement_client getOrDefault ["streamers", createHashMap];
private _fires = storm_core_placement_client getOrDefault ["fires", createHashMap];
private _leaves = storm_core_placement_client getOrDefault ["leaves", createHashMap];
private _sources = _leaves getOrDefault ["shown", createHashMap];
private _trees = (_leaves getOrDefault ["list", []]) apply {
    private _tree = _x select 0;
    private _shown = (_sources getOrDefault [[_tree] call storm_core_placement_fnc_getKey, []]) param [1, []];
    [isNull _tree, getPosWorld _tree, { !isNull (_x select 0) } count _shown]
};

[
    "mptest_places" in storm_core_placement_client,
    _state getOrDefault ["list", []],
    count (_state getOrDefault ["shown", createHashMap]),
    mptest_placementShows,
    !isNil { cba_events_eventNamespaceJIP getVariable "storm_core_placement_list_mptest_places" },
    [
        "leaves" in storm_core_placement_client,
        _trees,
        count allMissionObjects "#particlesource",
        !isNil { cba_events_eventNamespaceJIP getVariable "storm_core_placement_list_leaves" }
    ],
    [isDamageAllowed player, surfaceIsWater getPosATL player, missionNamespace getVariable ["mptest_deaths", 0]],
    [
        "fires" in storm_core_placement_client,
        _fires getOrDefault ["list", []],
        count (_fires getOrDefault ["shown", createHashMap]),
        count (missionNamespace getVariable ["storm_sfx_fires_lights", createHashMap]),
        !isNil { cba_events_eventNamespaceJIP getVariable "storm_core_placement_list_fires" }
    ],
    [
        "streamers" in storm_core_placement_client,
        _streamers getOrDefault ["list", []],
        count (_streamers getOrDefault ["shown", createHashMap]),
        !isNil { cba_events_eventNamespaceJIP getVariable "storm_core_placement_list_streamers" }
    ]
]
