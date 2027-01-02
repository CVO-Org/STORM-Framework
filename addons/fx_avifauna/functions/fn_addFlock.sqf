#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: adds a flock to the record. The other machines don't know it until storm_fx_avifauna_fnc_publish.
*
* Notes:
* - A flock is a hashmap in storm_fx_avifauna_record, id -> flock:
*   "id", "kind" (lower case), "count" of birds, "seed" (its random number, for the calls and the paths),
*   "home" (the plant, object or position ASL it belongs to), "homePosition" (where the birds sit there, ASL),
*   "place" (what it sits on now or will sit on after its flight), "position" (where the birds sit there, ASL),
*   "flight" (empty while it sits, see storm_fx_avifauna_fnc_takeOff), "level" (0 at home, 2 nearby, 3 at a retreat, 4 gone),
*   "fright" ([points, time when they were counted], see storm_fx_avifauna_fnc_getFright),
*   "mood", "timeMood" (when it gets calm again), "timeReaction" (until when nothing makes it take off again),
*   "timeMove" (when it moves to another plant by itself), "habits" (what it got used to, cause -> times),
*   "revision" (goes up with every value that is sent), "isPublic" (the other machines know it),
*   "isHidden" (it flies without being shown, because too many flocks are in the air),
*   "isNear" (a player was near it in the last run of the server),
*   "isFixed" (set by a module or a script: it doesn't count for the limits), "timeNear" (when a player was near last),
*   "isTame" (used to noise: vehicles, aircraft and far shots never frighten it, see storm_fx_avifauna_fnc_frighten),
*   "isRemoved" (it flies away for good, and is deleted when it is gone, see storm_fx_avifauna_fnc_deleteFlock),
*   "helpers" (the module or the object of a script that it goes with when that is deleted, in an array, or empty).
* - The number of birds follows the height of what they sit on, between countMin and countMax of the kind.
*
* Arguments:
* 0: Kind of flock, see CfgStorm_Avifauna >> Kinds <STRING>
* 1: Home: plant, object or position ASL <OBJECT, ARRAY>
* 2: [where the birds sit ASL, height of the home in metres], see storm_fx_avifauna_fnc_getPerch <ARRAY>
* 3: Set by a module or a script <BOOL> (default: false)
*
* Return Value:
* The flock <HASHMAP>
*
* Example:
* ["group", _tree, [_tree] call storm_fx_avifauna_fnc_getPerch] call storm_fx_avifauna_fnc_addFlock
*
* Public: No
*/

params ["_kind", "_home", "_perch", ["_isFixed", false]];
_perch params ["_position", "_height"];

_kind = toLowerANSI _kind;
private _config = ([] call FUNC(getConfig)) get "kinds" get _kind;

private _countMin = _config get "countmin";
private _countMax = _config get "countmax";
private _count = _countMin;
if ( _countMax > _countMin ) then {
    _count = round linearConversion [_config get "heightmin", (_config get "heightmax") max ((_config get "heightmin") + 1), _height, _countMin, _countMax, true];
};

private _id = GETMGVAR(lastId,0) + 1;
GVAR(lastId) = _id;

private _flock = createHashMapFromArray [
    ["id",           _id],
    ["kind",         _kind],
    ["count",        _count],
    ["seed",         floor random SEED_COUNT],
    ["home",         _home],
    ["homePosition", _position],
    ["place",        _home],
    ["position",     _position],
    ["flight",       []],
    ["level",        0],
    ["fright",       [0, 0]],
    ["mood",         "calm"],
    ["timeMood",     0],
    ["timeReaction", 0],
    ["timeMove",     CBA_missionTime + ([_config] call FUNC(getMoveTime))],
    ["habits",       createHashMap],
    ["revision",     0],
    ["isPublic",     false],
    ["isNear",       false],
    ["isHidden",     false],
    ["isFixed",      _isFixed],
    ["timeNear",     CBA_missionTime],
    ["isTame",       false],
    ["isRemoved",    false],
    ["helpers",      []]
];
GVAR(record) set [_id, _flock];

_flock
