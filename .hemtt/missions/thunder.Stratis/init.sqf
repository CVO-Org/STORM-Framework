// See description.ext. Singleplayer: this machine is the server and the player.

// seconds of the storm: coming, above the player, leaving, and ending it early
#define RISE 240
#define PEAK 60
#define FALL 240
#define ABORT 120

// strikes with a marker on the map
#define MARKERS 40

// [text, lightning presets instead of those of the storm]
thunder_variants = [
    ["STR_thunder_variant_approaching", ["storm_sfx_lightning_Approaching"]],
    ["STR_thunder_variant_dense", ["thunder_Dense"]],
    ["STR_thunder_variant_east", ["thunder_East"]],
    ["STR_thunder_variant_old", ["storm_sfx_lightning_NonLethal", "storm_sfx_lightning_Distant"]]
];
thunder_variant = 0;
thunder_phase = "STR_thunder_phase_none";
thunder_scenario = scriptNull;
thunder_time = 1;
// [time, distance, direction, marker]
thunder_strikes = [];
thunder_count = 0;

// the same front with a strike every few seconds, to see where they are. And one that ignores the wind
["thunder_Dense", "storm_sfx_lightning_Approaching", createHashMapFromArray [["intervalMin", 2], ["intervalMax", 6]]] call storm_core_fnc_addEffectPreset;
["thunder_East", "storm_sfx_lightning_Approaching", createHashMapFromArray [["directionMode", 2], ["direction", 90]]] call storm_core_fnc_addEffectPreset;

// none of the variants harms, but a variant may be changed to one that does
player allowDamage false;

// the storm keeps the direction of the wind: from the north
setWind [0, -3, true];

thunder_fnc_compass = {
    params ["_degrees"];
    _degrees = (_degrees + 360) mod 360;
    private _names = (localize "STR_thunder_compass") splitString ",";
    format ["%1 (%2°)", _names select ((round (_degrees / 45)) mod 8), round _degrees]
};

thunder_fnc_start = {
    terminate thunder_scenario;
    thunder_scenario = [] spawn {
        private _presets = (thunder_variants select thunder_variant) select 1;
        thunder_phase = "STR_thunder_phase_coming";
        ["storm_presets_Thunderstorm", RISE, 1, _presets] call storm_core_fnc_request;
        sleep RISE;
        thunder_phase = "STR_thunder_phase_peak";
        sleep PEAK;
        thunder_phase = "STR_thunder_phase_passing";
        [FALL] call storm_core_fnc_stop;
        sleep FALL;
        thunder_phase = "STR_thunder_phase_none";
    };
};

// before the peak the front moves back, after it the storm moves on
thunder_fnc_abort = {
    terminate thunder_scenario;
    private _after = thunder_phase in ["STR_thunder_phase_peak", "STR_thunder_phase_passing"];
    thunder_phase = ["STR_thunder_phase_retreat", "STR_thunder_phase_passing"] select _after;
    thunder_scenario = [] spawn {
        [ABORT] call storm_core_fnc_stop;
        sleep ABORT;
        thunder_phase = "STR_thunder_phase_none";
    };
};

// setWind takes where the wind blows to
thunder_fnc_turnWind = {
    private _from = ((round ((windDir + 180) / 90)) * 90 + 90) mod 360;
    private _speed = (vectorMagnitude wind) max 3;
    setWind [-_speed * sin _from, -_speed * cos _from, true];
};

thunder_fnc_nextTime = {
    thunder_time = (thunder_time + 1) mod 3;
    private _hour = [13, 20.25, 23.5] select thunder_time;
    setDate [2035, 6, 21, floor _hour, round ((_hour mod 1) * 60)];
};

