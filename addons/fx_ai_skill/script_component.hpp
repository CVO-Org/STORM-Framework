#define COMPONENT fx_ai_skill


// This is being used for the Addon's Name and can be "My Addon Template Framework"
#define COMPONENT_BEAUTIFIED FX AI Skill


#include "\zrn\storm\addons\main\script_mod.hpp"
#include "\zrn\storm\addons\main\script_macros.hpp"


// All lists of skills and factors in this addon have this order.
// "general" has to stay first: it can change the others in the game, so it is set before them
#define SUB_SKILLS ["general", "courage", "aimingAccuracy", "aimingShake", "aimingSpeed", "commanding", "spotDistance", "spotTime", "reloadSpeed"]
