/*
* Author: Zorn
* State of core: the calculation of the intensity and the comparison of slots. No storm runs here.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["state"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

[
    ["Intensity of a slot", {
        private _state = createHashMapFromArray [
            ["timeStart", 100],
            ["timeEnd",   200],
            ["slots", createHashMapFromArray [
                ["up",   ["e", "p", 0,    0.8 ]],
                ["down", ["e", "p", 1,    0   ]],
                ["hold", ["e", "p", 0.75, 0.75]]
            ]]
        ];
        private _instant = createHashMapFromArray [
            ["timeStart", 100],
            ["timeEnd",   100],
            ["slots", createHashMapFromArray [ ["up", ["e", "p", 0, 0.5]] ]]
        ];

        {
            _x params ["_name", "_arguments", "_expected"];
            private _got = _arguments call storm_core_fnc_getIntensity;
            [_name, abs (_got - _expected) < 0.0001, format ["got %1, expected %2", _got, _expected]] call autotest_fnc_check;
        } forEach [
            ["before the start",          [_state,   "up",      50 ], 0   ],
            ["at the start",              [_state,   "up",      100], 0   ],
            ["after a quarter",           [_state,   "up",      125], 0.2 ],
            ["halfway",                   [_state,   "up",      150], 0.4 ],
            ["at the end",                [_state,   "up",      200], 0.8 ],
            ["after the end",             [_state,   "up",      999], 0.8 ],
            ["falling, after a quarter",  [_state,   "down",    125], 0.75],
            ["falling, after the end",    [_state,   "down",    999], 0   ],
            ["from = to",                 [_state,   "hold",    150], 0.75],
            ["duration 0, at the start",  [_instant, "up",      100], 0.5 ],
            ["duration 0, before",        [_instant, "up",      99 ], 0   ],
            ["unknown slot",              [_state,   "unknown", 150], 0   ]
        ];
    }],

    ["Comparison of slots", {
        private _running = createHashMapFromArray [
            ["both",     ["e1", "p1", 0.75]],
            ["swapped",  ["e2", "p2", 0.5 ]],
            ["old",      ["e1", "p3", 0.25]],
            ["finished", ["e1", "p4", 0   ]],
            ["restart",  ["e1", "p5", 0   ]],
            ["taken",    ["e1", "p6", 0.5 ]],
            ["silent",   ["e1", "p7", 0.5 ]]
        ];
        private _new = createHashMapFromArray [
            ["both",     ["e1", "p1", 1  ]],
            ["swapped",  ["e2", "pX", 0.5]],
            ["restart",  ["e1", "p5", 1  ]],
            ["taken",    ["e3", "p8", 1  ]],
            ["silent",   ["e1", "pY", 0  ]],
            ["new",      ["e1", "p9", 1  ]],
            ["tooMuch",  ["e1", "pA", 4  ]],
            ["nothing",  ["e1", "pB", 0  ]],
            ["negative", ["e1", "pC", -1 ]]
        ];
        private _slots = [_running, _new, 0.5] call storm_core_fnc_mergeSlots;

        {
            _x params ["_name", "_slot", "_expected"];
            [_name, _slots getOrDefault [_slot, []], _expected] call autotest_fnc_checkEqual;
        } forEach [
            ["in both: from the current intensity",         "both",     ["e1", "p1", 0.75, 0.5 ]],
            ["in both: new effect preset, coef",            "swapped",  ["e2", "pX", 0.5,  0.25]],
            ["only old: fades out",                         "old",      ["e1", "p3", 0.25, 0   ]],
            ["only old and at 0: left out",                 "finished", []                      ],
            ["in both and at 0: starts again",              "restart",  ["e1", "p5", 0,    0.5 ]],
            ["another effect takes the slot: starts at 0",  "taken",    ["e3", "p8", 0,    0.5 ]],
            ["coef 0: the old one fades out",               "silent",   ["e1", "p7", 0.5,  0   ]],
            ["only new: from 0",                            "new",      ["e1", "p9", 0,    0.5 ]],
            ["target is limited to 1",                      "tooMuch",  ["e1", "pA", 0,    1   ]],
            ["only new with coef 0: left out",              "nothing",  []                      ],
            ["only new with a negative coef: left out",     "negative", []                      ]
        ];

        ["arguments are not changed", [_running get "both", _new get "both"], [["e1", "p1", 0.75], ["e1", "p1", 1]]] call autotest_fnc_checkEqual;
        ["both empty", count ([createHashMap, createHashMap, 1] call storm_core_fnc_mergeSlots), 0] call autotest_fnc_checkEqual;
    }]
]
