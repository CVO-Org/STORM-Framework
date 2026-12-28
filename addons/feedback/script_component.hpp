#define COMPONENT feedback


// This is being used for the Addon's Name and can be "My Addon Template Framework"
#define COMPONENT_BEAUTIFIED Feedback


#include "\zrn\storm\addons\main\script_mod.hpp"
#include "\zrn\storm\addons\main\script_macros.hpp"


#define IDD_DIALOG 77100
#define IDD_LIST 77101

// Settings of the list in uiNamespace: they stay when the scenario loads another terrain
#define GET_HOUR (uiNamespace getVariable [QGVAR(hour), 10])
// 0: clouds of the mission, 1: those of the storm at 100 %, at once
#define GET_CLOUDS (uiNamespace getVariable [QGVAR(clouds), 1])
