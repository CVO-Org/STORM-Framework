#include "..\script_component.hpp"

/*
* Author: Zorn
* Server: adds a flock to the record. The other machines don't know it until storm_fx_avifauna_fnc_publish.
*
* Notes:
* - A flock is a hashmap in storm_fx_avifauna_record, id -> flock:
*   "id", "kind" (lower case), "count" of birds, "seed" (its random number, for the calls and the paths),
*   "home" (the plant, object or position ASL it belongs to), "homePosition" (where the birds sit there, ASL),
*   "position" (where the flock sits now, or will sit after its flight, ASL), "flight" (empty while it sits),
*   "mood", "revision" (goes up with every value that is sent), "isPublic" (the other machines know it),
*   "isFixed" (set by a module or a script: it doesn't count for the limits), "timeNear" (when a player was near last).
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
    ["position",     _position],
    ["flight",       []],
    ["mood",         "calm"],
    ["revision",     0],
    ["isPublic",     false],
    ["isFixed",      _isFixed],
    ["timeNear",     CBA_missionTime]
];
GVAR(record) set [_id, _flock];

_flock
