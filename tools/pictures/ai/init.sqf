// How well does the AI see and hit a player who stands still in the open? tools\pictures.ps1 ai runs it.
// 20 soldiers, each in a group of its own, stand around the player in 10, 25, 50, 100 and 200 m and look at them. Two tests:
//   see      they don't know about the player: how long until they notice and shoot?
//   known    they know exactly where the player is, like after shots or a report: how often do they hit?
// Every storm is measured like the clear weather at the start, so only the differences count.
// The soldiers can't hear, can't be suppressed and don't walk. Nobody is harmed, hits are counted by the bullets.
//
// RPT: result|<condition>|<test>|<distance>|<repeat>|<seconds until noticed, -1 never>|<knowsAbout>|<seconds until the first shot, -1 never>|
//      <shots>|<hits>|<skill spotDistance>|<skill aimingAccuracy>

call compile preprocessFileLineNumbers "common.sqf";
if !( hasInterface ) exitWith {};

#define SEE_TIME 40
#define KNOWN_TIME 25
// until the storm has changed the skills of new soldiers
#define SETTLE_TIME 4
#define SOLDIERS 20
#define DISTANCES [10, 25, 50, 100, 200]
#define SKILL 0.7

ai_fnc_soldier = {
    params ["_index", "_repeat"];
    private _distance = DISTANCES select ((_index + _repeat) mod 5);
    // ten along the runway on each side, none in the line of fire of another one
    private _bearing = ai_dir + ([0, 180] select (_index >= 10)) - 27 + 6 * (_index mod 10);
    private _position = ai_spot getPos [_distance, _bearing];

    private _group = createGroup [east, true];
    private _unit = _group createUnit ["O_Soldier_F", _position, [], 0, "CAN_COLLIDE"];
    _unit setPosATL [_position select 0, _position select 1, 0];
    _unit allowDamage false;
    _unit setSkill SKILL;
    _unit setUnitPos "UP";
    { _unit disableAI _x } forEach ["PATH", "SUPPRESSION", "HEARING", "RADIOPROTOCOL"];
    _group setFormDir (_bearing + 180);
    _unit setDir (_bearing + 180);
    _group setBehaviour "AWARE";
    _group setCombatMode "RED";
    { _unit setVariable _x } forEach [["ai_distance", _distance], ["ai_noticed", -1], ["ai_firstShot", -1], ["ai_shots", 0], ["ai_hits", 0]];

    _unit addEventHandler ["Fired", {
        params ["_unit", "", "", "", "", "", "_projectile"];
        if ( isNil "ai_start" ) exitWith {};
        _unit setVariable ["ai_shots", (_unit getVariable "ai_shots") + 1];
        if ( _unit getVariable "ai_firstShot" < 0 ) then { _unit setVariable ["ai_firstShot", time - ai_start] };
        _projectile addEventHandler ["HitPart", {
            params ["_projectile", "_hit", "_shooter"];
            if ( _hit isNotEqualTo player ) exitWith {};
            // a bullet can hit several parts
            if ( (ai_bullets pushBackUnique hashValue _projectile) isEqualTo -1 ) exitWith {};
            _shooter setVariable ["ai_hits", (_shooter getVariable ["ai_hits", 0]) + 1];
        }];
    }];
    _unit
};

