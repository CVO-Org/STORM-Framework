/*
* Author: Zorn
* The effect "debris": how often and where objects come down, what stops them, what an object shows, what it harms, the limit of
* live objects and the cleanup. What it looks and sounds like is nothing a test can tell.
*
* Notes:
* - The objects that harm something are at SITE, far from the player and the units of the mission.
* - "How many at once" also writes the frame rate with many objects to the log. It is only measured, never a reason to fail.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["debris"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

#define SITE (missionNamespace getVariable ["autotest_site", [3000, 3000, 0]])

// OBJECT_LIMIT in fn_show.sqf
#define OBJECT_LIMIT 40

// starts to record the events of the effect: objects, and the damage that arrives on this machine
autotest_helper_fnc_debrisRecord = {
    autotest_flights = [];
    autotest_debrisDamages = [];
    if ( !isNil "autotest_debrisHandlers" ) exitWith {};
    autotest_debrisHandlers = [
        ["storm_fx_debris_show",   { autotest_flights pushBack (_this select 0) }] call CBA_fnc_addEventHandler,
        ["storm_fx_debris_damage", { autotest_debrisDamages pushBack _this }] call CBA_fnc_addEventHandler
    ];
};

// damage events for an object
autotest_helper_fnc_debrisHits = {
    params ["_object"];
    { (_x select 0) isEqualTo _object } count autotest_debrisDamages
};

// everything that can tell that an object was harmed. The sum of the wounds comes from ACE medical
autotest_helper_fnc_debrisState = {
    params ["_object"];
    private _wounds = 0;
    { _wounds = _wounds + _x } forEach (_object getVariable ["ace_medical_bodyPartDamage", []]);
    [alive _object, damage _object, (getAllHitPointsDamage _object) param [2, []], _wounds]
};

autotest_helper_fnc_debrisUnit = {
    params ["_offset"];
    private _unit = createGroup civilian createUnit ["C_man_1", SITE, [], 0, "CAN_COLLIDE"];
    _unit disableAI "all";
    _unit setPosATL (SITE vectorAdd _offset);
    autotest_debrisObjects pushBack _unit;
    _unit
};

autotest_helper_fnc_debrisObject = {
    params ["_class", "_offset"];
    private _object = createVehicle [_class, SITE vectorAdd _offset, [], 0, "CAN_COLLIDE"];
    autotest_debrisObjects pushBack _object;
    _object
};

autotest_helper_fnc_debrisDelete = {
    { deleteVehicle _x } forEach autotest_debrisObjects;
    autotest_debrisObjects = [];
};

// the objects of the effect in the world, no matter if the effect still knows them
autotest_helper_fnc_debrisWorld = {
    allSimpleObjects [] select { _x getVariable ["storm_fx_debris_isDebris", false] }
};

autotest_helper_fnc_checkNoDebris = {
    params [["_timeout", 3]];
    ["no object left", [{ call autotest_helper_fnc_debrisWorld isEqualTo [] }, _timeout] call autotest_fnc_waitFor, count call autotest_helper_fnc_debrisWorld] call autotest_fnc_check;
    ["no light left", [{ allMissionObjects "#lightpoint" isEqualTo [] }, 3] call autotest_fnc_waitFor] call autotest_fnc_check;
    ["no particle source left", [{ allMissionObjects "#particlesource" isEqualTo [] }, 3] call autotest_fnc_waitFor] call autotest_fnc_check;
    private _fnc_left = {
        allVariables missionNamespace select {
            (_x select [0, 16]) == "storm_fx_debris_" && { !("_fnc_" in toLowerANSI _x) } && { !("_set_" in toLowerANSI _x) } && { !isNil { missionNamespace getVariable _x } }
        }
    };
    [{ call (_this select 0) isEqualTo [] }, 3, [_fnc_left]] call autotest_fnc_waitFor;
    ["no variables left", call _fnc_left, []] call autotest_fnc_checkEqual;
};

[
    ["Presets", {
        autotest_debrisObjects = [];
        call autotest_helper_fnc_debrisRecord;

        // storms of this suite
        storm_core_classCache = createHashMap;
        {
            _x params ["_name", "_presets"];
            storm_core_classCache set ["cfgstorms/" + toLowerANSI _name, createHashMapFromArray [
                ["classname", _name], ["scope", 2], ["displayname", ""],
                ["debris", _presets]
            ]];
        } forEach [
            ["debris_Both", ["storm_fx_debris_Rocks", "storm_fx_debris_Debris"]],
            ["debris_Fast", ["autotest_debris_fast"]],
            ["debris_Lethal", ["autotest_debris_lethal"]]
        ];

        // like classes in a mission that don't inherit from the base class: the other values are missing
        private _objects = (["storm_fx_debris_Rocks"] call storm_fx_debris_fnc_getValues) get "objects";
        {
            _x params ["_name", "_values"];
            storm_core_classCache set ["cfgstorm_effectpresets/" + _name, createHashMapFromArray ([
                ["classname", _name], ["scope", 2], ["effect", "debris"], ["slot", ""]
            ] + _values)];
        } forEach [
            // a shower with nearly every run of the loop
            ["autotest_debris_fast",   [["objects", _objects], ["intervalmin", 1], ["intervalmax", 1], ["number", 2], ["trail", ["storm_fx_debris_TrailSmoke"]], ["glow", 0.4]]],
            // too far away to be shown, for tests with hundreds of objects
            ["autotest_debris_far",    [["objects", _objects], ["intervalmin", 8], ["distancemin", 6000], ["distancemax", 6500]]],
            ["autotest_debris_late",   [["objects", _objects], ["intervalmin", 8], ["distancemin", 6000], ["distancemax", 6500], ["intensitystart", 0.8]]],
            // in the air for about 15 seconds
            ["autotest_debris_lethal", [["objects", _objects], ["intervalmin", 1], ["intervalmax", 1], ["speed", 10], ["damage", 2], ["damageradius", 500]]],
            ["autotest_debris_empty",  []]
        ];

        private _names = "getText (_x >> 'effect') == 'debris' && { getNumber (_x >> 'scope') == 2 }" configClasses (configFile >> "CfgStorm_EffectPresets");
        _names = _names apply { configName _x };
        _names sort true;
        ["all presets", _names, ["storm_fx_debris_Armageddon", "storm_fx_debris_Armageddon_Dangerous", "storm_fx_debris_Armageddon_Large", "storm_fx_debris_Armageddon_Large_Dangerous", "storm_fx_debris_Debris", "storm_fx_debris_Debris_Dangerous", "storm_fx_debris_Hailstones", "storm_fx_debris_Meteor_Large", "storm_fx_debris_Meteor_Large_Dangerous", "storm_fx_debris_Meteors", "storm_fx_debris_Meteors_Dangerous", "storm_fx_debris_Rocks", "storm_fx_debris_Rocks_Dangerous", "storm_fx_debris_Rocks_Large", "storm_fx_debris_SpaceDebris", "storm_fx_debris_SpaceDebris_Dangerous", "storm_fx_debris_SpaceDebris_Large", "storm_fx_debris_SpaceDebris_Large_Dangerous"]] call autotest_fnc_checkEqual;

        private _keys = ["intervalmin", "intervalmax", "number", "distancemin", "distancemax", "height", "flightdistance", "speed", "spin", "glow", "lifetime", "damage", "damagevehicle", "damagebuilding", "damageradius", "intensitystart", "burntime", "mark", "crater", "flash", "hearingdistance", "drag", "spread", "shake"];
        {
            private _name = _x;
            private _values = [_name] call storm_fx_debris_fnc_getValues;
            [_name + ": all values are numbers", _keys select { !((_values getOrDefault [_x, ""]) isEqualType 0) }, []] call autotest_fnc_checkEqual;
            [_name + ": a known direction", (_values get "direction") in ["ABOVE", "WIND"]] call autotest_fnc_check;

            private _missing = (_values get "trail") + (_values get "dust") + (_values get "begin") select { !isClass (configFile >> "CfgCloudlets" >> _x) };
            [_name + ": all particle classes exist", _missing, []] call autotest_fnc_checkEqual;

            private _files = [];
            { _files pushBack (_x select 0); _files append (_x select 1) } forEach (_values get "objects");
            [_name + ": all models and sounds exist", _files select { !fileExists _x }, []] call autotest_fnc_checkEqual;

            private _damage = [_values get "damage", _values get "damagevehicle"];
            switch ( true ) do {
                case ( "Dangerous" in _name ):  { [_name + " harms", selectMin _damage > 0, _damage] call autotest_fnc_check };
                case ( "Hailstones" in _name ): { [_name + " harms, but only units and not much", _damage, [0.12, 0]] call autotest_fnc_checkEqual };
                default                         { [_name + " has no damage", _damage, [0, 0]] call autotest_fnc_checkEqual };
            };
        } forEach _names;

        storm_core_classCache set ["cfgstorm_effectpresets/autotest_other", createHashMapFromArray [["classname", "autotest_other"], ["scope", 2], ["effect", "sound"]]];
        ["a preset of another effect is rejected", count (["autotest_other"] call storm_fx_debris_fnc_getValues), 0] call autotest_fnc_checkEqual;
        ["a preset without objects is rejected", count (["autotest_debris_empty"] call storm_fx_debris_fnc_getValues), 0] call autotest_fnc_checkEqual;

        // the sizes in the log help to choose models
        {
            {
                private _object = createSimpleObject [_x select 0, [0, 0, 100], true];
                private _box = 0 boundingBoxReal _object;
                [format ["size of %1: %2", _x select 0, (_box select 1) vectorDiff (_box select 0)]] call autotest_fnc_log;
                ["the model can be created", !isNull _object, _x select 0] call autotest_fnc_check;
                // it stays solid without collision, and could lift a unit
                ["no roadway LOD", allLODs _object select { "roadway" in toLowerANSI (_x select 1) }, []] call autotest_fnc_checkEqual;
                deleteVehicle _object;
            } forEach (([_x] call storm_fx_debris_fnc_getValues) get "objects");
        } forEach ["storm_fx_debris_Rocks", "storm_fx_debris_Debris", "storm_fx_debris_Hailstones", "storm_fx_debris_SpaceDebris", "storm_fx_debris_SpaceDebris_Large"];

        // only for the event, so not in the list above
        {
            private _values = ["CfgStorm_EffectPresets", _x] call storm_core_fnc_loadClass;
            private _missing = (_values get "trail") + (_values get "dust") select { !isClass (configFile >> "CfgCloudlets" >> _x) };
            [_x + ": all particle classes exist", _missing, []] call autotest_fnc_checkEqual;
            [_x + ": all models exist", (_values get "objects") select { !fileExists (_x select 0) }, []] call autotest_fnc_checkEqual;
            [_x + ": can't be used in a storm", _values get "scope", 0] call autotest_fnc_checkEqual;
        } forEach ["storm_fx_debris_SpaceDebris_Whole", "storm_fx_debris_SpaceDebris_Burning"];
    }],

    ["Interval and number follow the intensity", {
        private _values = ["storm_fx_debris_Rocks"] call storm_fx_debris_fnc_getValues;
        {
            _x params ["_intensity", "_expected"];
            private _got = [_values, _intensity] call storm_fx_debris_fnc_getInterval;
            [format ["intensity %1", _intensity], abs (_got - _expected) < 0.1, _got] call autotest_fnc_check;
        } forEach [ [0, 60], [0.5, 10.9], [1, 6] ];

        // 2000 seconds of a storm at once. The showers come by chance, so only roughly as many as expected
        private _fnc_count = {
            params ["_intensity", ["_preset", "autotest_debris_far"]];
            isNil {
                autotest_flights = [];
                ["autotest_slot", _preset] call storm_fx_debris_fnc_apply;
                for "_i" from 1 to 2000 do {
                    (storm_fx_debris_slots get "autotest_slot") set [1, CBA_missionTime - 1];
                    ["autotest_slot", _preset, _intensity] call storm_fx_debris_fnc_update;
                };
                ["autotest_slot"] call storm_fx_debris_fnc_remove;
            };
            count autotest_flights
        };
        // number 2: one object per shower at 0.1, two at 1
        {
            _x params ["_intensity", "_expected", ["_preset", "autotest_debris_far"]];
            private _got = [_intensity, _preset] call _fnc_count;
            [format ["%1: objects in 2000 s at intensity %2, about %3", _preset, _intensity, _expected], abs (_got - _expected) <= _expected * 0.4, _got] call autotest_fnc_check;
        } forEach [ [0, 0], [0.1, 55], [1, 500], [0.8, 0, "autotest_debris_late"], [0.82, 55, "autotest_debris_late"], [1, 500, "autotest_debris_late"] ];
    }],

    ["Flights", {
        private _units = [[0, 0, 0], [30, 0, 0]] apply { [_x] call autotest_helper_fnc_debrisUnit };
        private _center = _units select 0;
        {
            private _name = _x;
            private _values = [_name] call storm_fx_debris_fnc_getValues;
            private _min = _values get "distancemin";
            private _max = _values get "distancemax";

            private _flights = [];
            for "_i" from 1 to 100 do { _flights pushBack ([_values, _center, _units] call storm_fx_debris_fnc_findFlight) };
            _flights = _flights select { count _x > 0 };
            [_name + ": nearly always finds a flight", count _flights > 85, count _flights] call autotest_fnc_check;

            private _distances = _flights apply { _center distance2D (_x get "impact") };
            // something in the way can end a flight before its target
            private _short = [80, 400] select ("Meteors" in _name);  // they come in flat, so a hill can stop them far in front of it
            [_name + ": not much further than distanceMax", selectMax _distances <= _max + _short, selectMax _distances] call autotest_fnc_check;

            private _closest = 1e6;
            {
                private _flight = _x;
                for "_i" from 0 to 40 do {
                    private _point = [_flight, (_flight get "time") * _i / 40] call storm_fx_debris_fnc_getPoint;
                    { _closest = _closest min (_point vectorDistance getPosASL _x) } forEach _units;
                };
            } forEach _flights;
            // the effect only looks at some points of the way, so it can be a bit closer in between
            [_name + ": the whole way is away from both players", _closest > _min * 0.75, _closest] call autotest_fnc_check;

            private _ends = _flights select { ([_x, _x get "time"] call storm_fx_debris_fnc_getPoint) vectorDistance (_x get "impact") > 0.3 };
            [_name + ": the way ends at the impact", count _ends, 0] call autotest_fnc_checkEqual;
            // the ground, a roof or a rock is right below it
            private _floating = _flights select {
                private _rest = _x get "rest";
                !(_x get "water") && { ([_rest vectorAdd [0, 0, 0.3], _rest vectorDiff [0, 0, 0.3]] call storm_fx_debris_fnc_traceLine) isEqualTo [] }
            };
            [_name + ": none of them floats", _floating apply { [_x get "impact", _x get "rest", typeOf (_x get "building"), str (_x get "building")] }, []] call autotest_fnc_checkEqual;
            private _above = _flights select { !(_x get "water") && { (ASLToATL (_x get "rest")) select 2 > 0.5 } } apply { str (_x get "building") };
            [format ["%1: %2 of %3 lie on something above the ground: %4", _name, count _above, count _flights, _above]] call autotest_fnc_log;
        } forEach ["storm_fx_debris_Rocks", "storm_fx_debris_Debris", "storm_fx_debris_Meteors"];

        // from above and with the wind
        private _target = AGLToASL SITE;
        private _above = [["storm_fx_debris_Rocks"] call storm_fx_debris_fnc_getValues, _target] call storm_fx_debris_fnc_aimFlight;
        private _velocity = vectorNormalized (_above get "velocity");
        ["ABOVE: steeply down", (_velocity select 2) < -0.9, _velocity] call autotest_fnc_check;

        private _meteor = [["storm_fx_debris_Meteors"] call storm_fx_debris_fnc_getValues, _target] call storm_fx_debris_fnc_aimFlight;
        private _angle = acos -((vectorNormalized (_meteor get "velocity")) select 2);
        ["a meteor comes in flat", _angle > 69 && { _angle < 79 }, _angle] call autotest_fnc_check;
        private _startSpeed = vectorMagnitude (_meteor get "velocity");
        ["and fast", _startSpeed > 200, _startSpeed] call autotest_fnc_check;
        [_meteor] call storm_fx_debris_fnc_traceFlight;
        private _time = _meteor get "time";
        private _last = (([_meteor, _time] call storm_fx_debris_fnc_getPoint) vectorDiff ([_meteor, _time - 0.1] call storm_fx_debris_fnc_getPoint)) vectorMultiply 10;
        ["the air slows it down", vectorMagnitude _last < 0.6 * _startSpeed && { vectorMagnitude _last > 70 }, vectorMagnitude _last] call autotest_fnc_check;
        private _lastAngle = acos -((vectorNormalized _last) select 2);
        ["and it comes down more steeply", _lastAngle < _angle - 8, [_angle, _lastAngle]] call autotest_fnc_check;

        // where 20 flights come from, as the largest difference to the first one
        private _fnc_spread = {
            params ["_preset"];
            private _values = [_preset] call storm_fx_debris_fnc_getValues;
            private _directions = [];
            for "_i" from 1 to 20 do {
                ((([_values, _target] call storm_fx_debris_fnc_aimFlight)) get "velocity") params ["_x1", "_y1"];
                _directions pushBack (_x1 atan2 _y1);
            };
            selectMax (_directions apply { abs ([_x - (_directions select 0)] call CBA_fnc_simplifyAngle180) })
        };
        ["autotest_slot", "storm_fx_debris_Meteors"] call storm_fx_debris_fnc_apply;
        private _spread = ["storm_fx_debris_Meteors"] call _fnc_spread;
        ["all meteors of a storm come from the same direction", _spread < 0.1, _spread] call autotest_fnc_check;
        // the same way, only moved to another place: so two of them never cross
        private _meteors = ["storm_fx_debris_Meteors"] call storm_fx_debris_fnc_getValues;
        private _ways = [];
        for "_i" from 1 to 10 do { _ways pushBack ([_meteors, _target vectorAdd [random 500, random 500, 0]] call storm_fx_debris_fnc_aimFlight) };
        private _gaps = [0, 3, 6] apply {
            private _time = _x;
            private _first = [_ways select 0, _time] call storm_fx_debris_fnc_getPoint;
            _ways apply { ([_x, _time] call storm_fx_debris_fnc_getPoint) vectorDiff _first }
        };
        private _moved = [];
        {
            _moved pushBack (_x vectorDistance ((_gaps select 1) select _forEachIndex));
            _moved pushBack (_x vectorDistance ((_gaps select 2) select _forEachIndex));
        } forEach (_gaps select 0);
        ["they fly side by side", selectMax _moved < 0.5, selectMax _moved] call autotest_fnc_check;
        private _spreadRocks = ["storm_fx_debris_Rocks"] call _fnc_spread;
        ["rocks come from everywhere", _spreadRocks > 60, _spreadRocks] call autotest_fnc_check;
        ["autotest_slot"] call storm_fx_debris_fnc_remove;
        ["the direction ends with the storm", isNil "storm_fx_debris_axis"] call autotest_fnc_check;

        private _windBefore = wind;
        setWind [10, 0, true];
        ["condition: the wind blows to the east", [{ (wind select 0) > 5 && { abs (wind select 1) < 2 } }, 60] call autotest_fnc_waitFor, wind] call autotest_fnc_check;
        private _wind = [["storm_fx_debris_Debris"] call storm_fx_debris_fnc_getValues, _target] call storm_fx_debris_fnc_aimFlight;
        (_wind get "velocity") params ["_velocityX", "_velocityY"];
        ["WIND: flies with the wind", _velocityX > 0 && { abs _velocityY < _velocityX * 0.7 }, _wind get "velocity"] call autotest_fnc_check;
        ["WIND: starts upwind", ((_wind get "start") select 0) < (_target select 0)] call autotest_fnc_check;
        setWind [_windBefore select 0, _windBefore select 1, false];

        call autotest_helper_fnc_debrisDelete;
    }, 120],

    ["A Zeus isn't spared", {
        // AI units, never the player. Who can be a target is tested in the suite "placement"
        private _zeus     = [[0, 2, 0]]  call autotest_helper_fnc_debrisUnit;
        private _immortal = [[0, -2, 0]] call autotest_helper_fnc_debrisUnit;
        _immortal allowDamage false;
        _zeus setVariable ["bis_fnc_moduleRemoteControl_owner", player];
        private _curator = (createGroup [sideLogic, true]) createUnit ["ModuleCurator_F", [0, 0, 0], [], 0, "NONE"];
        _zeus assignCurator _curator;
        // the wiki only speaks of players: the log says if the unit has the rights, or is only controlled by a Zeus
        private _hasRights = [{ !isNull getAssignedCuratorLogic _this }, 5, _zeus] call autotest_fnc_waitFor;
        [format ["the unit has Zeus rights of its own: %1", _hasRights]] call autotest_fnc_log;
        uiSleep 2;
        private _before = [_immortal] call autotest_helper_fnc_debrisState;

        call autotest_helper_fnc_debrisRecord;
        private _site = AGLToASL SITE;
        [_site, _site, ["storm_fx_debris_Rocks_Dangerous"] call storm_fx_debris_fnc_getValues] call storm_fx_debris_fnc_damageArea;
        uiSleep 2;

        private _medical = !isNil "ace_medical_fnc_addDamageToUnit";
        private _state = [_zeus] call autotest_helper_fnc_debrisState;
        private _wounds = [_state select 1, _state select 3] select _medical;
        // 2 m away: damage 1.5 / 3 = 0.5, with ACE also its factor and some chance
        ["the unit of the Zeus is injured", _wounds > 0.1 && { _wounds < 1 }, _state] call autotest_fnc_check;
        ["by one damage event", [_zeus] call autotest_helper_fnc_debrisHits, 1] call autotest_fnc_checkEqual;
        ["allowDamage false protects", [_immortal] call autotest_helper_fnc_debrisState, _before] call autotest_fnc_checkEqual;

        // the other suites need a game without a Zeus
        unassignCurator _curator;
        deleteVehicle _curator;
        call autotest_helper_fnc_debrisDelete;
        ["the Zeus is gone", [{ allCurators isEqualTo [] }, 10] call autotest_fnc_waitFor] call autotest_fnc_check;
    }],

    ["What stops an object", {
        private _house = ["Land_i_House_Small_01_V1_F", [0, 0, 0]] call autotest_helper_fnc_debrisObject;
        private _car = ["C_Offroad_01_F", [30, 0, 0]] call autotest_helper_fnc_debrisObject;
        uiSleep 2;

        private _fnc_trace = {
            params ["_start", "_velocity"];
            private _flight = createHashMapFromArray [["start", _start], ["velocity", _velocity], ["gravity", 0]];
            [[_flight] call storm_fx_debris_fnc_traceFlight, _flight]
        };

        private _ground = getTerrainHeightASL SITE;
        ([(getPosASL _house) vectorAdd [0, 0, 100], [0, 0, -20]] call _fnc_trace) params ["_hit", "_flight"];
        ["a roof", _hit && { (_flight get "impact" select 2) > _ground + 2 }, _flight] call autotest_fnc_check;
        ["the object stays there", _flight get "rest", _flight get "impact"] call autotest_fnc_checkEqual;
        ["after the right time", abs ((_flight get "time") - (100 + ((getPosASL _house) select 2) - (_flight get "impact" select 2)) / 20) < 0.05, _flight get "time"] call autotest_fnc_check;

        ([(getPosASL _car) vectorAdd [0, 0, 100], [0, 0, -20]] call _fnc_trace) params ["_hitCar", "_flightCar"];
        ["not a vehicle", _hitCar && { abs ((ASLToATL (_flightCar get "impact")) select 2) < 0.3 }, _flightCar] call autotest_fnc_check;

        private _start = (getPosASL _house) vectorAdd [-60, 0, 1.5];
        ([_start, [20, 0, 0]] call _fnc_trace) params ["_hitWall", "_flightWall"];
        ["a wall", _hitWall && { (_flightWall get "impact") distance2D _house < 15 }, _flightWall] call autotest_fnc_check;
        ["the object falls down from it", (_flightWall get "rest" select 2) < (_flightWall get "impact" select 2) - 0.5, _flightWall] call autotest_fnc_check;

        ([(AGLToASL SITE) vectorAdd [0, 0, 100], [0, 0, 20]] call _fnc_trace) params ["_hitSky"];
        ["the sky doesn't", _hitSky, false] call autotest_fnc_checkEqual;

        private _sea = [[0, 0], [-500, -500], [worldSize, 0], [0, worldSize]] select { surfaceIsWater _x };
        if ( _sea isEqualTo [] ) then {
            ["no sea on this terrain, not tested"] call autotest_fnc_log;
        } else {
            (_sea select 0) params ["_seaX", "_seaY"];
            ([[_seaX, _seaY, 100], [0, 0, -20]] call _fnc_trace) params ["_hitSea", "_flightSea"];
            ["the sea", _hitSea && { _flightSea get "water" } && { abs (_flightSea get "impact" select 2) < 0.1 }, _flightSea] call autotest_fnc_check;
        };

        call autotest_helper_fnc_debrisDelete;
    }],

    ["What an object shows", {
        [] call autotest_helper_fnc_checkNoDebris;
        call autotest_helper_fnc_debrisRecord;

        private _position = (getPosASL player) vectorAdd [0, 60, 0];
        _position set [2, getTerrainHeightASL _position];
        // it can change while the rock falls
        private _rain = rain;
        [_position] call storm_fx_debris_fnc_drop;

        ["one object", count autotest_flights, 1] call autotest_fnc_checkEqual;
        private _flight = autotest_flights param [0, createHashMap];
        private _object = (call autotest_helper_fnc_debrisWorld) param [0, objNull];
        ["it is in the world", !isNull _object] call autotest_fnc_check;
        ["nobody can collide with it", getPhysicsCollisionFlag _object, [false]] call autotest_fnc_checkEqual;
        ["with two trails", count allMissionObjects "#particlesource", 2] call autotest_fnc_checkEqual;
        ["and a light", count allMissionObjects "#lightpoint", 1] call autotest_fnc_checkEqual;

        private _heights = [];
        for "_i" from 1 to 5 do { _heights pushBack ((getPosWorld _object) select 2); uiSleep 0.3 };
        private _sorted = +_heights;
        _sorted sort false;
        ["it falls", _heights isEqualTo _sorted && { (_heights select 0) > (_heights select 4) + 20 }, _heights] call autotest_fnc_check;

        ["it arrives", [{ ((storm_fx_debris_objects select 0) get "phase") isEqualTo 2 }, 6] call autotest_fnc_waitFor] call autotest_fnc_check;
        private _entry = storm_fx_debris_objects select 0;
        ["at the impact", (getPosWorld _object) vectorDistance (_flight get "impact") < 1, [getPosWorld _object, _flight get "impact"]] call autotest_fnc_check;
        ["which is where it was aimed at", (_flight get "impact") distance2D _position < 1, [_flight get "impact", _position]] call autotest_fnc_check;
        ["in the right size", abs ((getObjectScale _object) - (_entry get "scale")) < 0.01, [getObjectScale _object, _entry get "scale"]] call autotest_fnc_check;
        uiSleep 0.5;
        ["the dust ends", count (_entry get "bursts"), 0] call autotest_fnc_checkEqual;

        // it burns on the ground, less in the rain
        ["as long as it should", abs ((_flight get "burntime") - 40 * (1 - 0.7 * _rain)) < 1, [_flight get "burntime", _rain]] call autotest_fnc_check;
        ["it still burns", { !isNull _x } count (_entry get "sources"), 2] call autotest_fnc_checkEqual;
        uiSleep 9;
        ["without the light", isNull (_entry get "light")] call autotest_fnc_check;
        private _marks = missionNamespace getVariable ["storm_core_marks", []];
        ["one burnt spot", count _marks, 1] call autotest_fnc_checkEqual;
        ["at the impact", ((_marks param [0, [objNull]]) select 0) distance2D _position < 1] call autotest_fnc_check;

        [60] call autotest_helper_fnc_checkNoDebris;
        ["the burnt spot stays", count (missionNamespace getVariable ["storm_core_marks", []]), 1] call autotest_fnc_checkEqual;
        call storm_core_fnc_clearMarks;
    }, 120],

    ["A meteor bursts", {
        call storm_core_fnc_clearMarks;
        call autotest_helper_fnc_debrisRecord;

        private _position = (getPosASL player) vectorAdd [0, 100, 0];
        _position set [2, getTerrainHeightASL _position];
        [_position, "storm_fx_debris_Meteors"] call storm_fx_debris_fnc_drop;
        private _flight = autotest_flights param [0, createHashMap];
        private _entry = (missionNamespace getVariable ["storm_fx_debris_objects", []]) param [0, createHashMap];
        ["one meteor in the air", [count autotest_flights, _entry getOrDefault ["phase", -1]], [1, 0]] call autotest_fnc_checkEqual;
        ["no flash yet", isNull (_entry get "flash")] call autotest_fnc_check;

        ["it arrives with a flash", [{ !isNull (_this get "flash") }, 20, _entry] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["at the impact", (_flight get "impact") distance2D _position < 1, [_flight get "impact", _position]] call autotest_fnc_check;
        ["the trail ends", [{ (_this get "sources") isEqualTo [] }, 0.5, _entry] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["the flash fades", [{ isNull (_this get "flash") }, 2, _entry] call autotest_fnc_waitFor] call autotest_fnc_check;
        [3] call autotest_helper_fnc_checkNoDebris;

        private _models = (missionNamespace getVariable ["storm_core_marks", []]) apply { toLowerANSI ((getModelInfo (_x select 0)) select 0) };
        _models sort true;
        ["it leaves a crater in a burnt spot", _models, ["decal_scorchmark_01_small_f.p3d", "shellcrater_01_f.p3d"]] call autotest_fnc_checkEqual;

        // breaks through the clouds
        [_position, "storm_fx_debris_Armageddon"] call storm_fx_debris_fnc_drop;
        _entry = (missionNamespace getVariable ["storm_fx_debris_objects", []]) param [0, createHashMap];
        ["Armageddon: glow and cloud at the start", count (_entry getOrDefault ["bursts", []]), 2] call autotest_fnc_checkEqual;
        ["they end", [{ (_this get "bursts") isEqualTo [] }, 1, _entry] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["and it still flies", _entry get "phase", 0] call autotest_fnc_checkEqual;
        ["it arrives", [{ (_this get "phase") > 0 }, 25, _entry] call autotest_fnc_waitFor] call autotest_fnc_check;
        [4] call autotest_helper_fnc_checkNoDebris;
        call storm_core_fnc_clearMarks;
    }, 60],

    ["Meteors_Dangerous kills and destroys, Meteors doesn't", {
        private _near = [[0, 0, 0]] call autotest_helper_fnc_debrisUnit;
        private _edge = [[12, 0, 0]] call autotest_helper_fnc_debrisUnit;
        private _far = [[25, 0, 0]] call autotest_helper_fnc_debrisUnit;
        private _car = ["C_Offroad_01_F", [0, 4, 0]] call autotest_helper_fnc_debrisObject;
        uiSleep 2;
        call autotest_helper_fnc_debrisRecord;
        private _all = [_near, _edge, _far, _car];
        private _before = _all apply { [_x] call autotest_helper_fnc_debrisState };

        [AGLToASL SITE, "storm_fx_debris_Meteors"] call storm_fx_debris_fnc_drop;
        uiSleep (((autotest_flights param [0, createHashMap]) getOrDefault ["time", 0]) + 1);
        ["Meteors: nobody is harmed", _all apply { [_x] call autotest_helper_fnc_debrisState }, _before] call autotest_fnc_checkEqual;

        [AGLToASL SITE, "storm_fx_debris_Meteors_Dangerous"] call storm_fx_debris_fnc_drop;
        ["a unit at the impact dies", [{ !alive _this }, 20, _near] call autotest_fnc_waitFor, damage _near] call autotest_fnc_check;
        ["a car next to it is destroyed", [{ !alive _this }, 3, _car] call autotest_fnc_waitFor, damage _car] call autotest_fnc_check;
        ["one at the edge is hit, but lives", alive _edge && { ([_edge] call autotest_helper_fnc_debrisHits) isEqualTo 1 }, [alive _edge, [_edge] call autotest_helper_fnc_debrisHits]] call autotest_fnc_check;
        ["the damage doesn't reach further", [_far] call autotest_helper_fnc_debrisHits, 0] call autotest_fnc_checkEqual;

        call storm_core_fnc_clearMarks;
        call autotest_helper_fnc_debrisDelete;
        [5] call autotest_helper_fnc_checkNoDebris;
    }, 90],

    ["Zeus modules for a large meteor", {
        call autotest_helper_fnc_debrisRecord;
        private _fnc_module = {
            params ["_class"];
            private _module = objNull;
            isNil {
                _module = createGroup sideLogic createUnit [_class, [0, 0, 0], [], 0, "CAN_COLLIDE"];
                _module setVariable ["BIS_fnc_initModules_disableAutoActivation", true];
                _module setPosATL SITE;
                [_module, [], true] call storm_fx_debris_fnc_moduleEvent;
            };
            ["the module is gone", [{ isNull _this }, 2, _module] call autotest_fnc_waitFor] call autotest_fnc_check;
        };

        private _unit = [[15, 0, 0]] call autotest_helper_fnc_debrisUnit;
        private _car = ["C_Offroad_01_F", [0, 15, 0]] call autotest_helper_fnc_debrisObject;
        uiSleep 2;
        private _before = [_unit, _car] apply { [_x] call autotest_helper_fnc_debrisState };

        ["storm_fx_debris_Module_Meteor"] call _fnc_module;
        uiSleep 9;
        ["one large and 5 to 8 small ones", count autotest_flights >= 6 && { count autotest_flights <= 9 }, count autotest_flights] call autotest_fnc_check;
        private _large = autotest_flights select { (_x get "size") > 2 };
        ["one of them is large", count _large, 1] call autotest_fnc_checkEqual;
        private _flight = _large param [0, createHashMapFromArray [["impact", [0, 0, 0]]]];
        ["it hits the place", (_flight get "impact") distance2D SITE < 6, _flight get "impact"] call autotest_fnc_check;
        private _directions = autotest_flights apply { (_x get "velocity") params ["_velocityX", "_velocityY"]; _velocityX atan2 _velocityY };
        private _spread = selectMax (_directions apply { abs ([_x - (_directions select 0)] call CBA_fnc_simplifyAngle180) });
        ["all of them come from the same direction", _spread <= 16.1, _spread] call autotest_fnc_check;
        uiSleep 14;
        ["harmless", [_unit, _car] apply { [_x] call autotest_helper_fnc_debrisState }, _before] call autotest_fnc_checkEqual;

        autotest_flights = [];
        ["storm_fx_debris_Module_Meteor_Dangerous"] call _fnc_module;
        ["lethal: the unit dies", [{ !alive _this }, 25, _unit] call autotest_fnc_waitFor, damage _unit] call autotest_fnc_check;
        ["and the car is destroyed", [{ !alive _this }, 10, _car] call autotest_fnc_waitFor, damage _car] call autotest_fnc_check;
        uiSleep 14;

        // near the player, so there is something to see
        [""] call storm_fx_debris_fnc_clear;
        autotest_flights = [];
        private _position = player getPos [300, 0];
        [_position] call storm_fx_debris_fnc_meteor;
        ["by script: the large one lies in its crater", [{
            (missionNamespace getVariable ["storm_fx_debris_objects", []]) findIf { (_x get "phase") isEqualTo 2 && { (_x get "flight" get "size") > 2 } } > -1
        }, 25] call autotest_fnc_waitFor] call autotest_fnc_check;
        uiSleep 12;
        ["it stays there, the small ones are gone", count call autotest_helper_fnc_debrisWorld, 1] call autotest_fnc_checkEqual;

        [""] call storm_fx_debris_fnc_clear;
        call storm_core_fnc_clearMarks;
        call autotest_helper_fnc_debrisDelete;
        [5] call autotest_helper_fnc_checkNoDebris;
    }, 180],

    ["Space debris", {
        call autotest_helper_fnc_debrisRecord;
        private _unit = [[4, 0, 0]] call autotest_helper_fnc_debrisUnit;
        private _car = ["C_Offroad_01_F", [0, 6, 0]] call autotest_helper_fnc_debrisObject;
        uiSleep 2;
        private _before = [_unit, _car] apply { [_x] call autotest_helper_fnc_debrisState };

        // like Zeus places it
        private _fnc_module = {
            params ["_class"];
            isNil {
                private _module = createGroup sideLogic createUnit [_class, [0, 0, 0], [], 0, "CAN_COLLIDE"];
                _module setVariable ["BIS_fnc_initModules_disableAutoActivation", true];
                _module setPosATL SITE;
                [_module, [], true] call storm_fx_debris_fnc_moduleEvent;
            };
        };

        ["storm_fx_debris_Module_SpaceDebris"] call _fnc_module;
        ["at first there is only the whole object", count autotest_flights, 1] call autotest_fnc_checkEqual;
        private _whole = autotest_flights param [0, createHashMap];
        private _breakUp = _whole getOrDefault ["impact", [0, 0, 0]];
        ["it is large", (_whole getOrDefault ["size", 0]) >= 17, _whole getOrDefault ["size", 0]] call autotest_fnc_check;
        ["it breaks up high above the ground", (_breakUp select 2) - getTerrainHeightASL _breakUp > 300, _breakUp] call autotest_fnc_check;

        ["it breaks up", [{ count autotest_flights > 1 }, 12] call autotest_fnc_waitFor] call autotest_fnc_check;
        private _parts = autotest_flights select [1, count autotest_flights];
        ["into about 22 parts", count _parts > 15 && { count _parts <= 22 }, count _parts] call autotest_fnc_check;
        ["all of them start there", _parts select { (_x get "start") vectorDistance _breakUp > 0.5 }, []] call autotest_fnc_checkEqual;

        private _fnc_heading = { (_this get "velocity") params ["_velocityX", "_velocityY"]; _velocityX atan2 _velocityY };
        private _heading = _whole call _fnc_heading;
        private _turn = selectMax (_parts apply { abs ([(_x call _fnc_heading) - _heading] call CBA_fnc_simplifyAngle180) });
        ["and go on in the same direction", _turn < 8, _turn] call autotest_fnc_check;

        private _burning = _parts select { _x getOrDefault ["vanishes", false] };
        ["some burn up in the air", count _burning > 4 && { _burning findIf { ((_x get "impact") select 2) - getTerrainHeightASL (_x get "impact") < 5 } < 0 }, count _burning] call autotest_fnc_check;
        private _down = _parts select { !(_x getOrDefault ["vanishes", false]) };
        private _nearest = selectMin (_down apply { (_x get "impact") distance2D SITE });
        ["one comes down at the place", _nearest < 6, _nearest] call autotest_fnc_check;
        private _furthest = selectMax (_down apply { (_x get "impact") distance2D SITE });
        ["the others up to a few hundred metres away", _furthest > 100 && { _furthest < 1200 }, _furthest] call autotest_fnc_check;

        uiSleep (selectMax (_down apply { _x get "time" }) + 2);
        ["harmless", [_unit, _car] apply { [_x] call autotest_helper_fnc_debrisState }, _before] call autotest_fnc_checkEqual;
        [""] call storm_fx_debris_fnc_clear;

        autotest_flights = [];
        // the parts come down up to 1200 m away from SITE, and the player is closer than that
        player allowDamage false;
        ["storm_fx_debris_Module_SpaceDebris_Dangerous"] call _fnc_module;
        ["lethal: the unit dies", [{ !alive _this }, 45, _unit] call autotest_fnc_waitFor, damage _unit] call autotest_fnc_check;
        ["and the car is destroyed", [{ !alive _this }, 10, _car] call autotest_fnc_waitFor, damage _car] call autotest_fnc_check;
        uiSleep 12;
        [""] call storm_fx_debris_fnc_clear;
        player allowDamage true;

        // near the player, so all of it is created
        autotest_flights = [];
        [player getPos [400, 0]] call storm_fx_debris_fnc_spaceDebris;
        ["by script: the whole object is there", [{ count call autotest_helper_fnc_debrisWorld > 0 }, 3] call autotest_fnc_waitFor] call autotest_fnc_check;
        private _entry = (missionNamespace getVariable ["storm_fx_debris_objects", []]) param [0, createHashMap];
        ["it disappears when it breaks up", [{ isNull (_this get "object") || { isObjectHidden (_this get "object") } }, 15, _entry] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["its parts are there", count call autotest_helper_fnc_debrisWorld > 15, count call autotest_helper_fnc_debrisWorld] call autotest_fnc_check;
        uiSleep 25;
        private _left = (missionNamespace getVariable ["storm_fx_debris_objects", []]) select { (_x get "phase") isEqualTo 2 };
        ["the wreckage stays there", count _left > 8 && { count _left <= 14 }, count _left] call autotest_fnc_check;
        ["nothing else is left", count call autotest_helper_fnc_debrisWorld, count _left] call autotest_fnc_checkEqual;

        [""] call storm_fx_debris_fnc_clear;
        call storm_core_fnc_clearMarks;
        call autotest_helper_fnc_debrisDelete;
        [5] call autotest_helper_fnc_checkNoDebris;
    }, 240],

    ["A large meteor and buildings", {
        private _class = "Land_i_House_Small_01_V1_F";
        private _house = [_class, [0, 0, 0]] call autotest_helper_fnc_debrisObject;
        private _next = [_class, [32, 0, 0]] call autotest_helper_fnc_debrisObject;
        private _safe = [_class, [0, 32, 0]] call autotest_helper_fnc_debrisObject;
        _safe allowDamage false;
        private _inside = [[0, 0, 0]] call autotest_helper_fnc_debrisUnit;
        _inside setPosATL (_house buildingPos 0);
        private _protected = [[0, 0, 0]] call autotest_helper_fnc_debrisUnit;
        _protected setPosATL (_next buildingPos 0);
        uiSleep 3;
        call autotest_helper_fnc_debrisRecord;
        private _all = [_house, _next, _safe];
        ["a house can collapse, an invulnerable one can't", _all apply { [_x] call storm_fx_debris_fnc_canCollapse }, [true, true, false]] call autotest_fnc_checkEqual;
        ["a unit is no building", [_inside] call storm_fx_debris_fnc_canCollapse, false] call autotest_fnc_checkEqual;

        private _fnc_drop = {
            params ["_preset"];
            autotest_flights = [];
            [getPosASL _house, _preset] call storm_fx_debris_fnc_drop;
            private _flight = autotest_flights param [0, createHashMap];
            uiSleep ((_flight getOrDefault ["time", 0]) + 3);
            _flight
        };

        {
            [_x] call _fnc_drop;
            [_x + ": the buildings stay as they were", _all apply { damage _x }, [0, 0, 0]] call autotest_fnc_checkEqual;
            [_x + ": the unit inside lives", alive _inside] call autotest_fnc_check;
        } forEach ["storm_fx_debris_Meteor_Large", "storm_fx_debris_Meteors_Dangerous"];

        private _flight = ["storm_fx_debris_Meteor_Large_Dangerous"] call _fnc_drop;
        ["it hit the house", (_flight get "impact") distance2D _house < 12, _flight get "impact"] call autotest_fnc_check;
        ["the house collapses", damage _house, 1] call autotest_fnc_checkEqual;
        ["whoever is inside dies", alive _inside, false] call autotest_fnc_checkEqual;
        ["the next one is damaged, but stands", damage _next > 0.1 && { damage _next < 1 }, damage _next] call autotest_fnc_check;
        ["and protects", alive _protected] call autotest_fnc_check;
        ["an invulnerable one isn't touched", damage _safe, 0] call autotest_fnc_checkEqual;
        ["the meteor lies on the ground, not in the air", abs ((ASLToATL (_flight get "rest")) select 2) < 0.3, _flight get "rest"] call autotest_fnc_check;

        call storm_core_fnc_clearMarks;
        [""] call storm_fx_debris_fnc_clear;
        call autotest_helper_fnc_debrisDelete;
        { deleteVehicle _x } forEach nearestObjects [SITE, ["Ruins_F"], 60];
        [5] call autotest_helper_fnc_checkNoDebris;
    }, 120],

    ["Marks on the ground", {
        call storm_core_fnc_clearMarks;
        private _ground = AGLToASL SITE;
        private _road = SITE nearRoads 2000 param [0, objNull];
        private _onRoad = getPosASL _road;
        _onRoad set [2, getTerrainHeightASL _onRoad];
        private _fnc_model = { toLowerANSI ((getModelInfo _this) select 0) };

        private _spot = [_ground, 2, 600] call storm_core_fnc_placeMark;
        ["a burnt spot", _spot call _fnc_model, "decal_scorchmark_01_small_f.p3d"] call autotest_fnc_checkEqual;
        private _crater = [_ground vectorAdd [10, 0, (getTerrainHeightASL (_ground vectorAdd [10, 0, 0])) - (_ground select 2)], 3, 600, true] call storm_core_fnc_placeMark;
        ["a crater", _crater call _fnc_model, "shellcrater_01_f.p3d"] call autotest_fnc_checkEqual;
        {
            _x params ["_mark", "_size"];
            (0 boundingBoxReal _mark) params ["_corner", "_opposite"];
            (_opposite vectorDiff _corner) params ["_width", "_length"];
            private _got = (_width max _length) * getObjectScale _mark;
            [format ["%1 m wide", _size], abs (_got - _size) < 0.05, _got] call autotest_fnc_check;
            ["nobody can collide with it", getPhysicsCollisionFlag _mark, [false]] call autotest_fnc_checkEqual;
        } forEach [ [_spot, 2], [_crater, 2.4] ];     // a crater never gets wider

        ["no crater on a road", ([_onRoad, 3, 600, true] call storm_core_fnc_placeMark) call _fnc_model, "decal_scorchmark_01_small_f.p3d"] call autotest_fnc_checkEqual;
        ["not on a roof or in a tree", isNull ([_ground vectorAdd [0, 0, 4], 2, 600] call storm_core_fnc_placeMark)] call autotest_fnc_check;
        ["not on water", isNull ([[-500, -500, 0], 2, 600] call storm_core_fnc_placeMark)] call autotest_fnc_check;
        ["not without a time", isNull ([_ground, 2, 0] call storm_core_fnc_placeMark)] call autotest_fnc_check;
        ["four marks: the large crater lies in a burnt spot", count storm_core_marks, 4] call autotest_fnc_checkEqual;

        private _short = [_ground, 1, 1] call storm_core_fnc_placeMark;
        ["it disappears after its time", [{ isNull _this }, 4, _short] call autotest_fnc_waitFor] call autotest_fnc_check;
        ["only this one", count storm_core_marks, 4] call autotest_fnc_checkEqual;

        for "_i" from 1 to 65 do { [_ground, 1, 600] call storm_core_fnc_placeMark };
        ["never more than 60", count storm_core_marks, 60] call autotest_fnc_checkEqual;
        uiSleep 0.1;
        ["the oldest ones are gone", isNull _spot && { isNull _crater }] call autotest_fnc_check;

        private _all = flatten storm_core_marks;
        ["the grass is gone below them", count (allMissionObjects "Land_ClutterCutter_small_F"), 60] call autotest_fnc_checkEqual;
        call storm_core_fnc_clearMarks;
        uiSleep 0.1;
        ["all gone", [_all findIf { !isNull _x }, isNil "storm_core_marks"], [-1, true]] call autotest_fnc_checkEqual;
    }, 30],

    // a roadway LOD stays solid without collision, and the model of the crater has one. So this measures what it does,
    // against the same ground without a crater
    ["Nobody is held up by a mark", {
        call storm_core_fnc_clearMarks;
        private _center = AGLToASL SITE;

        // highest point above the terrain of a unit that is put down at five places
        private _fnc_stand = {
            private _heights = [];
            {
                private _unit = [[0, 0, 0]] call autotest_helper_fnc_debrisUnit;
                _unit setPosATL (SITE vectorAdd _x vectorAdd [0, 0, 1]);
                uiSleep 1.2;
                _heights pushBack ((getPosATL _unit) select 2);
                deleteVehicle _unit;
            } forEach [[0, 0, 0], [0, 0.8, 0], [0, -0.8, 0], [1.2, 0, 0], [-1.2, 0, 0]];
            _heights
        };
        // [highest point above the terrain, metres on the way] of a unit that walks north, or a car that rolls north
        private _fnc_track = {
            params ["_object", "_seconds", "_step"];
            private _start = getPosASL _object;
            private _highest = -100;
            private _end = diag_tickTime + _seconds;
            while { diag_tickTime < _end } do {
                call _step;
                _highest = _highest max ((getPosATL _object) select 2);
                uiSleep 0.02;
            };
            private _way = _start distance2D _object;
            deleteVehicle _object;
            [_highest, _way]
        };
        private _fnc_walk = {
            private _unit = [[0, -3, 0]] call autotest_helper_fnc_debrisUnit;
            _unit setDir 0;
            uiSleep 0.5;
            [_unit, 5, { if ( animationState _object != "amovpercmwlksnonwnondf" ) then { _object switchMove "AmovPercMwlkSnonWnonDf" } }] call _fnc_track
        };
        private _fnc_roll = {
            private _car = ["C_Offroad_01_F", [0, -5, 0]] call autotest_helper_fnc_debrisObject;
            _car setDir 0;
            _car disableBrakes true;
            uiSleep 2;
            // without a driver it brakes. After 6.5 m the front wheels are over the place and the rear ones at its middle
            _car setVelocityModelSpace [0, 12, 0];
            [_car, 3, {}] call _fnc_track
        };

        private _standBefore = call _fnc_stand;
        private _walkBefore = call _fnc_walk;
        private _rollBefore = call _fnc_roll;
        [format ["nothing there: stand %1, walk %2, car %3", _standBefore, _walkBefore, _rollBefore]] call autotest_fnc_log;
        ["the unit walks over the place", (_walkBefore select 1) > 4, _walkBefore] call autotest_fnc_check;
        ["the car rolls over the place", (_rollBefore select 1) > 6.5, _rollBefore] call autotest_fnc_check;

        {
            _x params ["_name", "_size", "_isCrater"];
            private _mark = [_center, _size, 600, _isCrater] call storm_core_fnc_placeMark;
            private _lods = (allLODs _mark) select { "roadway" in toLowerANSI (_x select 1) };
            uiSleep 0.2;

            private _stand = call _fnc_stand;
            private _walk = call _fnc_walk;
            private _roll = call _fnc_roll;
            [format ["%1: roadway LODs %2, stand %3, walk %4, car %5", _name, count _lods, _stand, _walk, _roll]] call autotest_fnc_log;

            private _lift = -100;
            { _lift = _lift max (_x - (_standBefore select _forEachIndex)) } forEach _stand;
            [_name + ": doesn't lift a unit that stands on it", _lift < 0.1, _lift] call autotest_fnc_check;
            [_name + ": doesn't lift a unit that walks over it", (_walk select 0) - (_walkBefore select 0) < 0.1, _walk] call autotest_fnc_check;
            [_name + ": doesn't slow the unit down", (_walk select 1) > 0.85 * (_walkBefore select 1), _walk] call autotest_fnc_check;
            [_name + ": doesn't lift a car", (_roll select 0) - (_rollBefore select 0) < 0.1, _roll] call autotest_fnc_check;
            [_name + ": doesn't slow the car down", (_roll select 1) > 0.85 * (_rollBefore select 1), _roll] call autotest_fnc_check;
            call storm_core_fnc_clearMarks;
        } forEach [["burnt spot of 3 m", 3, false], ["small crater", 1.8, true], ["largest crater", 100, true]];

        call autotest_helper_fnc_debrisDelete;
    }, 180],

    ["Rocks and Debris harm nothing", {
        call autotest_helper_fnc_debrisRecord;
        private _objects = [
            [[0, 0, 0]] call autotest_helper_fnc_debrisUnit,
            ["C_Offroad_01_F", [5, 0, 0]] call autotest_helper_fnc_debrisObject,
            ["DemoCharge_Remote_Ammo", [1, 0, 0]] call autotest_helper_fnc_debrisObject,
            ["APERSMine_Range_Ammo", [-2, 0, 0]] call autotest_helper_fnc_debrisObject
        ];
        uiSleep 2;
        private _before = _objects apply { [_x] call autotest_helper_fnc_debrisState };

        {
            private _preset = _x;
            { [getPosASL _x, _preset] call storm_fx_debris_fnc_drop } forEach _objects;
        } forEach ["storm_fx_debris_Rocks", "storm_fx_debris_Debris"];
        uiSleep 8;
        ["eight objects", count autotest_flights, 8] call autotest_fnc_checkEqual;
        ["no damage was sent", autotest_debrisDamages, []] call autotest_fnc_checkEqual;
        {
            [format ["%1 is unharmed", typeOf _x], [_x] call autotest_helper_fnc_debrisState, _before select _forEachIndex] call autotest_fnc_checkEqual;
        } forEach _objects;
        ["explosives are still there", _objects findIf { isNull _x }, -1] call autotest_fnc_checkEqual;

        call autotest_helper_fnc_debrisDelete;
        [60] call autotest_helper_fnc_checkNoDebris;
    }, 120],

    ["Rocks_Dangerous harms once", {
        private _medical = !isNil "ace_medical_fnc_addDamageToUnit";
        [["ACE medical is not loaded", "with ACE medical"] select _medical] call autotest_fnc_log;

        private _hit      = [[0, 0, 0]]    call autotest_helper_fnc_debrisUnit;
        private _near     = [[0, 2, 0]]    call autotest_helper_fnc_debrisUnit;
        private _far      = [[0, 5, 0]]    call autotest_helper_fnc_debrisUnit;
        private _immortal = [[-0.7, 0, 0]] call autotest_helper_fnc_debrisUnit;
        private _hidden   = [[0, -0.7, 0]] call autotest_helper_fnc_debrisUnit;
        _immortal allowDamage false;
        _hidden hideObjectGlobal true;
        uiSleep 2;
        private _untouched = [_far, _immortal, _hidden];
        private _before = _untouched apply { [_x] call autotest_helper_fnc_debrisState };

        call autotest_helper_fnc_debrisRecord;

        // turned off by the setting
        private _setting = storm_fx_debris_set_damage;
        storm_fx_debris_set_damage = 0;
        [AGLToASL SITE, "storm_fx_debris_Rocks_Dangerous"] call storm_fx_debris_fnc_drop;
        uiSleep 6;
        ["setting at 0 %: no damage", autotest_debrisDamages, []] call autotest_fnc_checkEqual;
        storm_fx_debris_set_damage = _setting;

        [AGLToASL SITE, "storm_fx_debris_Rocks_Dangerous"] call storm_fx_debris_fnc_drop;
        uiSleep 1;
        ["no damage before the impact", autotest_debrisDamages, []] call autotest_fnc_checkEqual;
        ["the unit at the impact dies", [{ !alive _this }, 12, _hit] call autotest_fnc_waitFor, [_hit] call autotest_helper_fnc_debrisState] call autotest_fnc_check;
        uiSleep 1;

        // 2 m away: damage 1.5 / 3 = 0.5, with ACE also its factor and some chance
        private _state = [_near] call autotest_helper_fnc_debrisState;
        private _wounds = [_state select 1, _state select 3] select _medical;
        ["the unit 2 m away lives", _state select 0] call autotest_fnc_check;
        ["it is injured, and only once", _wounds > 0.1 && { _wounds < 1 }, _state] call autotest_fnc_check;
        ["one damage event each", [_hit, _near] apply { [_x] call autotest_helper_fnc_debrisHits }, [1, 1]] call autotest_fnc_checkEqual;
        {
            [format ["%1 is unharmed", ["unit 5 m away", "invulnerable unit", "hidden unit"] select _forEachIndex],
                [_x] call autotest_helper_fnc_debrisState, _before select _forEachIndex] call autotest_fnc_checkEqual;
        } forEach _untouched;
        call autotest_helper_fnc_debrisDelete;

        // a vehicle, and its driver
        private _car = ["C_Offroad_01_F", [0, 0, 0]] call autotest_helper_fnc_debrisObject;
        private _driver = [[10, 0, 0]] call autotest_helper_fnc_debrisUnit;
        _driver moveInDriver _car;
        uiSleep 3;
        private _carBefore = selectMax (([_car] call autotest_helper_fnc_debrisState) select 2);
        private _driverBefore = [_driver] call autotest_helper_fnc_debrisState;
        [getPosASL _car, "storm_fx_debris_Rocks_Dangerous"] call storm_fx_debris_fnc_drop;
        uiSleep 6;
        private _carState = [_car] call autotest_helper_fnc_debrisState;
        ["the car is damaged, but not destroyed", (_carState select 0) && { selectMax (_carState select 2) > _carBefore + 0.1 }, _carState] call autotest_fnc_check;
        ["the driver is unharmed", [_driver] call autotest_helper_fnc_debrisState, _driverBefore] call autotest_fnc_checkEqual;

        call autotest_helper_fnc_debrisDelete;
        [60] call autotest_helper_fnc_checkNoDebris;
    }, 150],

    ["Hailstones injure, but don't kill at once", {
        private _unit = [[0, 0, 0]] call autotest_helper_fnc_debrisUnit;
        private _next = [[0, 1.5, 0]] call autotest_helper_fnc_debrisUnit;
        uiSleep 2;
        private _before = [_unit, _next] apply { [_x] call autotest_helper_fnc_debrisState };
        call autotest_helper_fnc_debrisRecord;

        [getPosASL _unit, "storm_fx_debris_Hailstones"] call storm_fx_debris_fnc_drop;
        ["it hits", [{ autotest_debrisDamages isNotEqualTo [] }, 6] call autotest_fnc_waitFor] call autotest_fnc_check;
        uiSleep 1;
        private _stone = (call autotest_helper_fnc_debrisWorld) param [0, objNull];
        [format ["scale of the stone %1, size %2", getObjectScale _stone, 0 boundingBoxReal _stone]] call autotest_fnc_log;

        private _state = [_unit] call autotest_helper_fnc_debrisState;
        ["one damage event", [_unit] call autotest_helper_fnc_debrisHits, 1] call autotest_fnc_checkEqual;
        ["the unit lives", _state select 0] call autotest_fnc_check;
        private _wounds = (_state select 1) max (_state select 3);
        ["it is injured a bit", _wounds > 0.05 && { _wounds < 0.25 }, _state] call autotest_fnc_check;
        ["the unit next to it is unharmed", [_next] call autotest_helper_fnc_debrisState, _before select 1] call autotest_fnc_checkEqual;

        call autotest_helper_fnc_debrisDelete;
        [60] call autotest_helper_fnc_checkNoDebris;
    }, 100],

    ["Roofs protect", {
        private _house = ["Land_i_House_Small_01_V1_F", [0, 0, 0]] call autotest_helper_fnc_debrisObject;
        private _inside = [[0, 0, 0]] call autotest_helper_fnc_debrisUnit;
        _inside setPosATL (_house buildingPos 0);
        private _hangar = ["Land_Hangar_F", [60, 0, 0]] call autotest_helper_fnc_debrisObject;
        private _car = ["C_Offroad_01_F", [60, 0, 0]] call autotest_helper_fnc_debrisObject;
        uiSleep 3;
        call autotest_helper_fnc_debrisRecord;
        private _before = [_inside, _car] apply { [_x] call autotest_helper_fnc_debrisState };

        // through the whole way: the roof stops it, and the radius isn't large enough or the roof protects
        [getPosASL _inside, "storm_fx_debris_Rocks_Dangerous"] call storm_fx_debris_fnc_drop;
        uiSleep 6;
        ["the roof was hit", ((autotest_flights select 0) get "impact" select 2) > (getPosASL _inside select 2) + 1.5, autotest_flights select 0] call autotest_fnc_check;
        ["the unit inside is unharmed", [_inside] call autotest_helper_fnc_debrisState, _before select 0] call autotest_fnc_checkEqual;

        // the damage arrives, but the roof is above them
        { ["storm_fx_debris_damage", [_x, 0.8], _x] call CBA_fnc_targetEvent } forEach [_inside, _car];
        uiSleep 1;
        ["the damage was sent", count autotest_debrisDamages >= 2, count autotest_debrisDamages] call autotest_fnc_check;
        {
            [format ["%1 is protected", typeOf _x], [_x] call autotest_helper_fnc_debrisState, _before select _forEachIndex] call autotest_fnc_checkEqual;
        } forEach [_inside, _car];

        // another object of the effect above the head is no roof
        private _outside = [[0, 30, 0]] call autotest_helper_fnc_debrisUnit;
        uiSleep 1;
        private _model = ((["storm_fx_debris_Rocks"] call storm_fx_debris_fnc_getValues) get "objects") select 0 select 0;
        private _rock = createSimpleObject [_model, (eyePos _outside) vectorAdd [0, 0, 4], true];
        _rock setVariable ["storm_fx_debris_isDebris", true];
        private _stateBefore = [_outside] call autotest_helper_fnc_debrisState;
        ["storm_fx_debris_damage", [_outside, 0.8], _outside] call CBA_fnc_targetEvent;
        uiSleep 1;
        ["a rock above a unit doesn't protect it", ([_outside] call autotest_helper_fnc_debrisState) isNotEqualTo _stateBefore, _stateBefore] call autotest_fnc_check;
        deleteVehicle _rock;

        call autotest_helper_fnc_debrisDelete;
        [60] call autotest_helper_fnc_checkNoDebris;
    }, 120],

    ["A storm with debris", {
        call autotest_helper_fnc_debrisRecord;
        ["debris_Fast", 0, 1] call storm_core_fnc_request;
        uiSleep 11;
        ["about two objects per second", count autotest_flights >= 12 && { count autotest_flights <= 24 }, count autotest_flights] call autotest_fnc_check;
        private _live = count call autotest_helper_fnc_debrisWorld;
        ["many are there", _live > 10, _live] call autotest_fnc_check;
        ["the effect knows all of them", count storm_fx_debris_objects, _live] call autotest_fnc_checkEqual;
        private _impacts = autotest_flights apply { _x get "impact" };
        ["not closer than distanceMin", _impacts findIf { _x distance2D player < 15 }, -1] call autotest_fnc_checkEqual;

        [0] call storm_core_fnc_stop;
        [] call autotest_helper_fnc_checkClean;
        // at once, not only after their time
        [] call autotest_helper_fnc_checkNoDebris;
        private _count = count autotest_flights;
        uiSleep 4;
        ["no object after the storm", count autotest_flights, _count] call autotest_fnc_checkEqual;

        // dangerous ones that are still in the air when the storm ends
        call autotest_helper_fnc_debrisRecord;
        player allowDamage false;
        ["debris_Lethal", 0, 1] call storm_core_fnc_request;
        uiSleep 6;
        ["objects are in the air", count autotest_flights > 3 && { autotest_debrisDamages isEqualTo [] }, [count autotest_flights, count autotest_debrisDamages]] call autotest_fnc_check;
        [0] call storm_core_fnc_stop;
        uiSleep 20;
        ["they harm nobody any more", autotest_debrisDamages, []] call autotest_fnc_checkEqual;

        // a flight of two seconds to a unit: with its storm, after its end, and when the same storm has started again
        private _unit = [[0, 0, 0]] call autotest_helper_fnc_debrisUnit;
        _unit allowDamage false;
        private _values = ["storm_fx_debris_Rocks_Dangerous"] call storm_fx_debris_fnc_getValues;
        private _fnc_launch = {
            params ["_height"];
            autotest_debrisDamages = [];
            private _site = AGLToASL SITE;
            private _flight = createHashMapFromArray [
                ["start", _site vectorAdd [0, 0, _height + 40]], ["velocity", [0, 0, -20]], ["gravity", 0], ["time", 2],
                ["impact", _site vectorAdd [0, 0, _height]], ["rest", _site], ["restnormal", [0, 0, 1]], ["water", false]
            ];
            [_flight, _values, "autotest_slot"] call storm_fx_debris_fnc_launch;
        };
        ["autotest_slot", "storm_fx_debris_Rocks_Dangerous"] call storm_fx_debris_fnc_apply;
        [0] call _fnc_launch;
        uiSleep 3;
        ["a running storm harms", count autotest_debrisDamages, 1] call autotest_fnc_checkEqual;

        // from a wall 20 m up, it needs two more seconds
        [20] call _fnc_launch;
        uiSleep 3;
        ["below a wall: not yet at the impact", count autotest_debrisDamages, 0] call autotest_fnc_checkEqual;
        uiSleep 2;
        ["below a wall: when it reaches the ground", count autotest_debrisDamages, 1] call autotest_fnc_checkEqual;

        [0] call _fnc_launch;
        uiSleep 0.5;
        ["autotest_slot"] call storm_fx_debris_fnc_remove;
        ["autotest_slot", "storm_fx_debris_Rocks_Dangerous"] call storm_fx_debris_fnc_apply;
        uiSleep 3;
        ["not after a restart of the storm", autotest_debrisDamages, []] call autotest_fnc_checkEqual;
        ["autotest_slot"] call storm_fx_debris_fnc_remove;
        call autotest_helper_fnc_debrisDelete;
        player allowDamage true;
        [] call autotest_helper_fnc_checkNoDebris;
    }, 90],

    ["Two presets and another storm", {
        ["debris_Both", 0, 0.5] call storm_core_fnc_request;
        uiSleep 1.5;
        private _slots = keys (missionNamespace getVariable ["storm_fx_debris_slots", createHashMap]);
        _slots sort true;
        ["two slots", _slots, ["debris_storm_fx_debris_Debris", "debris_storm_fx_debris_Rocks"]] call autotest_fnc_checkEqual;

        ["debris_Fast", 2, 0.5] call storm_core_fnc_request;
        uiSleep 4;
        ["only the new one afterwards", keys (missionNamespace getVariable ["storm_fx_debris_slots", createHashMap]), ["debris_autotest_debris_fast"]] call autotest_fnc_checkEqual;
        private _others = (missionNamespace getVariable ["storm_fx_debris_objects", []]) select { (_x get "flight" get "slot") isNotEqualTo "debris_autotest_debris_fast" };
        ["no objects of the old ones", count _others, 0] call autotest_fnc_checkEqual;

        [0] call storm_core_fnc_stop;
        [] call autotest_helper_fnc_checkClean;
        [] call autotest_helper_fnc_checkNoDebris;
    }, 60],

    ["An impact tells whoever listens for a bang", {
        // what reacts to a bang gets it from core, see "Events" in DESIGN.md: [position ASL, kind], and here the time
        autotest_noises = [];
        private _handler = ["storm_core_noise", { autotest_noises pushBack (_this + [CBA_missionTime]) }] call CBA_fnc_addEventHandler;

        // a flight of two seconds, harmless
        private _values = ["storm_fx_debris_Rocks"] call storm_fx_debris_fnc_getValues;
        private _site = AGLToASL SITE;
        private _fnc_launch = {
            params ["_slot", ["_more", []]];
            private _flight = createHashMapFromArray ([
                ["start", _site vectorAdd [0, 0, 40]], ["velocity", [0, 0, -20]], ["gravity", 0], ["time", 2],
                ["impact", _site], ["rest", _site], ["restnormal", [0, 0, 1]], ["water", false]
            ] + _more);
            [_flight, _values, _slot] call storm_fx_debris_fnc_launch;
        };

        private _start = CBA_missionTime;
        [""] call _fnc_launch;
        uiSleep 1;
        ["nothing at the launch", autotest_noises, []] call autotest_fnc_checkEqual;
        uiSleep 2;
        ["one at the impact, with its place", autotest_noises apply { _x select [0, 2] }, [[_site, "debris"]]] call autotest_fnc_checkEqual;
        private _time = ((autotest_noises param [0, [[], "", -100]]) select 2) - _start;
        ["after the time of the flight", abs (_time - 2) < 0.5, _time] call autotest_fnc_check;

        // one that burns up in the air, and one whose storm ends while it is in the air
        autotest_noises = [];
        ["", [["vanishes", true]]] call _fnc_launch;
        ["autotest_slot", "storm_fx_debris_Rocks"] call storm_fx_debris_fnc_apply;
        ["autotest_slot"] call _fnc_launch;
        uiSleep 0.5;
        ["autotest_slot"] call storm_fx_debris_fnc_remove;
        uiSleep 3;
        ["none if it burns up in the air or its storm has ended", autotest_noises, []] call autotest_fnc_checkEqual;

        ["storm_core_noise", _handler] call CBA_fnc_removeEventHandler;
        autotest_noises = nil;
        [""] call storm_fx_debris_fnc_clear;
        [] call autotest_helper_fnc_checkNoDebris;
    }, 30],

    ["How many at once", {
        private _values = +(["storm_fx_debris_Rocks"] call storm_fx_debris_fnc_getValues);
        // all of them stay in the air during the measurement
        _values set ["height", 300];
        _values set ["speed", 25];
        private _center = getPosASL player;

        private _fnc_frames = {
            private _start = diag_tickTime;
            private _frames = diag_frameNo;
            uiSleep 4;
            (diag_frameNo - _frames) / (diag_tickTime - _start)
        };

        [format ["0 objects: %1 FPS", call _fnc_frames]] call autotest_fnc_log;
        private _created = 0;
        {
            while { _created < _x } do {
                private _flight = [_values, _center vectorAdd [40 - random 80, 40 + random 100, 0]] call storm_fx_debris_fnc_aimFlight;
                if ( [_flight] call storm_fx_debris_fnc_traceFlight ) then {
                    [_flight, _values, ""] call storm_fx_debris_fnc_launch;
                    _created = _created + 1;
                };
            };
            uiSleep 1;
            private _fps = call _fnc_frames;
            private _code = diag_codePerformance [{ { [_x] call storm_fx_debris_fnc_animateObject } forEach storm_fx_debris_objects }, [], 100];
            [format ["%1 rocks with trail and light: %2 FPS, %3 ms script per frame", count storm_fx_debris_objects, _fps, _code select 0]] call autotest_fnc_log;
        } forEach [10, 20, OBJECT_LIMIT];

        private _first = (storm_fx_debris_objects select 0) get "object";
        for "_i" from 1 to 10 do {
            private _flight = [_values, _center vectorAdd [0, 60, 0]] call storm_fx_debris_fnc_aimFlight;
            if ( [_flight] call storm_fx_debris_fnc_traceFlight ) then { [_flight, _values, ""] call storm_fx_debris_fnc_launch };
        };
        uiSleep 0.5;
        ["never more than the limit", count call autotest_helper_fnc_debrisWorld, OBJECT_LIMIT] call autotest_fnc_checkEqual;
        ["the oldest one is gone", isNull _first] call autotest_fnc_check;

        [""] call storm_fx_debris_fnc_clear;
        [] call autotest_helper_fnc_checkNoDebris;

        ["storm_fx_debris_show",   autotest_debrisHandlers select 0] call CBA_fnc_removeEventHandler;
        ["storm_fx_debris_damage", autotest_debrisHandlers select 1] call CBA_fnc_removeEventHandler;
        autotest_debrisHandlers = nil;
        storm_core_classCache = nil;
    }, 90]
]
