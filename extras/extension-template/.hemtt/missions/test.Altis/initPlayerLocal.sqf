// Entries in the action menu (mouse wheel) to start and stop the storms.
// Add a line for every storm of yours: text, class in addons\storms\CfgStorms.hpp, seconds until it is there, intensity 0 to 1, modifiers

params ["_player"];

{
    _x params ["_text", "_storm", "_duration", "_intensity", ["_modifiers", []]];

    _player addAction [
        _text,
        {
            params ["", "", "", "_request"];
            _request call storm_core_fnc_request;
        },
        [_storm, _duration, _intensity, _modifiers]
    ];
} forEach [
    ["Red dust storm",              "mytag_storm_RedDust", 30, 1  ],
    ["Red dust storm, half of it",  "mytag_storm_RedDust", 30, 0.5],
    ["Red dust storm, light",       "mytag_storm_RedDust", 30, 1, ["Light"]]
];

_player addAction ["Stop the storm", { [30] call storm_core_fnc_stop; }];
