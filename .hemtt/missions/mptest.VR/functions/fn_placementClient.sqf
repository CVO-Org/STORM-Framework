/*
* Author: Zorn
* What this machine knows about the places of the placement scenario.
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
*
* Example:
* call mptest_fnc_placementClient;
*
* Public: No
*/

private _state = storm_core_placement_client getOrDefault ["mptest_places", createHashMap];
[
    "mptest_places" in storm_core_placement_client,
    _state getOrDefault ["list", []],
    count (_state getOrDefault ["shown", createHashMap]),
    mptest_placementShows,
    !isNil { cba_events_eventNamespaceJIP getVariable "storm_core_placement_list_mptest_places" }
]
