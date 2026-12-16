#include "..\script_component.hpp"

/*
* Author: Zorn
* Returns the rain parameters of an effect preset for the command setRain.
*
* Arguments:
* 0: Effect preset, see storm_core_fnc_getPreset <HASHMAP>
*
* Return Value:
* 17 values. "" if the preset has no class RainParticles, so the parameters from before the storm are used <ARRAY, STRING>
*
* Example:
* [_preset] call storm_fx_weather_fnc_getRainParams
*
* Public: No
*/

params ["_preset"];

private _class = _preset getOrDefault ["rainparticles", ""];
if !( _class isEqualType createHashMap ) exitWith { "" };

// the order matters. The defaults are normal rain
[
    ["raindroptexture",   "a3\data_f\rainnormal_ca.paa"                 ],
    ["texdropcount",      4                                             ],
    ["minraindensity",    0.01                                          ],
    ["effectradius",      15                                            ],
    ["windcoef",          0.05                                          ],
    ["dropspeed",         25                                            ],
    ["rndspeed",          0.2                                           ],
    ["rnddir",            0.2                                           ],
    ["dropwidth",         0.04                                          ],
    ["dropheight",        0.8                                           ],
    ["dropcolor",         [0.101961, 0.101961, 0.101961, 0.101961]      ],
    ["lumsunfront",       0.1                                           ],
    ["lumsunback",        0.1                                           ],
    ["refractcoef",       0.5                                           ],
    ["refractsaturation", 0.3                                           ],
    ["snow",              0                                             ],
    ["dropcolorstrong",   0                                             ]
] apply {
    private _value = _class getOrDefault _x;

    // config has no booleans, but setRain needs them
    if ( (_x select 0) in ["snow", "dropcolorstrong"] ) then { _value = _value isEqualTo 1 };
    _value
}
