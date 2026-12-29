#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: shows the fires near the camera, lets the light of a few of them flicker and puts out those that are no longer on the list.
* The flames of such a fire go out at once, the light and the smoke fade. Ends itself when nothing burns.
*
* Notes:
* - storm_sfx_fires_shown: [light or objNull, particle sources, kind of fire, brightness 0 to 1, position ASL] by position
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call storm_sfx_fires_fnc_clientTick
*
* Public: No
*/

private _camera = AGLToASL positionCameraToWorld [0, 0, 0];
private _wanted = createHashMap;
{
    _x params ["_position", "_kind"];
    if ( _camera vectorDistance _position > VIEW_DISTANCE ) then { continue };
    private _key = str _position;
    _wanted set [_key, true];
    if !( _key in GVAR(shown) ) then { GVAR(shown) set [_key, [_position, _kind] call FUNC(createFire)] };
} forEach GVAR(list);

// which of them get a light
private _order = [];
{
    _y params ["_light", "", "_kind", "", "_position"];
    if !( _x in _wanted ) then { continue };
    private _rank = _camera vectorDistance _position;
    if ( _kind isEqualTo FIRE_HIGH ) then { _rank = _rank / LIGHT_LARGE };
    if ( !isNull _light ) then { _rank = _rank / LIGHT_KEEP };
    _order pushBack [_rank, _x, _position];
} forEach GVAR(shown);
_order sort true;
// key of the fire with the light -> how bright, more for a group of fires
private _lit = createHashMap;
private _places = [];
{
    _x params ["", "_key", "_position"];
    private _near = _places findIf { (_x select 1) vectorDistance _position <= LIGHT_GROUP };
    if ( _near >= 0 ) then {
        private _nearKey = _places select _near select 0;
        _lit set [_nearKey, ((_lit get _nearKey) + LIGHT_GROUP_GAIN) min LIGHT_GROUP_MAX];
        continue;
    };
    if ( count _places >= LIGHT_LIMIT ) then { continue };
    _places pushBack [_key, _position];
    _lit set [_key, 1];
} forEach _order;

// over the keys, because the loop changes and removes entries. A copy of the hashmap would copy the entries too
{
    private _fire = GVAR(shown) get _x;
    _fire params ["_light", "_sources", "_kind", "_share", "_position"];
    private _isWanted = _x in _wanted;
    if ( !_isWanted && { _sources isNotEqualTo [] } ) then {
        deleteVehicle _sources;
        _fire set [1, []];
    };

    private _isLit = _x in _lit;
    if ( _isLit && { isNull _light } ) then {
        _light = [_position, _kind] call FUNC(createLight);
        _fire set [0, _light];
    };
    _share = ((_share + ([-1, 1] select _isLit) * CLIENT_TICK / FADE_TIME) max 0) min 1;
    _fire set [3, _share];
    if ( _share > 0 ) then {
        _light setLightIntensity (_share * (_lit getOrDefault [_x, 1]) * ([1500, 3000, 2500, 1500] select _kind) * (0.8 + random 0.4));
        continue;
    };

    if ( !isNull _light ) then { deleteVehicle _light };
    if ( !_isWanted ) then { GVAR(shown) deleteAt _x };
} forEach keys GVAR(shown);

if ( count GVAR(shown) > 0 || { GVAR(list) isNotEqualTo [] } ) exitWith {};

[GVAR(clientHandle)] call CBA_fnc_removePerFrameHandler;
GVAR(clientHandle) = nil;
GVAR(shown) = nil;
GVAR(list) = nil;
