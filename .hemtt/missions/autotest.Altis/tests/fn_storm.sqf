/*
* Author: Zorn
* The whole chain of core with fake effects: request, stop, state, loop, effect functions and cleanup.
* The tests build on each other: some leave the storm running for the next one.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["storm"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

#define SLOT_A "autotest_client_client_A"
#define SLOT_B "autotest_client_client_B"
#define SLOT_C "autotest_client_client_C"
#define SLOT_ALL "autotest_all_all_A"
#define SLOT_EXCL "autotest_excl"

[
    ["Start of a storm", {
        call autotest_helper_fnc_fakeEffects;

        // in one go: the game can interrupt this script after any line, and then the loop has already run
        private _calls = [];
        isNil {
            ["FAKE_SAND", 4, 0.8] call storm_core_fnc_request;
            _calls = +autotest_calls;
        };
        private _state = storm_core_state;
        private _slots = _state get "slots";

        ["preset as written in the config", _state get "preset", "fake_Sand"] call autotest_fnc_checkEqual;
        ["slot",                _slots get SLOT_A,    ["autotest_client", "client_A", 0, 0.8]    ] call autotest_fnc_checkEqual;
        ["slot with coef",      _slots get SLOT_EXCL, ["autotest_server", "server_Excl1", 0, 0.4]] call autotest_fnc_checkEqual;
        ["no effect runs before the next frame", _calls, []] call autotest_fnc_checkEqual;

        ["applied within a second", [{ ["onapply", SLOT_A] call autotest_helper_fnc_calls isNotEqualTo [] }, 1] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["JIP event is stored", !isNil { cba_events_eventNamespaceJIP getVariable "storm_core_update" }] call autotest_fnc_check;

        ((["onapply", SLOT_A] call autotest_helper_fnc_calls) select 0 select 1) params ["", "_preset", "_from", "_to", "_remaining"];
        ["onApply: effect preset", _preset, "client_A"] call autotest_fnc_checkEqual;
        ["onApply: from", _from >= 0 && { _from < 0.2 }, _from] call autotest_fnc_check;
        ["onApply: to", _to, 0.8] call autotest_fnc_checkEqual;
        ["onApply: remaining duration", _remaining > 3 && { _remaining <= 4 }, _remaining] call autotest_fnc_check;

        uiSleep 6;
        private _applied = (["onapply"] call autotest_helper_fnc_calls) apply { _x select 1 select 0 };
        _applied sort true;
        ["server, client and all run here, every slot is applied once", _applied, [SLOT_ALL, SLOT_A, SLOT_B, SLOT_EXCL]] call autotest_fnc_checkEqual;

        private _updates = ["onupdate", SLOT_A] call autotest_helper_fnc_calls;
        ["one update per second", count _updates >= 6 && { count _updates <= 8 }, count _updates] call autotest_fnc_check;
        private _wrong = _updates select {
            _x params ["", "_arguments", "_time"];
            (_arguments select 2) isNotEqualTo ([_state, SLOT_A, _time] call storm_core_fnc_getIntensity)
        };
        ["updates follow the state", _wrong, []] call autotest_fnc_checkEqual;
        ["updates go on at the target", (_updates select -1) select 1, [SLOT_A, "client_A", 0.8]] call autotest_fnc_checkEqual;
        ["one loop", call autotest_helper_fnc_loops, 1] call autotest_fnc_checkEqual;
    }],

    ["Request during a transition", {
        autotest_calls = [];
        ["fake_Sand", 10, 0.2] call storm_core_fnc_request;
        uiSleep 3;

        private _old = storm_core_state;
        ["fake_Sand", 4, 1] call storm_core_fnc_request;
        private _new = storm_core_state;

        {
            private _expected = [_old, _x, _new get "timeStart"] call storm_core_fnc_getIntensity;
            private _from = ((_new get "slots") get _x) select 2;
            [_x + " continues without a jump", _from, _expected] call autotest_fnc_checkEqual;
            [_x + " was in the middle", _from > 0.1 && { _from < 0.75 }, _from] call autotest_fnc_check;
        } forEach [SLOT_A, SLOT_EXCL];

        uiSleep 1.5;
        ["applied again", count (["onapply", SLOT_A] call autotest_helper_fnc_calls), 2] call autotest_fnc_checkEqual;
        ["nothing is removed", ["onremove"] call autotest_helper_fnc_calls, []] call autotest_fnc_checkEqual;
        ["still one loop", call autotest_helper_fnc_loops, 1] call autotest_fnc_checkEqual;
    }],

    ["Invalid requests change nothing", {
        private _revision = storm_core_revision;
        {
            _x params ["_name", "_arguments"];
            _arguments call storm_core_fnc_request;
            [_name, storm_core_revision, _revision] call autotest_fnc_checkEqual;
        } forEach [
            ["mistyped preset",        ["fake_Sandd", 10, 1]     ],
            ["empty preset",           ["", 10, 1]               ],
            ["empty preset at 0",      ["", 10, 0]               ],
            ["preset isn't a string",  [5, 10, 1]                ],
            ["negative duration",      ["fake_Snow", -1, 1]      ],
            ["duration isn't finite",  ["fake_Snow", 1e39, 1]    ],
            ["duration is a string",   ["fake_Snow", "10", 1]    ],
            ["intensity above 1",      ["fake_Snow", 10, 1.1]    ],
            ["negative intensity",     ["fake_Snow", 10, -0.1]   ],
            ["intensity is a string",  ["fake_Snow", 10, "1"]    ],
            ["intensity is missing",   ["fake_Snow", 10]         ],
            ["no arguments",           []                        ]
        ];
        {
            _x params ["_name", "_arguments"];
            _arguments call storm_core_fnc_stop;
            [_name, storm_core_revision, _revision] call autotest_fnc_checkEqual;
        } forEach [
            ["stop: negative duration", [-1]],
            ["stop: no duration",       []  ]
        ];
        ["the storm still runs", storm_core_state get "preset", "fake_Sand"] call autotest_fnc_checkEqual;
    }],

    ["Change to another preset", {
        // let the last transition end first
        uiSleep 3;
        autotest_calls = [];
        ["fake_Snow", 3, 0.5] call storm_core_fnc_request;
        private _state = storm_core_state;

        {
            _x params ["_name", "_slot", "_expected"];
            [_name, (_state get "slots") getOrDefault [_slot, []], _expected] call autotest_fnc_checkEqual;
        } forEach [
            ["only old: fades out",                  SLOT_A,    ["autotest_client", "client_A", 1, 0]        ],
            ["in both: new target",                  SLOT_B,    ["autotest_client", "client_B", 1, 0.5]      ],
            ["only new: fades in",                   SLOT_C,    ["autotest_client", "client_C", 0, 0.5]      ],
            ["exclusive slot: other effect preset",  SLOT_EXCL, ["autotest_server", "server_Excl2", 0.5, 0.5]]
        ];

        uiSleep 5;
        private _removed = (["onremove"] call autotest_helper_fnc_calls) apply { _x select 1 };
        _removed sort true;
        ["only the old ones are removed, once", _removed, [[SLOT_ALL, "all_A"], [SLOT_A, "client_A"]]] call autotest_fnc_checkEqual;

        private _early = (["onremove"] call autotest_helper_fnc_calls) select { (_x select 2) < (_state get "timeEnd") };
        ["not before they are at 0", _early, []] call autotest_fnc_checkEqual;

        private _exclusive = (["onapply", SLOT_EXCL] call autotest_helper_fnc_calls) apply { _x select 1 select [0, 4] };
        ["exclusive slot: applied with the new preset", _exclusive, [[SLOT_EXCL, "server_Excl2", 0.5, 0.5]]] call autotest_fnc_checkEqual;

        private _active = keys storm_core_activeSlots;
        _active sort true;
        ["only slots of the new storm are active", _active, [SLOT_B, SLOT_C, SLOT_EXCL]] call autotest_fnc_checkEqual;
    }],

    ["Stop", {
        autotest_calls = [];
        [3] call storm_core_fnc_stop;
        ["state without a preset", storm_core_state get "preset", ""] call autotest_fnc_checkEqual;

        [5] call autotest_helper_fnc_checkClean;
        private _removed = (["onremove"] call autotest_helper_fnc_calls) apply { _x select 1 };
        _removed sort true;
        ["every effect is removed once", _removed, [[SLOT_B, "client_B"], [SLOT_C, "client_C"], [SLOT_EXCL, "server_Excl2"]]] call autotest_fnc_checkEqual;

        private _remaining = ((["onapply", SLOT_B] call autotest_helper_fnc_calls) select 0 select 1) select [2, 3];
        ["onApply for the fade out", (_remaining select 1) isEqualTo 0 && { (_remaining select 2) > 2 }, _remaining] call autotest_fnc_check;

        autotest_calls = [];
        uiSleep 2;
        ["no call after the end", autotest_calls, []] call autotest_fnc_checkEqual;
    }],

    ["Without a storm there is nothing to stop", {
        private _revision = storm_core_revision;
        [0] call storm_core_fnc_stop;
        ["stop", storm_core_revision, _revision] call autotest_fnc_checkEqual;
        ["fake_Sand", 10, 0] call storm_core_fnc_request;
        ["request with intensity 0", storm_core_revision, _revision] call autotest_fnc_checkEqual;
        ["fake_Empty", 10, 1] call storm_core_fnc_request;
        ["storm without effects", storm_core_revision, _revision] call autotest_fnc_checkEqual;
        [] call autotest_helper_fnc_checkClean;
    }],

    ["Duration 0", {
        autotest_calls = [];
        ["fake_Snow", 0, 0.6] call storm_core_fnc_request;
        uiSleep 0.5;
        private _apply = (["onapply", SLOT_C] call autotest_helper_fnc_calls) apply { _x select 1 };
        ["at the target at once", _apply, [[SLOT_C, "client_C", 0.6, 0.6, 0]]] call autotest_fnc_checkEqual;

        ["fake_Snow", 0, 0.6] call storm_core_fnc_request;
        uiSleep 0.5;
        _apply = (["onapply", SLOT_C] call autotest_helper_fnc_calls) apply { _x select 1 };
        ["same request again", _apply select 1, [SLOT_C, "client_C", 0.6, 0.6, 0]] call autotest_fnc_checkEqual;

        [0] call storm_core_fnc_stop;
        [1] call autotest_helper_fnc_checkClean;
    }],

    ["Other ways to end a storm", {
        ["fake_Snow", 0, 1] call storm_core_fnc_request;
        uiSleep 0.5;
        ["fake_Snow", 1, 0] call storm_core_fnc_request;
        ["intensity 0: every slot fades out", values (storm_core_state get "slots") findIf { (_x select 3) isNotEqualTo 0 }, -1] call autotest_fnc_checkEqual;
        [] call autotest_helper_fnc_checkClean;

        ["fake_Snow", 0, 1] call storm_core_fnc_request;
        uiSleep 0.5;
        ["fake_Empty", 1, 1] call storm_core_fnc_request;
        ["preset without effects replaces the running storm", values (storm_core_state get "slots") findIf { (_x select 3) isNotEqualTo 0 }, -1] call autotest_fnc_checkEqual;
        [] call autotest_helper_fnc_checkClean;

        autotest_calls = [];
        isNil {
            ["fake_Snow", 10, 1] call storm_core_fnc_request;
            [10] call storm_core_fnc_stop;
        };
        [1] call autotest_helper_fnc_checkClean;
        ["start and stop in the same frame: no effect was called", autotest_calls, []] call autotest_fnc_checkEqual;
    }],

    ["Restart while it fades out", {
        ["fake_Sand", 0, 1] call storm_core_fnc_request;
        uiSleep 0.5;
        [6] call storm_core_fnc_stop;
        uiSleep 2;
        autotest_calls = [];

        private _old = storm_core_state;
        ["fake_Snow", 2, 1] call storm_core_fnc_request;
        private _new = storm_core_state;
        private _expected = [_old, SLOT_B, _new get "timeStart"] call storm_core_fnc_getIntensity;
        private _slots = _new get "slots";
        ["slot in both continues from where it is", _slots get SLOT_B, ["autotest_client", "client_B", _expected, 1]] call autotest_fnc_checkEqual;
        ["it was fading", _expected > 0.4 && { _expected < 0.8 }, _expected] call autotest_fnc_check;
        ["old slot still fades out", _slots get SLOT_A, ["autotest_client", "client_A", _expected, 0]] call autotest_fnc_checkEqual;

        uiSleep 3.5;
        ["slot in both wasn't removed", ["onremove", SLOT_B] call autotest_helper_fnc_calls, []] call autotest_fnc_checkEqual;
        ["old slot was removed", count (["onremove", SLOT_A] call autotest_helper_fnc_calls), 1] call autotest_fnc_checkEqual;

        [0] call storm_core_fnc_stop;
        [] call autotest_helper_fnc_checkClean;
    }],

    ["New storm just as the old one is cleared", {
        ["fake_Other", 0, 1] call storm_core_fnc_request;
        uiSleep 0.5;

        // the last onRemove is called right before the cleanup
        private _original = autotest_client_fnc_onremove;
        autotest_client_fnc_onremove = { ["fake_Snow", 0, 1] call storm_core_fnc_request };
        autotest_calls = [];
        [0] call storm_core_fnc_stop;
        uiSleep 2.5;
        autotest_client_fnc_onremove = _original;

        ["the new storm runs", !isNil "storm_core_state" && { (storm_core_state get "preset") isEqualTo "fake_Snow" }] call autotest_fnc_check;
        ["its effects are applied once", count (["onapply", SLOT_C] call autotest_helper_fnc_calls), 1] call autotest_fnc_checkEqual;
        ["its JIP event is stored", !isNil { cba_events_eventNamespaceJIP getVariable "storm_core_update" }] call autotest_fnc_check;
        ["one loop", call autotest_helper_fnc_loops, 1] call autotest_fnc_checkEqual;

        [0] call storm_core_fnc_stop;
        [] call autotest_helper_fnc_checkClean;
    }],

    ["Exclusive slot goes to another effect", {
        ["fake_Snow", 0, 1] call storm_core_fnc_request;
        uiSleep 0.5;
        autotest_calls = [];
        ["fake_Other", 4, 1] call storm_core_fnc_request;
        uiSleep 0.5;

        private _calls = autotest_calls select { (_x select 1 select 0) isEqualTo SLOT_EXCL && { (_x select 0) isNotEqualTo "onupdate" } };
        ["first the old effect is removed", _calls param [0, []] select [0, 2], ["onremove", [SLOT_EXCL, "server_Excl2"]]] call autotest_fnc_checkEqual;
        (_calls param [1, ["", []]]) params ["_entry", "_arguments"];
        ["then the new one is applied", [_entry, _arguments param [1, ""]], ["onapply", "client_Excl"]] call autotest_fnc_checkEqual;
        ["from 0", (_arguments param [2, 1]) < 0.2, _arguments] call autotest_fnc_check;

        [0] call storm_core_fnc_stop;
        [] call autotest_helper_fnc_checkClean;
    }],

    ["Late and repeated updates", {
        ["fake_Snow", 0, 1] call storm_core_fnc_request;
        uiSleep 0.5;
        autotest_calls = [];
        private _state = storm_core_state;
        isNil { [_state] call storm_core_fnc_handleUpdate };
        uiSleep 0.5;
        ["the same state again isn't applied", ["onapply"] call autotest_helper_fnc_calls, []] call autotest_fnc_checkEqual;

        [0] call storm_core_fnc_stop;
        [] call autotest_helper_fnc_checkClean;
        autotest_calls = [];
        isNil { [_state] call storm_core_fnc_handleUpdate };
        uiSleep 1.5;
        ["an old state doesn't bring back the storm", autotest_calls, []] call autotest_fnc_checkEqual;
        [] call autotest_helper_fnc_checkClean;
    }],

    ["Requests before the mission runs", {
        // like in init.sqf: the event handlers only collect them
        storm_core_early = [];
        autotest_calls = [];
        ["fake_Sand", 0, 1] call storm_core_fnc_request;
        ["fake_Snow", 0, 0.5] call storm_core_fnc_request;
        uiSleep 1;
        ["they wait", count storm_core_early isEqualTo 2 && { isNil "storm_core_state" }, storm_core_early] call autotest_fnc_check;

        isNil { [] call storm_core_fnc_handleEarly };
        ["then the last one counts", (missionNamespace getVariable ["storm_core_state", createHashMap]) getOrDefault ["preset", ""], "fake_Snow"] call autotest_fnc_checkEqual;
        ["the list is gone", isNil "storm_core_early"] call autotest_fnc_check;

        ["fake_Sand", 0, 1] call storm_core_fnc_request;
        ["from now on they start at once", storm_core_state get "preset", "fake_Sand"] call autotest_fnc_checkEqual;

        // a stop before the mission runs belongs to the storm before it
        storm_core_early = [];
        [0] call storm_core_fnc_stop;
        uiSleep 1;
        ["a stop waits as well", !isNil "storm_core_state"] call autotest_fnc_check;
        isNil { [] call storm_core_fnc_handleEarly };
        [] call autotest_helper_fnc_checkClean;
    }],

    ["Damage", {
        // without ACE medical a unit only has the damage of the game, and setDamage sets every part to the same value
        private _medical = !isNil "ace_medical_fnc_addDamageToUnit";
        [["ACE medical is not loaded", "with ACE medical"] select _medical] call autotest_fnc_log;
        private _fnc_state = {
            params ["_object"];
            private _wounds = 0;
            { _wounds = _wounds + _x } forEach (_object getVariable ["ace_medical_bodyPartDamage", []]);
            [alive _object, damage _object, +((getAllHitPointsDamage _object) param [2, []]), _wounds]
        };
        private _unit = createGroup civilian createUnit ["C_man_1", autotest_base vectorAdd [20, 20, 0], [], 0, "CAN_COLLIDE"];
        _unit disableAI "all";
        private _car = createVehicle ["C_Offroad_01_F", autotest_base vectorAdd [30, 20, 0], [], 0, "CAN_COLLIDE"];
        uiSleep 2;

        {
            _x allowDamage false;
            private _before = [_x] call _fnc_state;
            [_x, 0.5] call storm_core_fnc_addDamage;
            uiSleep 0.5;
            [format ["%1: invulnerable", typeOf _x], [_x] call _fnc_state, _before] call autotest_fnc_checkEqual;
            _x allowDamage true;
        } forEach [_unit, _car];

        [_unit, 0.2] call storm_core_fnc_addDamage;
        uiSleep 0.5;
        private _state = [_unit] call _fnc_state;
        private _wounds = [_state select 1, _state select 3] select _medical;
        ["the unit is injured and lives", (_state select 0) && { _wounds > 0.1 && { _wounds < 0.4 } }, _state] call autotest_fnc_check;
        if ( !_medical ) then {
            // a leg that is worse off must not heal
            private _leg = (getAllHitPointsDamage _unit select 0) findIf { _x == "HitLegs" };
            _unit setHitIndex [_leg, 0.7];
            [_unit, 0.1] call storm_core_fnc_addDamage;
            ["a part that is worse off stays like that", (getAllHitPointsDamage _unit select 2 select _leg) > 0.65, getAllHitPointsDamage _unit] call autotest_fnc_check;
        };
        [_unit, 1] call storm_core_fnc_addDamage;
        ["damage 1 kills", [{ !alive _this }, 10, _unit] call autotest_fnc_waitFor] call autotest_fnc_check;

        for "_i" from 1 to 5 do { [_car, 0.5] call storm_core_fnc_addDamage };
        uiSleep 1;
        ["less than 1 never destroys a vehicle", alive _car && { selectMax (getAllHitPointsDamage _car select 2) > 0.8 }, [_car] call _fnc_state] call autotest_fnc_check;
        [_car, 1] call storm_core_fnc_addDamage;
        ["damage 1 does", !alive _car] call autotest_fnc_check;

        deleteVehicle _unit;
        deleteVehicle _car;
    }, 40],

    ["State as a late joiner gets it", {
        // started 6 s ago, ends in 4 s
        private _fnc_receive = {
            params ["_timeStart", "_timeEnd", "_slots"];
            autotest_calls = [];
            private _state = createHashMapFromArray [
                ["revision",  storm_core_revision + 1],
                ["preset",    "fake_Snow"],
                ["timeStart", CBA_missionTime + _timeStart],
                ["timeEnd",   CBA_missionTime + _timeEnd],
                ["slots",     createHashMapFromArray _slots]
            ];
            isNil { [_state] call storm_core_fnc_handleUpdate };
            uiSleep 0.5;
        };

        [-6, 4, [
            [SLOT_B, ["autotest_client", "client_B", 0, 1]],
            [SLOT_C, ["autotest_client", "client_C", 1, 0]]
        ]] call _fnc_receive;
        {
            _x params ["_slot", "_expected"];
            private _arguments = (["onapply", _slot] call autotest_helper_fnc_calls) param [0, ["", []]] select 1;
            [_slot + ": current intensity", abs ((_arguments param [2, -1]) - _expected) < 0.06, _arguments] call autotest_fnc_check;
            [_slot + ": remaining duration", abs ((_arguments param [4, -1]) - 4) < 0.6, _arguments] call autotest_fnc_check;
        } forEach [ [SLOT_B, 0.6], [SLOT_C, 0.4] ];
        [0] call storm_core_fnc_stop;
        [] call autotest_helper_fnc_checkClean;

        [-6, -1, [ [SLOT_C, ["autotest_client", "client_C", 1, 0]] ]] call _fnc_receive;
        ["a slot that has already faded out isn't applied", autotest_calls, []] call autotest_fnc_checkEqual;
        [] call autotest_helper_fnc_checkClean;
    }],

    ["Client effects wait for the player unit", {
        private _unit = player;
        autotest_calls = [];
        selectNoPlayer;
        ["there is no player unit", [{ isNull player }, 2] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["nothing to follow", isNull (call storm_core_fnc_getFollowObject)] call autotest_fnc_check;

        ["fake_Snow", 0, 1] call storm_core_fnc_request;
        uiSleep 2.5;
        ["server effect runs", count (["onapply", SLOT_EXCL] call autotest_helper_fnc_calls), 1] call autotest_fnc_checkEqual;
        ["client effect waits", autotest_calls select { (_x select 1 select 0) isEqualTo SLOT_C }, []] call autotest_fnc_checkEqual;

        selectPlayer _unit;
        uiSleep 1.5;
        ["client effect starts with the unit", count (["onapply", SLOT_C] call autotest_helper_fnc_calls), 1] call autotest_fnc_checkEqual;

        [0] call storm_core_fnc_stop;
        [] call autotest_helper_fnc_checkClean;
    }],

    ["Object that client effects follow", {
        ["on foot: the unit", call storm_core_fnc_getFollowObject, player] call autotest_fnc_checkEqual;

        private _vehicle = createVehicle ["B_Quadbike_01_F", player getPos [10, 0], [], 0, "NONE"];
        player moveInDriver _vehicle;
        [{ !isNull objectParent player }, 3] call autotest_fnc_waitFor;
        ["in a vehicle: the vehicle", call storm_core_fnc_getFollowObject, _vehicle] call autotest_fnc_checkEqual;

        moveOut player;
        deleteVehicle _vehicle;

        // later suites load everything from config again
        storm_core_classCache = nil;
        autotest_calls = nil;
    }]
]
