#define COMPONENT dev


// This is being used for the Addon's Name and can be "My Addon Template Framework"
#define COMPONENT_BEAUTIFIED Dev


#include "\zrn\storm\addons\main\script_mod.hpp"
#include "\zrn\storm\addons\main\script_macros.hpp"


// size of the dialog in grid units, centred on the screen
#define EDITOR_COLUMNS 48
#define EDITOR_ROWS 19
// grid of the dialog, like the game's own dialogs. It depends on the UI size of the player: with the largest one, the dialog would be
// wider than the screen
#define EDITOR_SIZE ((safeZoneW / safeZoneH) min 1.2 min (safeZoneW * 40 / EDITOR_COLUMNS))
#define EDITOR_W(num) (num * (EDITOR_SIZE / 40))
#define EDITOR_H(num) (num * ((EDITOR_SIZE / 1.2) / 25))
#define EDITOR_X(num) (safeZoneX + (safeZoneW - EDITOR_W(EDITOR_COLUMNS)) / 2 + EDITOR_W(num))
#define EDITOR_Y(num) (safeZoneY + (safeZoneH - EDITOR_H(EDITOR_ROWS)) / 2 + EDITOR_H(num))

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

// effects area
#define IDC_EDITOR_EFFECTS 58220
#define IDC_EDITOR_EFFECT_TITLE 58221
#define IDC_EDITOR_PRESET 58222
#define IDC_EDITOR_PRESET_LIST 58223
#define IDC_EDITOR_PRESET_ADD 58224
#define IDC_EDITOR_PRESET_REMOVE 58225
#define IDC_EDITOR_COEF 58226
#define IDC_EDITOR_COEF_TEXT 58227
#define IDC_EDITOR_RESET_ALL 58228
#define IDC_EDITOR_VALUES 58229
#define IDC_EDITOR_VALUES_TITLE 58230
#define IDC_EDITOR_EFFECTS_LABEL 58231
#define IDC_EDITOR_COEF_LABEL 58232
// all of the effects area, shown with its tab
#define IDCS_EFFECTS [58220, 58221, 58222, 58223, 58224, 58225, 58226, 58227, 58228, 58229, 58230, 58231, 58232]

// tabs
#define IDC_EDITOR_TAB_EFFECTS 58235
#define IDC_EDITOR_TAB_LIBRARY 58236
#define IDC_EDITOR_TAB_PLACE 58237

// time, place and weather
#define IDC_EDITOR_DATE 58260
#define IDC_EDITOR_TIME 58261
#define IDC_EDITOR_TIME_TEXT 58262
#define IDC_EDITOR_TIMES 58263
#define IDC_EDITOR_SPOTS 58264
#define IDC_EDITOR_TELEPORT 58265
#define IDC_EDITOR_MAPCLICK 58266
#define IDC_EDITOR_WEATHERS 58267
#define IDC_EDITOR_WEATHER_APPLY 58268
#define IDC_EDITOR_WEATHER_TAKE 58269
#define IDC_EDITOR_WEATHER_RESET 58270
#define IDC_EDITOR_WEATHER_TEXT 58271
#define IDC_EDITOR_PLACE_LABEL_DATE 58272
#define IDC_EDITOR_PLACE_LABEL_TIME 58273
#define IDC_EDITOR_PLACE_LABEL_TIMES 58274
#define IDC_EDITOR_PLACE_LABEL_SPOTS 58275
#define IDC_EDITOR_PLACE_LABEL_WEATHER 58276
#define IDC_EDITOR_TERRAINS 58277
#define IDC_EDITOR_TERRAIN_LOAD 58278
#define IDC_EDITOR_PLACE_LABEL_TERRAIN 58279
#define IDCS_PLACE [58260, 58261, 58262, 58263, 58264, 58265, 58266, 58267, 58268, 58269, 58270, 58271, 58272, 58273, 58274, 58275, 58276, 58277, 58278, 58279]

// library
#define IDC_EDITOR_LIB_LIST 58240
#define IDC_EDITOR_LIB_SAVE 58241
#define IDC_EDITOR_LIB_LOAD 58242
#define IDC_EDITOR_LIB_DUPLICATE 58243
#define IDC_EDITOR_LIB_RENAME 58244
#define IDC_EDITOR_LIB_DELETE 58245
#define IDC_EDITOR_LIB_EXPORT_CONFIG 58246
#define IDC_EDITOR_LIB_EXPORT_TEXT 58247
#define IDC_EDITOR_LIB_EXPORT_ALL 58248
#define IDC_EDITOR_LIB_IMPORT 58249
#define IDC_EDITOR_LIB_PREFIX_LABEL 58250
#define IDC_EDITOR_LIB_PREFIX 58251
#define IDC_EDITOR_LIB_TEXT 58252
#define IDC_EDITOR_LIB_TEXT_LABEL 58253
#define IDC_EDITOR_LIB_NEW 58254
#define IDCS_LIBRARY [58240, 58241, 58242, 58243, 58244, 58245, 58246, 58247, 58248, 58249, 58250, 58251, 58252, 58253, 58254]

// format of the entries of the library and of the editor text. No migration before 1.0: another version isn't loaded
#define LIBRARY_VERSION 1
// variable in profileNamespace. The autotest uses another one through storm_dev_editor_libraryVariable
#define LIBRARY_VARIABLE (missionNamespace getVariable [QGVAR(editor_libraryVariable), QGVAR(editor_presets)])

// rows of the values, inside IDC_EDITOR_VALUES
#define ROW_H 1.1
// as in the core
#define COEF_MAX 1.5

// seconds after the last change before Live sends it, and the transition it uses. Apply uses the same transition
#define LIVE_DELAY 3
#define LIVE_DURATION 3

// settings of the dialog in uiNamespace: they stay when it closes, and when the editor loads another terrain
#define EDITOR_SETTINGS QGVAR(editor_settings)


// feedback scenario
#define IDD_DIALOG 77100
#define IDD_LIST 77101

// Settings of the list in uiNamespace: they stay when the scenario loads another terrain
#define GET_HOUR (uiNamespace getVariable [QGVAR(feedback_hour), 10])
// 0: clouds of the mission, 1: those of the storm at 100 %, at once
#define GET_CLOUDS (uiNamespace getVariable [QGVAR(feedback_clouds), 1])