private _none = "thunder_phase isEqualTo 'STR_thunder_phase_none'";
private _running = "!(thunder_phase isEqualTo 'STR_thunder_phase_none')";
player addAction [localize "STR_thunder_action_start", { call thunder_fnc_start }, nil, 10, false, true, "", _none];
player addAction [localize "STR_thunder_action_abort", { call thunder_fnc_abort }, nil, 10, false, true, "", _running];
player addAction [localize "STR_thunder_action_variant", { thunder_variant = (thunder_variant + 1) mod count thunder_variants }, nil, 9, false, false, "", _none];
player addAction [localize "STR_thunder_action_wind", { call thunder_fnc_turnWind }, nil, 8, false, false];
player addAction [localize "STR_thunder_action_time", { call thunder_fnc_nextTime }, nil, 7, false, false, "", _none];
player addAction [localize "STR_thunder_action_speed", { setAccTime ([4, 1] select (accTime > 1)) }, nil, 6, false, false];

// every strike: a marker, and a line in the RPT
["storm_sfx_lightning_show", {
    params ["_position"];
    private _distance = player distance2D _position;
    private _direction = player getDir _position;
    thunder_count = thunder_count + 1;

    { (_x select 3) setMarkerColorLocal "ColorGrey" } forEach thunder_strikes;
    private _marker = createMarkerLocal [format ["thunder_strike_%1", thunder_count], ASLToAGL _position];
    _marker setMarkerTypeLocal "mil_dot";
    _marker setMarkerColorLocal "ColorYellow";
    _marker setMarkerTextLocal str thunder_count;
    thunder_strikes pushBack [CBA_missionTime, _distance, _direction, _marker];
    if ( count thunder_strikes > MARKERS ) then { deleteMarkerLocal ((thunder_strikes deleteAt 0) select 3) };

    diag_log text format ["[storm][thunder] strike %1: %2 m, direction %3, %4, wind from %5",
        thunder_count, round _distance, round _direction, localize thunder_phase, round ((windDir + 180) mod 360)];
}] call CBA_fnc_addEventHandler;

// what the lightning does right now
[] spawn {
    while { true } do {
        private _lines = [
            format ["<t size='1.2'>%1</t>", localize "STR_thunder_title"],
            format [localize "STR_thunder_hud_variant", localize ((thunder_variants select thunder_variant) select 0)],
            format [localize "STR_thunder_hud_phase", localize thunder_phase],
            format [localize "STR_thunder_hud_wind", [windDir + 180] call thunder_fnc_compass, (vectorMagnitude wind) toFixed 1]
        ];

        // the same as storm_sfx_lightning_fnc_update decides for the next strike
        if !( isNil "storm_core_state" ) then {
            {
                _y params ["_values", "", "", "_side", "_top", "_calm"];
                private _intensity = [storm_core_state, _x] call storm_core_fnc_getIntensity;
                private _now = [_values, (_intensity / (_top max 0.01)) min 1] call storm_sfx_lightning_fnc_getArea;
                private _mode = _now get "directionmode";
                private _area = localize "STR_thunder_hud_around";
                if ( _mode > 0 && { (_now get "spread") < 360 } ) then {
                    private _heading = [_calm, windDir + 180] select (vectorMagnitude wind >= 1);
                    if ( _mode isEqualTo 2 ) then { _heading = _now get "direction" };
                    if ( _side < 0 ) then { _heading = _heading + 180 };
                    _area = format [localize "STR_thunder_hud_from", [_heading] call thunder_fnc_compass, round ((_now get "spread") / 2)];
                };
                _lines pushBack format [localize "STR_thunder_hud_slot", _x select [10], _intensity toFixed 2, _area,
                    ((_now get "distancemin") / 1000) toFixed 1, ((_now get "distancemax") / 1000) toFixed 1];
            } forEach (missionNamespace getVariable ["storm_sfx_lightning_slots", createHashMap]);
        };

        if ( thunder_strikes isNotEqualTo [] ) then {
            (thunder_strikes select (count thunder_strikes - 1)) params ["_time", "_distance", "_direction"];
            _lines pushBack format [localize "STR_thunder_hud_last", (_distance / 1000) toFixed 1, [_direction] call thunder_fnc_compass,
                (_distance / 343) toFixed 0, round (CBA_missionTime - _time)];
        };
        _lines pushBack format [localize "STR_thunder_hud_count", thunder_count];

        hintSilent parseText (_lines joinString "<br/>");
        uiSleep 1;
    };
};
