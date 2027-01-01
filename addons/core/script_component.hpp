#define COMPONENT core


// This is being used for the Addon's Name and can be "My Addon Template Framework"
#define COMPONENT_BEAUTIFIED Core


#include "\zrn\storm\addons\main\script_mod.hpp"
#include "\zrn\storm\addons\main\script_macros.hpp"


// Fog in metres, for storm_core_fnc_getVisibility and storm_core_fnc_getFogParams. Measured in pictures of black and grey plates, see "Fog"
// in extras/design/WEATHER-ENGINE.md: sight = FOG_DEPTH / density, there 10 % of the contrast is left. On terrains with a thin fog, like
// Livonia, one sees a bit further than that
#define FOG_DEPTH(var1) ([0.8, 1] select ((var1) < 0.02))
// fogBeta0Max of a terrain that has none
#define FOG_BETA_DEFAULT 0.05
// the density of value 1
#define FOG_RANGE (exp 4 - 1)
// metres, the same as no fog
#define FOG_CLEAR 20000


// Storms
// the highest coefficient of an effect or a modifier
#define COEF_MAX 1.5
// what a storm has besides the properties of its effects
#define STORM_META ["classname", "scope", "displayname", "description", "modifiers", "addedfrom", "index"]