// [condition, test, repeat, picture]
ai_fnc_test = {
    params ["_condition", "_test", "_repeat", "_picture"];
    ["step", _condition, _test, str _repeat] call pictures_fnc_log;

    player setPosATL ai_away;
    ai_start = nil;
    ai_bullets = [];
    private _units = [];
    for "_i" from 0 to (SOLDIERS - 1) do { _units pushBack ([_i, _repeat] call ai_fnc_soldier) };
    uiSleep SETTLE_TIME;

    player setPosATL ai_spot;
    player setDir ai_dir;
    player setVelocity [0, 0, 0];
    private _known = { (_x knowsAbout player) > 0 } count _units;
    if ( _known > 0 ) then { ["ERROR", "soldiers knew the player before the test", str _known] call pictures_fnc_log };
    ai_start = time;
    if ( _test == "known" ) then { { (group _x) reveal [player, 4] } forEach _units };

    private _end = time + ([SEE_TIME, KNOWN_TIME] select (_test == "known"));
    while { time < _end } do {
        {
            if ( _x getVariable "ai_noticed" < 0 && { _x knowsAbout player > 0 } ) then { _x setVariable ["ai_noticed", time - ai_start] };
        } forEach _units;
        uiSleep 0.1;
    };

    {
        // something in the way would look like a blind soldier
        private _free = [player, "VIEW", _x] checkVisibility [eyePos _x, eyePos player];
        if ( _free < 0.5 ) then {
            ["check", "view blocked", str (_x getVariable "ai_distance"), str _forEachIndex] call pictures_fnc_log;
            continue
        };
        [
            "result", _condition, _test, str (_x getVariable "ai_distance"), str _repeat,
            (_x getVariable "ai_noticed") toFixed 2, (_x knowsAbout player) toFixed 2, (_x getVariable "ai_firstShot") toFixed 2,
            str (_x getVariable "ai_shots"), str (_x getVariable "ai_hits"),
            (_x skillFinal "spotDistance") toFixed 3, (_x skillFinal "aimingAccuracy") toFixed 3
        ] call pictures_fnc_log;
    } forEach _units;

    // what the player sees, with the soldiers in front
    if ( _picture ) then { ["ai-" + _condition] call pictures_fnc_shot };

    ai_start = nil;
    { private _group = group _x; deleteVehicle _x; deleteGroup _group } forEach _units;
    uiSleep 1;
};

[] spawn {
    call pictures_fnc_ready;
    setDate [2035, 6, 21, 10, 0];
    0 setFog 0;
    0 setRain 0;
    ([] call pictures_fnc_runway) params ["_spot", "_dir"];
    ai_spot = _spot;
    ai_dir = _dir;
    // behind nobody's sights, to the side of the runway
    private _away = [90, -90] apply { _spot getPos [1500, _dir + _x] } select { !surfaceIsWater _x };
    ai_away = if ( _away isEqualTo [] ) then { _spot getPos [1500, _dir + 90] } else { _away select 0 };

    // an enemy soldier. The script has turned off damage already
    private _group = createGroup [west, true];
    [player] joinSilent _group;
    player forceAddUniform "U_B_CombatUniform_mcam";
    player addVest "V_PlateCarrier1_rgr";
    player addWeapon "arifle_MX_F";
    player setUnitPos "UP";
    player switchCamera "INTERNAL";
    uiSleep 3;
    ["check", "side of the player", str side group player, "skill set to " + str SKILL] call pictures_fnc_log;

    {
        private _condition = _x;
        if ( _condition != "clear" ) then {
            if !( ["ai_" + _condition, 0, 1] call storm_core_fnc_handleRequest ) then { ["ERROR", "request failed", _condition] call pictures_fnc_log };
            uiSleep 10;
        };
        ["check", _condition, "fogParams " + str fogParams, "overcast " + (overcast toFixed 2)] call pictures_fnc_log;

        for "_repeat" from 0 to ((pictures_run get "repeats") - 1) do {
            [_condition, "see", _repeat, _repeat isEqualTo 0] call ai_fnc_test;
            [_condition, "known", _repeat, false] call ai_fnc_test;
        };

        if ( _condition != "clear" ) then {
            [0] call storm_core_fnc_stop;
            private _end = diag_tickTime + 20;
            waitUntil { isNil "storm_core_state" || { diag_tickTime > _end } };
            0 setFog 0;
            uiSleep 5;
        };
    } forEach ([[
        "clear",
        "Dynamic40_000", "Dynamic40_080", "Dynamic40_100", "Dynamic40_strong", "Dynamic40_zero", "Dynamic20_000", "Dynamic20_050", "Dynamic20_100",
        "Static70_000", "Static70_100", "Static50_000", "Static50_080", "Static50_100", "Static30_000", "Static30_050", "Static30_100"
    ]] call pictures_fnc_only);

    call pictures_fnc_done;
};
