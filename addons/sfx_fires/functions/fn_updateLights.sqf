#include "..\script_component.hpp"

/*
* Author: Zorn
* Client, in every run of the loop: gives a few of the fires a light, lets it flicker, and fades it in and out.
*
* Notes:
* - storm_sfx_fires_lights holds the lights: key of the place -> [light, kind of fire, brightness 0 to 1]. A light outlives its fire
*   by the seconds it needs to fade, so they are not part of what core_placement shows. Without a light the variable is gone.
*
* Arguments:
* 0: Fires that are shown: key of the place -> [[position ASL, kind of fire], particle sources] <HASHMAP>
*
* Return Value:
* There is a light, so the loop has to go on <BOOL>
*
* Example:
* [createHashMap] call storm_sfx_fires_fnc_updateLights
*
* Public: No
*/

params ["_shown"];

private _lights = GETMGVAR(lights,createHashMap);
private _camera = AGLToASL positionCameraToWorld [0, 0, 0];

// which of them get a light
private _order = [];
{
    (_y select 0) params ["_position", "_kind"];
    private _rank = _camera vectorDistance _position;
    if ( _kind isEqualTo FIRE_HIGH ) then { _rank = _rank / LIGHT_LARGE };
    if ( _x in _lights ) then { _rank = _rank / LIGHT_KEEP };
    _order pushBack [_rank, _x, _position];
} forEach _shown;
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

{
    if ( _x in _lights ) then { continue };
    ((_shown get _x) select 0) params ["_position", "_kind"];
    _lights set [_x, [[_position, _kind] call FUNC(createLight), _kind, 0]];
} forEach keys _lit;

// over the keys, because the loop removes entries
{
    private _entry = _lights get _x;
    _entry params ["_light", "_kind", "_brightness"];
    _brightness = (_brightness + ([-1, 1] select (_x in _lit)) * CLIENT_TICK / FADE_TIME) min 1;
    if ( _brightness <= 0 ) then {
        deleteVehicle _light;
        _lights deleteAt _x;
        continue;
    };
    _entry set [2, _brightness];
    _light setLightIntensity (_brightness * (_lit getOrDefault [_x, 1]) * ([1500, 3000, 2500, 1500] select _kind) * (0.8 + random 0.4));
} forEach keys _lights;

if ( count _lights isEqualTo 0 ) exitWith {
    GVAR(lights) = nil;
    false
};

GVAR(lights) = _lights;
true
