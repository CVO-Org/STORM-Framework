#define COMPONENT modules


// This is being used for the Addon's Name and can be "My Addon Template Framework"
#define COMPONENT_BEAUTIFIED Modules


#include "\zrn\storm\addons\main\script_mod.hpp"
#include "\zrn\storm\addons\main\script_macros.hpp"


// the grid of the game's own Zeus dialogs. It depends on the UI size of the player
#define ZEUS_SIZE ((safeZoneW / safeZoneH) min 1.2)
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
#define IDC_STORM_WEATHER 58107
#define IDC_STORM_FOG 58108
#define IDC_STORM_AI_SKILL 58109
#define IDC_STORM_LIGHTNING 58110
#define IDC_STORM_MODIFIERS 58111
#define IDC_STORM_VIEW_DISTANCE 58112
#define IDC_STORM_WIND 58113

// check mark in the list of the modifiers
#define CHECK_ON "\a3\ui_f\data\gui\rsccommon\rsccheckbox\checkbox_checked_ca.paa"
#define CHECK_OFF "\a3\ui_f\data\gui\rsccommon\rsccheckbox\checkbox_unchecked_ca.paa"

// the grid of the attributes in Eden
#define EDEN_W(num) (num * (pixelW * pixelGrid * 0.5))
#define EDEN_H(num) (num * (pixelH * pixelGrid * 0.5))

// effects that can get another effect preset: attribute of the storm module, effect, control in the Zeus dialog
#define STORM_EFFECTS [["Weather", "weather", IDC_STORM_WEATHER], ["Wind", "wind", IDC_STORM_WIND], ["Fog", "fog", IDC_STORM_FOG], ["AiSkill", "ai_skill", IDC_STORM_AI_SKILL], ["Lightning", "lightning", IDC_STORM_LIGHTNING]]

// messages in the editor
// seconds. The default of the game is too short for these texts
#define MESSAGE_TIME 12
// orange
#define MESSAGE_WARNING 2
