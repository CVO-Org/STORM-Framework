#include "..\script_component.hpp"

// seconds: a flash, a short dark moment, then the bolt
#define FLASH_TIME 0.1
#define BOLT_START 0.15
#define BOLT_TIME 0.5

// seconds between two changes of the light while the bolt is there
#define FLICKER_INTERVAL 0.1

/*
* Author: Zorn
* Client: runs every frame during a strike, for less than a second. Shows the bolt, lets its light flicker and deletes both.
*
* Arguments:
* 0: Values of the strike <ARRAY>
*   0: Light <OBJECT>
*   1: Position ASL <ARRAY>
*   2: Class of the bolt <STRING>
*   3: Direction of the bolt <NUMBER>
*   4: Start of the current phase in diag_tickTime <NUMBER>
*   5: Bolt, objNull before it appears <OBJECT>
*   6: Next change of the light in diag_tickTime <NUMBER>
* 1: Handle of the per-frame handler <NUMBER>
*
* Return Value:
* None
*
* Example:
* [storm_sfx_lightning_fnc_flicker, 0, _strike] call CBA_fnc_addPerFrameHandler
*
* Public: No
*/

params ["_strike", "_handle"];
_strike params ["_light", "_position", "_class", "_direction", "_start", "_bolt", "_nextChange"];

private _time = diag_tickTime - _start;
// a game that was saved during the strike: the clock has started anew
if ( _time < 0 ) exitWith {
    _strike set [4, diag_tickTime];
    _strike set [6, 0];
};

if ( isNull _bolt ) exitWith {
    if ( _time >= FLASH_TIME ) then { _light setLightBrightness 0 };
    if ( _time < BOLT_START ) exitWith {};

    _bolt = _class createVehicleLocal [0, 0, 0];
    _bolt setDir _direction;
    // The bolt touches the ground up to 40 m beside the middle of its model. setPosASL would put the middle at the strike.
    // setPos would be right, but not on a roof
    _bolt setPosWorld (_position vectorAdd (_bolt vectorModelToWorld boundingCenter _bolt));

    // its time starts now, so a long frame can't skip it
    _strike set [4, diag_tickTime];
    _strike set [5, _bolt];
};

if ( _time >= BOLT_TIME ) exitWith {
    deleteVehicle _bolt;
    deleteVehicle _light;
    [_handle] call CBA_fnc_removePerFrameHandler;
};

if ( diag_tickTime < _nextChange ) exitWith {};
_light setLightBrightness (100 + random 100);
_strike set [6, diag_tickTime + FLICKER_INTERVAL];
