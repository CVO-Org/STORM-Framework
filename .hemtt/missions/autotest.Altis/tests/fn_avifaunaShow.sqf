/*
* Author: Zorn
* The birds of fx_avifauna that a player sees: where one bird of a flock is at a time, the objects of a flight from the take-off
* to the landing, a new flight while the birds are in the air, the setting "Visible birds", a flock that is too far away, and a
* flock that the server takes away.
* No flock of the server is needed: the test writes the value of a flock into what the server tells every machine, on this
* machine only, and hands it to the functions of the client. The frames of a flight are run by hand where every step counts.
* What a flight looks like is nothing a test can tell.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["avifaunaShow"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

// a place in the air, offset from the camera, 15 m above the ground: ASL
autotest_helper_fnc_showPlace = {
    params ["_offset"];
    private _place = (AGLToASL positionCameraToWorld [0, 0, 0]) vectorAdd _offset;
    _place set [2, ((getTerrainHeightASL _place) max 0) + 15];
    _place
};

// the value of a flock of 6 that flies, as the server sends it: [revision, pattern, from, to, take-off, seconds]
autotest_helper_fnc_showValue = {
    params ["_revision", "_pattern", "_from", "_to", "_timeStart", "_duration"];
    [_revision, "group", 6, 7, "flight", _to, [_pattern, _from, _to, _timeStart, _duration, 10]]
};

// the server tells this machine of a flock that flies, and the machine shows it. Call it within isNil
autotest_helper_fnc_showStart = {
    params ["_value"];
    storm_fx_avifauna_flocks setVariable ["flock_test", _value];
    ["flock_test", _value, true] call storm_fx_avifauna_fnc_showFlight
};

// the server takes the flock away, and the machine no longer shows it. Call it within isNil
autotest_helper_fnc_showEnd = {
    storm_fx_avifauna_flocks setVariable ["flock_test", nil];
    ["flock_test"] call storm_fx_avifauna_fnc_hideFlight;
};

// the birds of a show that exist
autotest_helper_fnc_showBirds = {
    params ["_name"];
    ((storm_fx_avifauna_shows getOrDefault [_name, createHashMap]) getOrDefault ["birds", []]) select { !isNull _x }
};

[
    ["A bird on the path of its flock", {
        autotest_showVisible = missionNamespace getVariable "storm_fx_avifauna_set_visible";
        storm_fx_avifauna_set_visible = 1;
        // what the server tells every machine
        autotest_showNamespace = isNil "storm_fx_avifauna_flocks";
        if ( autotest_showNamespace ) then { storm_fx_avifauna_flocks = [true] call CBA_fnc_createNamespace };
        private _others = (allVariables storm_fx_avifauna_flocks) select { (_x select [0, 6]) isEqualTo "flock_" && { !isNil { storm_fx_avifauna_flocks getVariable _x } } };
        ["condition: no flock of another test is left", _others, []] call autotest_fnc_checkEqual;
        // the birds of a flock that another test sent on its way
        isNil { { [_x] call storm_fx_avifauna_fnc_hideFlight } forEach keys storm_fx_avifauna_shows };
        ["condition: no flock is shown", count storm_fx_avifauna_shows, 0] call autotest_fnc_checkEqual;

        private _from = [[60, 0, 0]] call autotest_helper_fnc_showPlace;
        private _to = [[160, 40, 0]] call autotest_helper_fnc_showPlace;
        private _flight = ["nearby", _from, _to, 100, 10, 10];
        private _look = [0.25, 1, 4, true];
        private _fnc_bird = {
            params ["_index", "_time", ["_how", _look]];
            [_to, _flight, 7, _index, _how, _time] call storm_fx_avifauna_fnc_getBirdPosition
        };

        ["before the take-off the first bird is where the flight starts", [0, 99] call _fnc_bird, [_from, -1]] call autotest_fnc_checkEqual;
        ["with the take-off it flies", ([0, 100.01] call _fnc_bird) select 1, 0] call autotest_fnc_checkEqual;
        ["and is still next to the plant", (([0, 100.01] call _fnc_bird) select 0) distance _from < 1] call autotest_fnc_check;
        ["the fourth bird takes off 0.75 s later", [([3, 100.7] call _fnc_bird) select 1, ([3, 100.8] call _fnc_bird) select 1], [-1, 0]] call autotest_fnc_checkEqual;

        private _flock = [_to, _flight, 7, 104.5] call storm_fx_avifauna_fnc_getPosition;
        private _bird = ([2, 105] call _fnc_bird) select 0;
        ["on its way a bird is beside the path of its flock, by 6 m at most", [_bird distance _flock > 0, _bird distance _flock < 6], [true, true]] call autotest_fnc_checkEqual;
        ["two birds are in two places", _bird distance (([3, 105] call _fnc_bird) select 0) > 0] call autotest_fnc_check;
        ["every machine gets the same place", [2, 105] call _fnc_bird, [2, 105] call _fnc_bird] call autotest_fnc_checkEqual;

        ["the fifth bird lands one second after the flock", [([4, 110.9] call _fnc_bird) select 1, [4, 111.1] call _fnc_bird], [0, [_to, 1]]] call autotest_fnc_checkEqual;
        ["and is next to the plant just before", (([4, 110.9] call _fnc_bird) select 0) distance _to < 3] call autotest_fnc_check;
        ["a flock that sits has no bird in the air", [_to, [], 7, 0, _look, 105] call storm_fx_avifauna_fnc_getBirdPosition, [_to, 1]] call autotest_fnc_checkEqual;

        // sent somewhere else while it flies: there is no plant to wait in
        private _waiting = [5, 100, [0.1, 1, 4, false]] call _fnc_bird;
        ["a flock that flies already: a bird waits around the start, not in it", [_waiting select 1, (_waiting select 0) distance _from > 0, (_waiting select 0) distance _from < 6], [-1, true, true]] call autotest_fnc_checkEqual;
    }],

    ["The birds of a flight", {
        private _from = [[60, 0, 0]] call autotest_helper_fnc_showPlace;
        private _to = [[130, 30, 0]] call autotest_helper_fnc_showPlace;

        private _isShown = false;
        isNil { _isShown = [[1, "nearby", _from, _to, CBA_missionTime + 1, 8] call autotest_helper_fnc_showValue] call autotest_helper_fnc_showStart };
        private _show = storm_fx_avifauna_shows getOrDefault ["flock_test", createHashMap];
        ["the flight is shown", _isShown] call autotest_fnc_check;
        ["6 birds, and none exists before the take-off", [count (_show getOrDefault ["birds", []]), count (["flock_test"] call autotest_helper_fnc_showBirds)], [6, 0]] call autotest_fnc_checkEqual;
        ["they are moved in every frame", !isNil "storm_fx_avifauna_showHandler"] call autotest_fnc_check;

        ["the first bird takes off", [{ count (["flock_test"] call autotest_helper_fnc_showBirds) > 0 }, 3] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["but not all at once", count (["flock_test"] call autotest_helper_fnc_showBirds) < 6] call autotest_fnc_check;
        ["then all of them fly", [{ count (["flock_test"] call autotest_helper_fnc_showBirds) isEqualTo 6 }, 4] call autotest_fnc_waitFor] call autotest_fnc_check;

        private _birds = ["flock_test"] call autotest_helper_fnc_showBirds;
        private _first = _birds param [0, objNull];
        ["a bird is a crow of this machine alone", [typeOf _first, local _first], ["storm_fx_avifauna_Crow", true]] call autotest_fnc_checkEqual;

        private _far = [];
        private _turned = [];
        private _speeds = [];
        isNil {
            private _time = CBA_missionTime;
            {
                private _target = ([_to, _show get "flight", 7, _forEachIndex, _show get "look", _time] call storm_fx_avifauna_fnc_getBirdPosition) select 0;
                if ( (getPosASL _x) distance _target > 3 ) then { _far pushBack _forEachIndex };
                private _velocity = velocity _x;
                if ( (vectorDir _x) vectorDotProduct (vectorNormalized _velocity) < 0.9 ) then { _turned pushBack _forEachIndex };
                _speeds pushBack (vectorMagnitude _velocity);
            } forEach _birds;
        };
        ["every bird is where its flock says", _far, []] call autotest_fnc_checkEqual;
        ["it looks where it flies", _turned, []] call autotest_fnc_checkEqual;
        ["it is as fast as a crow: more than 3 and less than 18 m/s", _speeds select { _x < 3 || { _x > 18 } }, []] call autotest_fnc_checkEqual;

        ["after the landing of the last bird the show is over", [{ !("flock_test" in storm_fx_avifauna_shows) }, 14] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["its birds are deleted", _birds findIf { !isNull _x }, -1] call autotest_fnc_checkEqual;
        ["and nothing runs in every frame", isNil "storm_fx_avifauna_showHandler"] call autotest_fnc_check;
        isNil { [] call autotest_helper_fnc_showEnd };
    }],

    ["A new flight while the birds are in the air", {
        private _from = [[60, 0, 0]] call autotest_helper_fnc_showPlace;
        private _to = [[260, 0, 0]] call autotest_helper_fnc_showPlace;
        private _away = [[60, 250, 0]] call autotest_helper_fnc_showPlace;

        // it took off 4 seconds ago
        isNil { [[1, "nearby", _from, _to, CBA_missionTime - 4, 30] call autotest_helper_fnc_showValue] call autotest_helper_fnc_showStart };
        ["condition: all 6 birds fly", [{ count (["flock_test"] call autotest_helper_fnc_showBirds) isEqualTo 6 }, 3] call autotest_fnc_waitFor] call autotest_fnc_check;
        private _show = storm_fx_avifauna_shows getOrDefault ["flock_test", createHashMap];
        private _birds = +(_show getOrDefault ["birds", []]);

        private _look = [];
        private _same = false;
        private _stepMax = 0;
        private _off = [];
        private _limit = 0;
        isNil {
            private _time = CBA_missionTime;
            private _flock = [_to, _show get "flight", 7, _time] call storm_fx_avifauna_fnc_getPosition;
            private _value = [2, "retreat", _flock, _away, _time + 0.6, 30] call autotest_helper_fnc_showValue;
            [_value] call autotest_helper_fnc_showStart;
            _look = _show get "look";
            _same = (_show get "birds") isEqualTo _birds;

            // 3 seconds, frame by frame
            storm_fx_avifauna_showTime = _time;
            _limit = (_show get "speed") * 0.02;
            private _last = (_show get "states") apply { _x select 0 };
            for "_frame" from 1 to 150 do {
                [_time + 0.02 * _frame] call storm_fx_avifauna_fnc_moveBirds;
                private _now = (_show get "states") apply { _x select 0 };
                { _stepMax = _stepMax max (_x distance (_last select _forEachIndex)) } forEach _now;
                _last = _now;
            };
            {
                private _target = ([_away, _value select 6, 7, _forEachIndex, _look, _time + 3] call storm_fx_avifauna_fnc_getBirdPosition) select 0;
                if ( _x distance _target > 0.01 ) then { _off pushBack _forEachIndex };
            } forEach _last;
        };
        ["the birds follow each other closer, and wait for no plant", [_look select 0, _look select 3], [0.1, false]] call autotest_fnc_checkEqual;
        ["they are the same birds", _same] call autotest_fnc_check;
        ["none of them jumps: a bird is never faster than it can fly", _stepMax <= _limit * 1.001, [_stepMax, _limit]] call autotest_fnc_check;
        ["after 3 seconds all are on the new path", _off, []] call autotest_fnc_checkEqual;

        isNil { [] call autotest_helper_fnc_showEnd };
        ["a show that is ended deletes its birds at once", [_birds findIf { !isNull _x }, "flock_test" in storm_fx_avifauna_shows, isNil "storm_fx_avifauna_showHandler"], [-1, false, true]] call autotest_fnc_checkEqual;

        // the second shot comes while most of the birds still sit
        private _counts = [];
        private _near = false;
        isNil {
            private _time = CBA_missionTime;
            [[1, "startle", _from, _from, _time - 0.1, 30] call autotest_helper_fnc_showValue] call autotest_helper_fnc_showStart;
            private _show = storm_fx_avifauna_shows get "flock_test";
            [_time + 0.02] call storm_fx_avifauna_fnc_moveBirds;
            _counts pushBack count (["flock_test"] call autotest_helper_fnc_showBirds);

            [[2, "retreat", _from, _away, _time + 0.6, 30] call autotest_helper_fnc_showValue] call autotest_helper_fnc_showStart;
            [_time + 0.04] call storm_fx_avifauna_fnc_moveBirds;
            _counts pushBack count (["flock_test"] call autotest_helper_fnc_showBirds);
            _near = ((_show get "states") findIf { (_x select 0) distance _from > 6 }) < 0;
            [] call autotest_helper_fnc_showEnd;
        };
        ["one bird was out, and with the new flight the others come out of the plant at once", _counts, [1, 6]] call autotest_fnc_checkEqual;
        ["out of the plant, not out of thin air", _near] call autotest_fnc_check;
    }],

    ["The setting, the distance, and a flock that is taken away", {
        private _from = [[60, 0, 0]] call autotest_helper_fnc_showPlace;
        private _to = [[130, 30, 0]] call autotest_helper_fnc_showPlace;
        private _fnc_value = { [1, "nearby", _from, _to, CBA_missionTime - 4, 60] call autotest_helper_fnc_showValue };

        private _counts = [];
        isNil {
            {
                storm_fx_avifauna_set_visible = _x;
                private _isShown = ["flock_test", call _fnc_value, true] call storm_fx_avifauna_fnc_showFlight;
                _counts pushBack [_isShown, count ((storm_fx_avifauna_shows getOrDefault ["flock_test", createHashMap]) getOrDefault ["birds", []])];
                ["flock_test"] call storm_fx_avifauna_fnc_hideFlight;
            } forEach [0.5, 0.1, 0];
            storm_fx_avifauna_set_visible = 1;
        };
        ["'Visible birds' at 50 % shows 3 of 6 birds, at 10 % one, at 0 % none", _counts, [[true, 3], [true, 1], [false, 0]]] call autotest_fnc_checkEqual;

        // 2000 m away
        private _farFrom = [[2000, 0, 0]] call autotest_helper_fnc_showPlace;
        private _farTo = [[2100, 0, 0]] call autotest_helper_fnc_showPlace;
        private _results = [];
        isNil {
            _results pushBack (["flock_test", [1, "nearby", _farFrom, _farTo, CBA_missionTime - 4, 60] call autotest_helper_fnc_showValue] call storm_fx_avifauna_fnc_showFlight);
            _results pushBack ("flock_test" in storm_fx_avifauna_shows);
        };
        ["a flock that is too far away is not shown", _results, [false, false]] call autotest_fnc_checkEqual;

        private _states = [];
        private _birds = [];
        isNil {
            // it flies already, and this machine didn't get its take-off
            storm_fx_avifauna_flocks setVariable ["flock_test", call _fnc_value];
            [] call storm_fx_avifauna_fnc_showTick;
            _states pushBack ("flock_test" in storm_fx_avifauna_shows);
            [CBA_missionTime + 0.02] call storm_fx_avifauna_fnc_moveBirds;
            _birds = ["flock_test"] call autotest_helper_fnc_showBirds;

            // "Visible birds" goes to 0 while it flies
            storm_fx_avifauna_set_visible = 0;
            [] call storm_fx_avifauna_fnc_showTick;
            _states pushBack ("flock_test" in storm_fx_avifauna_shows);
            storm_fx_avifauna_set_visible = 1;
            [] call storm_fx_avifauna_fnc_showTick;
            _states pushBack ("flock_test" in storm_fx_avifauna_shows);

            // the server takes the flock away
            storm_fx_avifauna_flocks setVariable ["flock_test", nil];
            [] call storm_fx_avifauna_fnc_showTick;
            _states pushBack ("flock_test" in storm_fx_avifauna_shows);

            // a flight that is over
            storm_fx_avifauna_flocks setVariable ["flock_test", [1, "nearby", _from, _to, CBA_missionTime - 70, 60] call autotest_helper_fnc_showValue];
            [] call storm_fx_avifauna_fnc_showTick;
            _states pushBack ("flock_test" in storm_fx_avifauna_shows);
            storm_fx_avifauna_flocks setVariable ["flock_test", nil];
        };
        ["a flock that flies already is shown, not with 'Visible birds' at 0, again afterwards, not when the server took it away, and not when its flight is over", _states, [true, false, true, false, false]] call autotest_fnc_checkEqual;
        ["it had all 6 birds in the air at once", count _birds, 6] call autotest_fnc_checkEqual;
        ["and they are deleted", _birds findIf { !isNull _x }, -1] call autotest_fnc_checkEqual;

        // the message of a take-off
        isNil {
            ["storm_fx_avifauna_takeOff", ["flock_test", [1, "nearby", _from, _to, CBA_missionTime + 0.6, 60] call autotest_helper_fnc_showValue]] call CBA_fnc_localEvent;
            _states = ["flock_test" in storm_fx_avifauna_shows];
            ["flock_test"] call storm_fx_avifauna_fnc_hideFlight;
        };
        ["the message of a take-off shows the flock", _states, [true]] call autotest_fnc_checkEqual;
    }],

    ["Cleanup", {
        isNil { { [_x] call storm_fx_avifauna_fnc_hideFlight } forEach keys storm_fx_avifauna_shows };
        ["no flock is shown", count storm_fx_avifauna_shows, 0] call autotest_fnc_checkEqual;
        ["nothing runs in every frame", isNil "storm_fx_avifauna_showHandler"] call autotest_fnc_check;

        if ( autotest_showNamespace ) then {
            storm_fx_avifauna_flocks call CBA_fnc_deleteNamespace;
            storm_fx_avifauna_flocks = nil;
        };
        if ( isNil "autotest_showVisible" ) then { storm_fx_avifauna_set_visible = nil } else { storm_fx_avifauna_set_visible = autotest_showVisible };

        autotest_showVisible = nil;
        autotest_showNamespace = nil;
        autotest_helper_fnc_showPlace = nil;
        autotest_helper_fnc_showValue = nil;
        autotest_helper_fnc_showStart = nil;
        autotest_helper_fnc_showEnd = nil;
        autotest_helper_fnc_showBirds = nil;
        ["no variable of the test is left", (allVariables missionNamespace) select { ((_x select [0, 13]) == "autotest_show" || { (_x select [0, 24]) == "autotest_helper_fnc_show" }) && { !isNil { missionNamespace getVariable _x } } }, []] call autotest_fnc_checkEqual;
    }]
]
