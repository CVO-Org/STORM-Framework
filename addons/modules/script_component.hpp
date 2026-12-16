#define COMPONENT modules


// This is being used for the Addon's Name and can be "My Addon Template Framework"
#define COMPONENT_BEAUTIFIED Modules


#include "\zrn\storm\addons\main\script_mod.hpp"
#include "\zrn\storm\addons\main\script_macros.hpp"


// the grid of the game's own Zeus dialogs. It depends on the UI size of the player
#define ZEUS_SIZE ((safezoneW / safezoneH) min 1.2)
#define ZEUS_W(num) (num * (ZEUS_SIZE / 40))
#define ZEUS_H(num) (num * ((ZEUS_SIZE / 1.2) / 25))

// content of the Zeus dialog
#define IDC_STORM_GROUP 58100
#define IDC_STORM_ACTION 58101
#define IDC_STORM_PRESET 58102
#define IDC_STORM_DURATION 58103
#define IDC_STORM_DURATION_EDIT 58104
#define IDC_STORM_INTENSITY 58105
#define IDC_STORM_INTENSITY_EDIT 58106
