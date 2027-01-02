/*
* Author: Zorn
* The effect "lightning": how often and where strikes come, what a strike shows, what it harms, and the cleanup.
* What a strike looks and sounds like is nothing a test can tell.
*
* Notes:
* - The strikes that harm something are at autotest_site (init.sqf), away from the player and the units of the mission.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["lightning"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

#define SITE autotest_site

// what burns after a strike, see script_component.hpp of the addon
#define FIRE_NONE 0
#define FIRE_GROUND 1
#define FIRE_TREE 2

// starts to record the events of the effect: strikes, and the damage that arrives on this machine
autotest_helper_fnc_lightningRecord = {
    autotest_strikes = [];
    autotest_damages = [];
    if ( !isNil "autotest_lightningHandlers" ) exitWith {};
    autotest_lightningHandlers = [
        ["storm_fx_lightning_show",   { autotest_strikes pushBack [_this select 0, CBA_missionTime, _this select 3, _this select 4, _this select 5] }] call CBA_fnc_addEventHandler,
        ["storm_fx_lightning_damage", { autotest_damages pushBack _this }] call CBA_fnc_addEventHandler
    ];
};

// damage events for an object
autotest_helper_fnc_lightningHits = {
    params ["_object"];
    { (_x select 0) isEqualTo _object } count autotest_damages
};

// everything that can tell that an object was harmed. The sum of the wounds comes from ACE medical
autotest_helper_fnc_lightningState = {
    params ["_object"];
    private _wounds = 0;
    { _wounds = _wounds + _x } forEach (_object getVariable ["ace_medical_bodyPartDamage", []]);
    [alive _object, damage _object, (getAllHitPointsDamage _object) param [2, []], _wounds]
};

autotest_helper_fnc_lightningUnit = {
    params ["_offset"];
    private _unit = createGroup civilian createUnit ["C_man_1", SITE, [], 0, "CAN_COLLIDE"];
    _unit disableAI "all";
    _unit setPosATL (SITE vectorAdd _offset);
    autotest_lightningObjects pushBack _unit;
    _unit
};

autotest_helper_fnc_lightningObject = {
    params ["_class", "_offset"];
    private _object = createVehicle [_class, SITE vectorAdd _offset, [], 0, "CAN_COLLIDE"];
    autotest_lightningObjects pushBack _object;
    _object
};

autotest_helper_fnc_lightningDelete = {
    { deleteVehicle _x } forEach autotest_lightningObjects;
    autotest_lightningObjects = [];
};

autotest_helper_fnc_lightningBolts = { allMissionObjects "Lightning1_F" + allMissionObjects "Lightning2_F" };

// what burns would go on for up to 3 minutes, also after a storm. The test "What burns after a strike" lets a fire end by itself
autotest_helper_fnc_lightningPutOut = {
    { [_x select 0, true] call storm_fx_lightning_fnc_extinguish } forEach +(missionNamespace getVariable ["storm_fx_lightning_fires", []]);
};

autotest_helper_fnc_checkNoLightning = {
    call autotest_helper_fnc_lightningPutOut;
    call storm_core_fnc_clearMarks;
    // The light first: it is there for the whole strike, but the bolt only comes 0.15 s after it. A strike right before
    // the end of the storm has no bolt yet
    ["no light left", [{ allMissionObjects "#lightpoint" isEqualTo [] }, 3] call autotest_fnc_waitFor] call autotest_fnc_check;
    ["no bolt left", [{ call autotest_helper_fnc_lightningBolts isEqualTo [] }, 3] call autotest_fnc_waitFor] call autotest_fnc_check;
    // A thunder 10 km away comes 29 s late and rumbles up to 55 s. Its sound source goes with the helper, at the latest
    // 90 s of mission time after it starts. Mission time can fall behind real time right after the start of the game.
    // Not all sound objects: shortly after the start the game has others of its own in the world, km away
    ["no thunder left", [{ allMissionObjects "Helper_Base_F" isEqualTo [] }, 120] call autotest_fnc_waitFor] call autotest_fnc_check;
    // a sound source without its helper: the thunder of a strike up to 1 km away plays at the strike
    private _strikes = (missionNamespace getVariable ["autotest_strikes", []]) apply { _x select 0 };
    private _left = allMissionObjects "#soundonvehicle" select { private _sound = _x; _strikes findIf { _sound distance _x < 50 } > -1 };
    ["no sound left at the strikes", _left, []] call autotest_fnc_checkEqual;
    private _variables = allVariables missionNamespace select {
        (_x select [0, 19]) == "storm_fx_lightning_" && { !("_fnc_" in toLowerANSI _x) } && { !("_set_" in toLowerANSI _x) } && { !isNil { missionNamespace getVariable _x } }
    };
    ["no variables left", _variables, []] call autotest_fnc_checkEqual;
};

[
    ["Presets", {
        autotest_lightningObjects = [];
        call autotest_helper_fnc_lightningRecord;

        // storms of this suite
        storm_core_classCache = createHashMap;
        {
            _x params ["_name", "_presets"];
            storm_core_classCache set ["cfgstorms/" + toLowerANSI _name, createHashMapFromArray [
                ["classname", _name], ["scope", 2], ["displayname", ""],
                ["lightning", _presets]
            ]];
        } forEach [
            ["lightning_Both", ["storm_fx_lightning_NonLethal", "storm_fx_lightning_Lethal"]],
            ["lightning_Fast", ["autotest_lightning_fast"]]
        ];

        // like classes in a mission that don't inherit from the base class: the other values are missing
        {
            _x params ["_name", "_values"];
            storm_core_classCache set ["cfgstorm_effectpresets/" + _name, createHashMapFromArray ([
                ["classname", _name], ["scope", 2], ["effect", "lightning"], ["slot", ""]
            ] + _values)];
        } forEach [
            // a strike with nearly every run of the loop
            ["autotest_lightning_fast", [["intervalmin", 1], ["intervalmax", 1], ["distancemin", 200], ["distancemax", 300], ["attraction", 0]]],
            // too far away to be shown, for tests with hundreds of strikes
            ["autotest_lightning_far",  [["distancemin", 6000], ["distancemax", 6500], ["attraction", 0]]]
        ];

        private _names = "getText (_x >> 'effect') == 'lightning' && { getNumber (_x >> 'scope') == 2 }" configClasses (configFile >> "CfgStorm_EffectPresets");
        _names = _names apply { configName _x };
        _names sort true;
        ["all presets", _names, ["storm_fx_lightning_Approaching", "storm_fx_lightning_Distant", "storm_fx_lightning_Dry", "storm_fx_lightning_Lethal", "storm_fx_lightning_Lethal_Rare", "storm_fx_lightning_NonLethal", "storm_fx_lightning_NonLethal_Frequent"]] call autotest_fnc_checkEqual;

        private _keys = ["intervalmin", "intervalmax", "distancemin", "distancemax", "distanceminstart", "distancemaxstart", "directionmode", "direction", "spread", "spreadstart", "attraction", "damage", "damagevehicle", "damageradius", "fire", "mark"];
        {
            private _values = [_x] call storm_fx_lightning_fnc_getValues;
            [_x + ": all values are numbers", _keys select { !((_values getOrDefault [_x, ""]) isEqualType 0) }, []] call autotest_fnc_checkEqual;
        } forEach (_names + ["autotest_lightning_fast"]);

        private _harmless = ["storm_fx_lightning_NonLethal"] call storm_fx_lightning_fnc_getValues;
        ["NonLethal has no damage", [_harmless get "damage", _harmless get "damagevehicle"], [0, 0]] call autotest_fnc_checkEqual;
        private _lethal = ["storm_fx_lightning_Lethal"] call storm_fx_lightning_fnc_getValues;
        ["Lethal kills", (_lethal get "damage") >= 1] call autotest_fnc_check;

        storm_core_classCache set ["cfgstorm_effectpresets/autotest_other", createHashMapFromArray [["classname", "autotest_other"], ["scope", 2], ["effect", "sound"]]];
        ["a preset of another effect is rejected", count (["autotest_other"] call storm_fx_lightning_fnc_getValues), 0] call autotest_fnc_checkEqual;

        // the thunders of the three pools: 6 near, 25 in the middle, 18 far
        private _thunders = "(configName _x select [0, 26]) == 'storm_fx_lightning_Thunder'" configClasses (configFile >> "CfgSounds");
        ["49 thunders", count _thunders, 49] call autotest_fnc_checkEqual;
        private _missing = (_thunders apply { (getArray (_x >> "sound") param [0, ""]) trim ["\", 1] }) select { _x isEqualTo "" || { !fileExists _x } };
        ["every thunder file exists", _missing, []] call autotest_fnc_checkEqual;
        {
            [_x + " exists", isClass (configFile >> "CfgVehicles" >> _x)] call autotest_fnc_check;
        } forEach ["Lightning1_F", "Lightning2_F"];
    }],

    ["The interval follows the intensity", {
        private _values = ["storm_fx_lightning_NonLethal"] call storm_fx_lightning_fnc_getValues;
        {
            _x params ["_intensity", "_expected"];
            private _got = [_values, _intensity] call storm_fx_lightning_fnc_getInterval;
            [format ["intensity %1", _intensity], abs (_got - _expected) < 0.1, _got] call autotest_fnc_check;
        } forEach [ [0, 180], [0.5, 36], [1, 20] ];

        // 4000 seconds of a storm at once. The strikes come by chance, so only roughly as many as expected
        private _fnc_count = {
            params ["_intensity"];
            isNil {
                autotest_strikes = [];
                ["autotest_slot", "autotest_lightning_far"] call storm_fx_lightning_fnc_apply;
                for "_i" from 1 to 4000 do {
                    (storm_fx_lightning_slots get "autotest_slot") set [1, CBA_missionTime - 1];
                    ["autotest_slot", "autotest_lightning_far", _intensity] call storm_fx_lightning_fnc_update;
                };
                ["autotest_slot"] call storm_fx_lightning_fnc_remove;
            };
            count autotest_strikes
        };
        {
            _x params ["_intensity", "_expected"];
            private _got = [_intensity] call _fnc_count;
            [format ["strikes in 4000 s at intensity %1, about %2", _intensity, _expected], abs (_got - _expected) <= _expected * 0.35, _got] call autotest_fnc_check;
        } forEach [ [0, 0], [0.5, 111], [1, 200] ];
    }],

    ["Distances", {
        private _units = [[0, 0, 0], [30, 0, 0], [2000, 0, 0]] apply { [_x] call autotest_helper_fnc_lightningUnit };
        private _values = +(["storm_fx_lightning_NonLethal"] call storm_fx_lightning_fnc_getValues);
        _values set ["attraction", 0];

        private _center = _units select 0;
        private _positions = [];
        for "_i" from 1 to 300 do { _positions pushBack ([_values, _center, _units] call storm_fx_lightning_fnc_getPosition) };
        _positions = _positions select { _x isNotEqualTo [] };
        ["nearly always finds a place", count _positions > 290, count _positions] call autotest_fnc_check;

        private _distances = _positions apply { _center distance2D _x };
        ["not further than distanceMax", selectMax _distances <= 601, selectMax _distances] call autotest_fnc_check;
        ["uses the whole range", selectMin _distances < 120 && { selectMax _distances > 500 }, [selectMin _distances, selectMax _distances]] call autotest_fnc_check;
        private _closest = selectMin (_positions apply { private _position = _x; selectMin (_units apply { _x distance2D _position }) });
        ["never closer than distanceMin to any player", _closest >= 49.9, _closest] call autotest_fnc_check;

        call autotest_helper_fnc_lightningDelete;
    }],

    ["An approaching storm", {
        private _values = ["storm_fx_lightning_Approaching"] call storm_fx_lightning_fnc_getValues;
        private _fnc_area = { [_this get "distancemin", _this get "distancemax", _this get "spread"] };
        ["far and narrow at the start", ([_values, 0] call storm_fx_lightning_fnc_getArea) call _fnc_area, [3000, 8000, 60]] call autotest_fnc_checkEqual;
        ["halfway in between", ([_values, 0.5] call storm_fx_lightning_fnc_getArea) call _fnc_area, [1525, 4300, 210]] call autotest_fnc_checkEqual;
        ["near and all around at the peak", ([_values, 1] call storm_fx_lightning_fnc_getArea) call _fnc_area, [50, 600, 360]] call autotest_fnc_checkEqual;
        private _fixed = ["storm_fx_lightning_NonLethal"] call storm_fx_lightning_fnc_getValues;
        ["without start values nothing moves", ([_fixed, 0] call storm_fx_lightning_fnc_getArea) call _fnc_area, [50, 600, 360]] call autotest_fnc_checkEqual;

        // 60 degrees around east. The place of a strike far away hardly moves to a tall object
        private _start = [_values, 0] call storm_fx_lightning_fnc_getArea;
        private _origin = getPosASL player;
        private _headings = [];
        for "_i" from 1 to 50 do {
            private _position = [_start, player, [player], 90] call storm_fx_lightning_fnc_getPosition;
            if ( _position isNotEqualTo [] ) then { _headings pushBack (_origin getDir _position) };
        };
        ["found places", count _headings > 45, count _headings] call autotest_fnc_check;
        ["all from the east", _headings select { abs (((_x - 90 + 540) mod 360) - 180) > 31 }, []] call autotest_fnc_checkEqual;
        ["spread over the area", selectMin _headings < 75 && { selectMax _headings > 105 }, [selectMin _headings, selectMax _headings]] call autotest_fnc_check;

        // [side, scale] after transitions [from, to]. Side 1: where the storm comes from, -1: it has passed over the players.
        // Scale: the intensity at which the strikes are closest
        private _fnc_side = {
            params ["_slot", "_steps"];
            { ([_slot, "storm_fx_lightning_Approaching"] + _x) call storm_fx_lightning_fnc_apply } forEach _steps;
            private _data = storm_fx_lightning_slots get _slot;
            storm_fx_lightning_slots deleteAt _slot;
            [_data select 3, _data select 4]
        };
        ["grows: comes from its side", ["autotest_a", [[0, 1]]] call _fnc_side, [1, 1]] call autotest_fnc_checkEqual;
        ["falls after the peak: has passed", ["autotest_b", [[0, 1], [1, 0]]] call _fnc_side, [-1, 1]] call autotest_fnc_checkEqual;
        ["falls before the peak: moves back", ["autotest_c", [[0, 1], [0.4, 0]]] call _fnc_side, [1, 1]] call autotest_fnc_checkEqual;
        ["a peak below 1 counts too", ["autotest_d", [[0, 0.3], [0.3, 0.3], [0.3, 0]]] call _fnc_side, [-1, 0.3]] call autotest_fnc_checkEqual;
        ["grows again: comes from its side", ["autotest_e", [[0, 1], [1, 0.5], [0.5, 1]]] call _fnc_side, [1, 1]] call autotest_fnc_checkEqual;
        ["a lower target while growing: comes just as close", ["autotest_f", [[0, 1], [0.3, 0.5]]] call _fnc_side, [1, 0.5]] call autotest_fnc_checkEqual;
        ["a weaker storm after a stronger one: has passed, stays further away", ["autotest_g", [[0, 1], [1, 0.3]]] call _fnc_side, [-1, 1]] call autotest_fnc_checkEqual;
        ["held on the way: that is its peak", ["autotest_h", [[0, 1], [0.5, 0.5], [0.5, 0]]] call _fnc_side, [-1, 1]] call autotest_fnc_checkEqual;
        ["there from the start: falls after its peak", ["autotest_k", [[1, 1], [1, 0]]] call _fnc_side, [-1, 1]] call autotest_fnc_checkEqual;

        // Approaching and Lethal_Rare of one storm come from the same side in calm weather
        ["autotest_i", "storm_fx_lightning_Approaching", 0, 1] call storm_fx_lightning_fnc_apply;
        ["autotest_j", "storm_fx_lightning_Lethal_Rare", 0, 1] call storm_fx_lightning_fnc_apply;
        ["one calm direction for all slots", (storm_fx_lightning_slots get "autotest_i") select 5, (storm_fx_lightning_slots get "autotest_j") select 5] call autotest_fnc_checkEqual;
        { storm_fx_lightning_slots deleteAt _x } forEach ["autotest_i", "autotest_j"];
        if ( count storm_fx_lightning_slots isEqualTo 0 ) then { storm_fx_lightning_slots = nil };

        // the direction: [values of the moment, side, calm direction, wind where it blows to]
        private _east = +_start;
        _east set ["directionmode", 2];
        _east set ["direction", 200];
        private _around = +_start;
        _around set ["directionmode", 0];
        {
            _x params ["_what", "_arguments", "_expected"];
            [_what, round (_arguments call storm_fx_lightning_fnc_getHeading), _expected] call autotest_fnc_checkEqual;
        } forEach [
            ["with the wind: from where it comes", [_start, 1, 0, [-3, 0, 0]], 90],
            ["with the wind, passed: the other side", [_start, -1, 0, [-3, 0, 0]], 270],
            ["no wind: the calm direction", [_start, 1, 45, [0.5, 0, 0]], 45],
            ["a fixed direction ignores the wind", [_east, 1, 0, [-3, 0, 0]], 200],
            ["a fixed direction, passed", [_east, -1, 0, [-3, 0, 0]], 20],
            ["all around: none", [_around, 1, 0, [-3, 0, 0]], -1],
            ["360 degrees wide: none", [[_values, 1] call storm_fx_lightning_fnc_getArea, 1, 0, [-3, 0, 0]], -1]
        ];
    }],

    ["A Zeus isn't spared", {
        // AI units, never the player. Who can be a target is tested in the suite "placement"
        private _zeus     = [[0, 8, 0]]  call autotest_helper_fnc_lightningUnit;
        private _immortal = [[0, -8, 0]] call autotest_helper_fnc_lightningUnit;
        _immortal allowDamage false;
        _zeus setVariable ["bis_fnc_moduleRemoteControl_owner", player];
        private _curator = (createGroup [sideLogic, true]) createUnit ["ModuleCurator_F", [0, 0, 0], [], 0, "NONE"];
        _zeus assignCurator _curator;
        // the wiki only speaks of players: the log says if the unit has the rights, or is only controlled by a Zeus
        private _hasRights = [{ !isNull getAssignedCuratorLogic _this }, 5, _zeus] call autotest_fnc_waitFor;
        [format ["the unit has Zeus rights of its own: %1", _hasRights]] call autotest_fnc_log;
        uiSleep 2;
        private _before = [_immortal] call autotest_helper_fnc_lightningState;

        call autotest_helper_fnc_lightningRecord;
        [AGLToASL SITE, ["storm_fx_lightning_Lethal"] call storm_fx_lightning_fnc_getValues] call storm_fx_lightning_fnc_damageArea;
        uiSleep 2;

        private _medical = !isNil "ace_medical_fnc_addDamageToUnit";
        private _state = [_zeus] call autotest_helper_fnc_lightningState;
        private _wounds = [_state select 1, _state select 3] select _medical;
        // 8 m away: damage 2 * 0.2, with ACE also its factor and 10 % by chance
        ["the unit of the Zeus is injured", _wounds > 0.3 && { _wounds < 0.65 }, _state] call autotest_fnc_check;
        ["by one damage event", [_zeus] call autotest_helper_fnc_lightningHits, 1] call autotest_fnc_checkEqual;
        ["allowDamage false protects", [_immortal] call autotest_helper_fnc_lightningState, _before] call autotest_fnc_checkEqual;

        // the other suites need a game without a Zeus
        unassignCurator _curator;
        deleteVehicle _curator;
        call autotest_helper_fnc_lightningDelete;
        ["the Zeus is gone", [{ allCurators isEqualTo [] }, 10] call autotest_fnc_waitFor] call autotest_fnc_check;
    }],

    ["Tall objects draw the strike", {
        private _tower = ["Land_TTowerBig_2_F", [0, 0, 0]] call autotest_helper_fnc_lightningObject;
        uiSleep 0.5;
        private _place = SITE vectorAdd [30, 0, 0];

        private _point = [_place, 50] call storm_fx_lightning_fnc_getStrikePoint;
        ["within the radius: at the mast", _point distance2D _tower < 1, _point] call autotest_fnc_check;
        private _height = (_point select 2) - getTerrainHeightASL _point;
        ["at its top", _height > 20 && { _height < 100 }, _height] call autotest_fnc_check;

        {
            _x params ["_name", "_radius"];
            _point = [_place, _radius] call storm_fx_lightning_fnc_getStrikePoint;
            [_name + ": stays at its place", _point distance2D _place < 0.1, _point] call autotest_fnc_check;
            [_name + ": on the ground", abs ((_point select 2) - getTerrainHeightASL _point) < 0.2, _point] call autotest_fnc_check;
        } forEach [["out of the radius", 10], ["attraction 0", 0]];

        call autotest_helper_fnc_lightningDelete;
    }],

    ["What a strike shows", {
        call autotest_helper_fnc_checkNoLightning;
        call autotest_helper_fnc_lightningRecord;

        // the thunder needs two seconds
        private _position = (getPosASL player) vectorAdd [686, 0, 0];
        _position set [2, getTerrainHeightASL _position];
        private _start = CBA_missionTime;
        // what reacts to a bang gets it from core, see "Events" in DESIGN.md
        autotest_noises = [];
        private _noise = ["storm_core_noise", { autotest_noises pushBack _this }] call CBA_fnc_addEventHandler;
        [_position] call storm_fx_lightning_fnc_strike;
        ["whoever listens for a bang gets one, with the place of the strike", autotest_noises, [[_position, "lightning"]]] call autotest_fnc_checkEqual;
        [_position, "autotest_unknown"] call storm_fx_lightning_fnc_strike;
        ["none for a strike that was rejected", count autotest_noises, 1] call autotest_fnc_checkEqual;
        ["storm_core_noise", _noise] call CBA_fnc_removeEventHandler;
        autotest_noises = nil;

        ["a light", [{ allMissionObjects "#lightpoint" isNotEqualTo [] }, 1] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["a bolt", [{ call autotest_helper_fnc_lightningBolts isNotEqualTo [] }, 2] call autotest_fnc_waitFor] call autotest_fnc_check;
        private _bolt = (call autotest_helper_fnc_lightningBolts) param [0, objNull];
        uiSleep 0.1;
        // the foot of the bolt is far beside the middle of the model, these are vertices of the models
        private _foot = _bolt modelToWorldWorld ([[34.23, 10.56, -122.24], [-38.13, -9.68, -125.53]] select (typeOf _bolt == "Lightning2_F"));
        ["the bolt touches the ground at the strike", _foot vectorDistance _position < 1, [typeOf _bolt, _foot, _position]] call autotest_fnc_check;
        ["one strike", count autotest_strikes, 1] call autotest_fnc_checkEqual;
        // only the sound at the strike: the game has others of its own in the world
        private _fnc_thunder = { params ["_at"]; allMissionObjects "#soundonvehicle" select { _x distance _at < 50 } };
        ["no thunder yet", [_position] call _fnc_thunder, []] call autotest_fnc_checkEqual;

        ["thunder", [{ ([_this select 1] call (_this select 0)) isNotEqualTo [] }, 5, [_fnc_thunder, _position]] call autotest_fnc_waitFor] call autotest_fnc_check;
        private _delay = CBA_missionTime - _start;
        ["after about 2 seconds", _delay > 1.8 && { _delay < 2.8 }, _delay] call autotest_fnc_check;
        ["the bolt is gone by then", isNull _bolt] call autotest_fnc_check;

        // 686 m: a thunder of the middle pool, at most 36 s long. It ends before the timeout of its helper
        private _heard = CBA_missionTime;
        waitUntil { uiSleep 0.25; ([_position] call _fnc_thunder) isEqualTo [] || { CBA_missionTime - _heard > 60 } };
        ["the thunder ends by itself", ([_position] call _fnc_thunder) isEqualTo [], [(autotest_strikes select 0) select 2, (CBA_missionTime - _heard) toFixed 1]] call autotest_fnc_check;

        call autotest_helper_fnc_checkNoLightning;
    }, 300],

    ["A strike lights up the fog", {
        {
            _x params ["_name", "_arguments", "_expected"];
            private _got = _arguments call storm_fx_lightning_fnc_getFogFlash;
            [_name, abs (_got - _expected) < 0.01, _got] call autotest_fnc_check;
        } forEach [
            ["clear sight",                    [100, 20, [0, 0, 0]],            0],
            ["dense fog, close",               [100, 20, [0.7, 0, 0]],          1],
            ["dense fog, halfway",             [1600, 20, [0.7, 0, 0]],         0.5],
            ["dense fog, far away",            [3500, 20, [0.7, 0, 0]],         0],
            ["light fog",                      [100, 20, [0.35, 0, 0]],         0.5],
            ["high above the fog",             [100, 500, [0.7, 0.0157, 20]],   0],
            ["at the base of the fog",         [100, 20, [0.7, 0.0157, 20]],    1]
        ];

        ["condition: no flash", isNil "storm_fx_lightning_fogFlash"] call autotest_fnc_check;
        [0.01] call storm_fx_lightning_fnc_flashFog;
        ["too weak: nothing is created", isNil "storm_fx_lightning_fogFlash"] call autotest_fnc_check;
        [1] call storm_fx_lightning_fnc_flashFog;
        private _handle = missionNamespace getVariable ["storm_fx_lightning_fogFlash", -1];
        ["the flash is there", _handle >= 0, _handle] call autotest_fnc_check;
        [1] call storm_fx_lightning_fnc_flashFog;
        ["a second one adds nothing", missionNamespace getVariable ["storm_fx_lightning_fogFlash", -1], _handle] call autotest_fnc_checkEqual;
        ["it ends", [{ isNil "storm_fx_lightning_fogFlash" }, 3] call autotest_fnc_waitFor] call autotest_fnc_check;
    }, 15],

    ["NonLethal harms nothing", {
        call autotest_helper_fnc_lightningRecord;
        private _objects = [
            [[0, 0, 0]] call autotest_helper_fnc_lightningUnit,
            ["C_Offroad_01_F", [5, 0, 0]] call autotest_helper_fnc_lightningObject,
            ["Land_i_House_Small_01_V1_F", [20, 0, 0]] call autotest_helper_fnc_lightningObject,
            ["DemoCharge_Remote_Ammo", [1, 0, 0]] call autotest_helper_fnc_lightningObject,
            ["ATMine_Range_Ammo", [0, 4, 0]] call autotest_helper_fnc_lightningObject,
            ["APERSMine_Range_Ammo", [-4, 0, 0]] call autotest_helper_fnc_lightningObject
        ];
        uiSleep 2;
        private _before = _objects apply { [_x] call autotest_helper_fnc_lightningState };
        ["all objects are there", _objects findIf { isNull _x }, -1] call autotest_fnc_checkEqual;

        for "_i" from 1 to 5 do {
            [AGLToASL SITE] call storm_fx_lightning_fnc_strike;
            uiSleep 0.5;
        };
        uiSleep 2;
        ["five strikes", count autotest_strikes, 5] call autotest_fnc_checkEqual;
        ["no damage was sent", autotest_damages, []] call autotest_fnc_checkEqual;

        // a thunder near, in the middle and far away per strike
        ["three thunders per strike", autotest_strikes select { count (_x select 2) != 3 }, []] call autotest_fnc_checkEqual;
        private _pitches = autotest_strikes apply { _x select 3 };
        ["the pitch is in its range", _pitches select { !(_x isEqualType 0) || { _x < 0.85 } || { _x > 1.1 } }, []] call autotest_fnc_checkEqual;
        ["every strike sets the grass on fire", autotest_strikes select { (_x select 4 select 0) isNotEqualTo FIRE_GROUND }, []] call autotest_fnc_checkEqual;
        {
            [format ["%1 is unharmed", typeOf _x], [_x] call autotest_helper_fnc_lightningState, _before select _forEachIndex] call autotest_fnc_checkEqual;
        } forEach _objects;
        ["explosives are still there", _objects findIf { isNull _x }, -1] call autotest_fnc_checkEqual;
        ["no crater", allMissionObjects "#crater", []] call autotest_fnc_checkEqual;

        call autotest_helper_fnc_lightningDelete;
    }, 40],

    ["What burns after a strike", {
        call autotest_helper_fnc_checkNoLightning;

        // what the server decides. Rain takes away up to 70 % of the time
        private _ground = AGLToASL SITE;
        private _full = 45 * (1 - 0.7 * rain);
        private _tree = nearestTerrainObjects [SITE, ["TREE"], 2000] param [0, objNull];
        private _road = SITE nearRoads 2000 param [0, objNull];
        private _sea = [[0, 0], [-500, -500], [worldSize, 0], [0, worldSize]] select { surfaceIsWater _x } param [0, [0, 0]];
        ["condition: a tree, a road and the sea", !isNull _tree && { !isNull _road } && { surfaceIsWater _sea }, [_tree, _road, _sea]] call autotest_fnc_check;
        private _fnc_above = {
            params ["_object", "_height"];
            private _position = getPosASL _object;
            _position set [2, (getTerrainHeightASL _position) + _height];
            _position
        };
        {
            _x params ["_name", "_arguments", "_kind"];
            (_arguments call storm_fx_lightning_fnc_getFire) params ["_gotKind", "_seconds"];
            [_name, _gotKind, _kind] call autotest_fnc_checkEqual;
            [_name + ": seconds", abs (_seconds - ([_full, 0] select (_kind isEqualTo FIRE_NONE))) < 0.5, _seconds] call autotest_fnc_check;
        } forEach [
            ["in the grass",             [_ground, 45],                           FIRE_GROUND],
            ["the crown of a tree",      [[_tree, 4] call _fnc_above, 45],        FIRE_TREE],
            ["a mast without a tree",    [_ground vectorAdd [0, 0, 20], 45],      FIRE_NONE],
            ["a road",                   [[_road, 0] call _fnc_above, 45],        FIRE_NONE],
            ["the sea",                  [_sea + [0], 45],                        FIRE_NONE],
            ["a preset without fire",    [_ground, 0],                            FIRE_NONE]
        ];

        // what a player sees: 3.6 s of flames, the rest after 6 s
        private _near = AGLToASL (player getPos [30, 0]);
        private _fnc_fires = { missionNamespace getVariable ["storm_fx_lightning_fires", []] };
        [_near, FIRE_GROUND, 6] call storm_fx_lightning_fnc_burn;
        private _fires = call _fnc_fires;
        ["one fire", count _fires, 1] call autotest_fnc_checkEqual;
        private _sources = +((_fires param [0, [objNull, []]]) select 1);
        ["embers, smoke and flames", { !isNull _x } count _sources, 3] call autotest_fnc_checkEqual;
        ["they are at the strike", _sources findIf { (getPosASL _x) distance _near > 0.5 }, -1] call autotest_fnc_checkEqual;
        ["with a light", !isNull (_fires select 0 select 0)] call autotest_fnc_check;
        uiSleep 4.5;
        ["the flames go out first", _sources apply { isNull _x }, [false, false, true]] call autotest_fnc_checkEqual;
        ["then all of it", [{ isNil "storm_fx_lightning_fires" }, 4] call autotest_fnc_waitFor] call autotest_fnc_check;
        // deleted objects are still listed until the end of the frame
        [{ (allMissionObjects "#particlesource" + allMissionObjects "#lightpoint") isEqualTo [] }, 1] call autotest_fnc_waitFor;
        ["no source and no light left", allMissionObjects "#particlesource" + allMissionObjects "#lightpoint", []] call autotest_fnc_checkEqual;

        [_near, FIRE_TREE, 30] call storm_fx_lightning_fnc_burn;
        ["a tree has no flames", count ((call _fnc_fires) param [0, [objNull, []]] select 1), 2] call autotest_fnc_checkEqual;
        call autotest_helper_fnc_lightningPutOut;
        ["out", call _fnc_fires, []] call autotest_fnc_checkEqual;

        [_near vectorAdd [3000, 0, 0], FIRE_GROUND, 30] call storm_fx_lightning_fnc_burn;
        ["too far away to see it", call _fnc_fires, []] call autotest_fnc_checkEqual;

        for "_i" from 1 to 14 do { [_near vectorAdd [_i, 0, 0], FIRE_GROUND, 30] call storm_fx_lightning_fnc_burn };
        ["never more than 12", count (call _fnc_fires), 12] call autotest_fnc_checkEqual;
        ["the oldest ones are gone", ((call _fnc_fires) apply { round ((getPosASL (_x select 1 select 0) select 0) - (_near select 0)) }), [3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14]] call autotest_fnc_checkEqual;
        call autotest_helper_fnc_checkNoLightning;
    }, 300],

    ["Lethal harms once", {
        private _medical = !isNil "ace_medical_fnc_addDamageToUnit";
        [["ACE medical is not loaded", "with ACE medical"] select _medical] call autotest_fnc_log;

        private _hit      = [[0, 0, 0]]   call autotest_helper_fnc_lightningUnit;
        private _near     = [[0, 8, 0]]   call autotest_helper_fnc_lightningUnit;
        private _far      = [[0, 15, 0]]  call autotest_helper_fnc_lightningUnit;
        private _immortal = [[-2, 0, 0]]  call autotest_helper_fnc_lightningUnit;
        private _hidden   = [[0, -2, 0]]  call autotest_helper_fnc_lightningUnit;
        private _driver   = [[10, 10, 0]] call autotest_helper_fnc_lightningUnit;
        _immortal allowDamage false;
        _hidden hideObjectGlobal true;

        private _car = ["C_Offroad_01_F", [5, 0, 0]] call autotest_helper_fnc_lightningObject;
        _driver moveInDriver _car;
        private _untouched = [
            ["Land_i_House_Small_01_V1_F", [20, 0, 0]] call autotest_helper_fnc_lightningObject,
            ["DemoCharge_Remote_Ammo", [1, 0, 0]] call autotest_helper_fnc_lightningObject
        ];
        // a mission keeps it for later
        private _parked = ["C_Offroad_01_F", [-6, 0, 0]] call autotest_helper_fnc_lightningObject;
        _parked hideObjectGlobal true;
        uiSleep 3;
        ["the driver is in the car", vehicle _driver isEqualTo _car] call autotest_fnc_check;
        _untouched append [_far, _immortal, _hidden, _driver, _parked];
        private _before = _untouched apply { [_x] call autotest_helper_fnc_lightningState };
        private _carBefore = selectMax (([_car] call autotest_helper_fnc_lightningState) select 2);

        call autotest_helper_fnc_lightningRecord;
        [AGLToASL SITE, "storm_fx_lightning_Lethal"] call storm_fx_lightning_fnc_strike;

        ["the unit at the strike dies", [{ !alive _this }, 10, _hit] call autotest_fnc_waitFor, [_hit] call autotest_helper_fnc_lightningState] call autotest_fnc_check;
        uiSleep 2;

        // 8 m away: damage 2 * 0.2, with ACE also its factor and 10 % by chance
        private _state = [_near] call autotest_helper_fnc_lightningState;
        private _wounds = [_state select 1, _state select 3] select _medical;
        ["the unit 8 m away lives", _state select 0] call autotest_fnc_check;
        ["it is injured, and only once", _wounds > 0.3 && { _wounds < 0.65 }, _state] call autotest_fnc_check;

        private _carState = [_car] call autotest_helper_fnc_lightningState;
        ["the car is damaged, but not destroyed", (_carState select 0) && { selectMax (_carState select 2) > _carBefore + 0.1 }, _carState] call autotest_fnc_check;

        ["one damage event each", [_hit, _near, _car] apply { [_x] call autotest_helper_fnc_lightningHits }, [1, 1, 1]] call autotest_fnc_checkEqual;
        {
            [format ["%1 is unharmed", ["house", "explosive", "unit 15 m away", "invulnerable unit", "hidden unit", "driver", "hidden car"] select _forEachIndex],
                [_x] call autotest_helper_fnc_lightningState, _before select _forEachIndex] call autotest_fnc_checkEqual;
        } forEach _untouched;

        // a single object, directly
        [_car, 1] call storm_fx_lightning_fnc_damageObject;
        ["damage 1 destroys a car", !alive _car] call autotest_fnc_check;

        call autotest_helper_fnc_lightningDelete;
    }, 60],

    ["Below a treetop and in a house", {
        // the strike is 20 m up: what counts is the distance from the line down to the ground
        private _below = [[0, 8, 0]] call autotest_helper_fnc_lightningUnit;
        private _house = ["Land_i_House_Small_01_V1_F", [60, 0, 0]] call autotest_helper_fnc_lightningObject;
        private _inside = [[60, 0, 0]] call autotest_helper_fnc_lightningUnit;
        _inside setPosATL (_house buildingPos 0);
        uiSleep 2;
        private _before = [_inside] call autotest_helper_fnc_lightningState;
        call autotest_helper_fnc_lightningRecord;

        [(AGLToASL SITE) vectorAdd [0, 0, 20], "storm_fx_lightning_Lethal"] call storm_fx_lightning_fnc_strike;
        uiSleep 1;
        ["the unit on the ground is hit", [_below] call autotest_helper_fnc_lightningHits, 1] call autotest_fnc_checkEqual;

        private _roof = getPosASL _inside vectorAdd [0, 0, 5];
        ["condition: the game says the unit is inside", insideBuilding _inside > 0.5, insideBuilding _inside] call autotest_fnc_check;
        [_roof, "storm_fx_lightning_Lethal"] call storm_fx_lightning_fnc_strike;
        uiSleep 2;
        ["the damage is sent to the unit inside", [_inside] call autotest_helper_fnc_lightningHits, 1] call autotest_fnc_checkEqual;
        ["but the house protects it", [_inside] call autotest_helper_fnc_lightningState, _before] call autotest_fnc_checkEqual;

        call autotest_helper_fnc_lightningDelete;
    }],

    ["A storm with strikes", {
        call autotest_helper_fnc_checkNoLightning;
        call autotest_helper_fnc_lightningRecord;

        ["lightning_Fast", 0, 1] call storm_core_fnc_request;
        uiSleep 11;
        private _strikes = +autotest_strikes;
        ["about one strike per second", count _strikes >= 7 && { count _strikes <= 12 }, count _strikes] call autotest_fnc_check;
        private _distances = _strikes apply { player distance2D (_x select 0) };
        ["at the distances of the preset", _distances findIf { _x < 199 || { _x > 301 } } isEqualTo -1, _distances] call autotest_fnc_check;
        ["not all at the same place", count (_strikes arrayIntersect _strikes) isEqualTo count _strikes] call autotest_fnc_check;

        // one slot and one group of players: each pool never plays the same thunder twice in a row
        private _repeats = [];
        for "_i" from 1 to (count _strikes - 1) do {
            private _before = (_strikes select (_i - 1)) select 2;
            { if ( _x isEqualTo (_before select _forEachIndex) ) then { _repeats pushBack [_i, _forEachIndex] } } forEach ((_strikes select _i) select 2);
        };
        ["no thunder twice in a row", _repeats, []] call autotest_fnc_checkEqual;

        [0] call storm_core_fnc_stop;
        [] call autotest_helper_fnc_checkClean;
        private _count = count autotest_strikes;
        uiSleep 5;
        ["no strike after the storm", count autotest_strikes, _count] call autotest_fnc_checkEqual;
        call autotest_helper_fnc_checkNoLightning;
    }, 300],

    ["Modules", {
        call autotest_helper_fnc_lightningRecord;
        private _fnc_module = {
            params ["_class", ["_offset", [0, 0, 0]]];
            private _module = objNull;
            isNil {
                _module = createGroup sideLogic createUnit [_class, [0, 0, 0], [], 0, "CAN_COLLIDE"];
                _module setVariable ["BIS_fnc_initModules_disableAutoActivation", true];
                _module setPosATL (SITE vectorAdd _offset);
            };
            autotest_lightningObjects pushBack _module;
            _module
        };

        ["both are strikes", ["storm_fx_lightning_Module_Harmless", "storm_fx_lightning_Module_Lethal"] apply { (([getText (configFile >> "CfgVehicles" >> _x >> "storm_fx_lightning_preset")] call storm_fx_lightning_fnc_getValues) get "damage") > 0 }, [false, true]] call autotest_fnc_checkEqual;

        private _zeus = ["storm_fx_lightning_Module_Harmless"] call _fnc_module;
        [_zeus, [], true] call storm_fx_lightning_fnc_moduleStrike;
        ["Zeus: one strike", count autotest_strikes, 1] call autotest_fnc_checkEqual;
        ["at the module", (autotest_strikes select 0 select 0) distance2D SITE < 0.5, autotest_strikes select 0 select 0] call autotest_fnc_check;
        ["the module is gone", [{ isNull _this }, 2, _zeus] call autotest_fnc_waitFor] call autotest_fnc_check;

        autotest_strikes = [];
        private _eden = ["storm_fx_lightning_Module"] call _fnc_module;
        { _eden setVariable _x } forEach [["Preset", "storm_fx_lightning_NonLethal"], ["Count", 3], ["Radius", 50], ["Pause", 1]];
        [_eden, [], false] call storm_fx_lightning_fnc_moduleStrike;
        ["Eden: not without its trigger", autotest_strikes, []] call autotest_fnc_checkEqual;
        [_eden, [], true] call storm_fx_lightning_fnc_moduleStrike;
        [_eden, [], true] call storm_fx_lightning_fnc_moduleStrike;
        uiSleep 6;
        ["Eden: three strikes, also if the trigger fires twice", count autotest_strikes, 3] call autotest_fnc_checkEqual;
        ["within the radius", autotest_strikes findIf { (_x select 0) distance2D SITE > 51 }, -1] call autotest_fnc_checkEqual;
        ["the module stays", !isNull _eden] call autotest_fnc_check;

        autotest_strikes = [];
        _eden setVariable ["Count", 0];
        [_eden, [], true] call storm_fx_lightning_fnc_moduleStrike;
        ["without an end", [{ count autotest_strikes > 3 }, 12] call autotest_fnc_waitFor, count autotest_strikes] call autotest_fnc_check;
        deleteVehicle _eden;
        uiSleep 0.5;
        private _count = count autotest_strikes;
        uiSleep 3;
        ["until the module is deleted", count autotest_strikes, _count] call autotest_fnc_checkEqual;

        // the module of the game
        ["our function is behind it", getText (configFile >> "CfgVehicles" >> "ModuleLightning_F" >> "function"), "storm_fx_lightning_fnc_moduleVanilla"] call autotest_fnc_checkEqual;
        ["the original is the default", storm_fx_lightning_set_vanilla, ""] call autotest_fnc_checkEqual;
        private _vanilla = ["ModuleLightning_F", [0, 300, 0]] call _fnc_module;
        autotest_strikes = [];
        [_vanilla, [], true] call storm_fx_lightning_fnc_moduleVanilla;
        ["original: the bolt of the game", [{ call autotest_helper_fnc_lightningBolts isNotEqualTo [] }, 3] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["and none of ours", autotest_strikes, []] call autotest_fnc_checkEqual;
        [{ call autotest_helper_fnc_lightningBolts isEqualTo [] }, 10] call autotest_fnc_waitFor;
        storm_fx_lightning_set_vanilla = "storm_fx_lightning_NonLethal";
        [_vanilla, [], true] call storm_fx_lightning_fnc_moduleVanilla;
        ["with the setting: one of ours", count autotest_strikes, 1] call autotest_fnc_checkEqual;
        ["a module of the mission stays", !isNull _vanilla] call autotest_fnc_check;
        storm_fx_lightning_set_vanilla = "";

        { deleteVehicle _x } forEach allMissionObjects "#crater" + allMissionObjects "#craterOnVehicle";
        call autotest_helper_fnc_lightningDelete;
        call autotest_helper_fnc_checkNoLightning;
    }, 240],

    ["Two presets and another storm", {
        // lethal strikes come down around the player, and nothing keeps them away
        player allowDamage false;
        ["lightning_Both", 0, 0.5] call storm_core_fnc_request;
        uiSleep 1.5;
        private _slots = keys (missionNamespace getVariable ["storm_fx_lightning_slots", createHashMap]);
        _slots sort true;
        ["two slots", _slots, ["lightning_storm_fx_lightning_Lethal", "lightning_storm_fx_lightning_NonLethal"]] call autotest_fnc_checkEqual;

        ["lightning_Fast", 2, 0.5] call storm_core_fnc_request;
        uiSleep 4;
        ["only the new one afterwards", keys (missionNamespace getVariable ["storm_fx_lightning_slots", createHashMap]), ["lightning_autotest_lightning_fast"]] call autotest_fnc_checkEqual;

        [0] call storm_core_fnc_stop;
        [] call autotest_helper_fnc_checkClean;
        player allowDamage true;
        call autotest_helper_fnc_checkNoLightning;

        ["storm_fx_lightning_show",   autotest_lightningHandlers select 0] call CBA_fnc_removeEventHandler;
        ["storm_fx_lightning_damage", autotest_lightningHandlers select 1] call CBA_fnc_removeEventHandler;
        autotest_lightningHandlers = nil;
        storm_core_classCache = nil;
    }, 300]
]
