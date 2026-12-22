#define COMPONENT editor


// This is being used for the Addon's Name and can be "My Addon Template Framework"
#define COMPONENT_BEAUTIFIED Editor


#include "\zrn\storm\addons\main\script_mod.hpp"
#include "\zrn\storm\addons\main\script_macros.hpp"


// grid of the dialog, like the game's own dialogs. It depends on the UI size of the player
#define EDITOR_SIZE ((safezoneW / safezoneH) min 1.2)
#define EDITOR_W(num) (num * (EDITOR_SIZE / 40))
#define EDITOR_H(num) (num * ((EDITOR_SIZE / 1.2) / 25))
// size of the dialog in grid units, centred on the screen
#define EDITOR_COLUMNS 18
#define EDITOR_ROWS 19
#define EDITOR_X(num) (safezoneX + (safezoneW - EDITOR_W(EDITOR_COLUMNS)) / 2 + EDITOR_W(num))
#define EDITOR_Y(num) (safezoneY + (safezoneH - EDITOR_H(EDITOR_ROWS)) / 2 + EDITOR_H(num))

#define IDD_EDITOR 58200
#define IDC_EDITOR_BASE 58201
#define IDC_EDITOR_NAME 58202
#define IDC_EDITOR_INTENSITY 58203
#define IDC_EDITOR_INTENSITY_TEXT 58204
#define IDC_EDITOR_DURATION 58205
#define IDC_EDITOR_LIVE 58206
#define IDC_EDITOR_START 58207
#define IDC_EDITOR_APPLY 58208
#define IDC_EDITOR_STOP 58209
#define IDC_EDITOR_STATUS 58210
#define IDC_EDITOR_WARNINGS 58211

// seconds after the last change before Live sends it, and the transition it uses. Apply uses the same transition
#define LIVE_DELAY 3
#define LIVE_DURATION 3

// settings of the dialog in uiNamespace: they stay when it closes, and when the editor loads another terrain
#define EDITOR_SETTINGS QGVAR(settings)
