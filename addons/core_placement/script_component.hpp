#define COMPONENT core_placement


// This is being used for the Addon's Name and can be "My Addon Template Framework"
#define COMPONENT_BEAUTIFIED Core Placement


#include "\zrn\storm\addons\main\script_mod.hpp"
#include "\zrn\storm\addons\main\script_macros.hpp"


// ID of the stored event that gives a late joiner the list of one type
#define JIP_ID(type) (format ["%1_%2", QGVAR(list), type])
