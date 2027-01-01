// Dialog of the preset editor (#141): the storm area on the left, the effects on the right. Time and place and the library follow
class RscText;
class RscStructuredText;
class RscCombo;
class RscEdit;
class RscXSliderH;
class RscCheckBox;
class RscButtonMenu;
class RscListBox;
class RscControlsGroup;

class GVAR(editor_Dialog) {
    idd = IDD_EDITOR;
    movingEnable = 0;
    onLoad = QUOTE(_this call FUNC(editor_onLoad));
    onUnload = QUOTE(_this call FUNC(editor_onUnload));

    class ControlsBackground {
        class Background: RscText {
            idc = -1;
            x = QUOTE(EDITOR_X(0));
            y = QUOTE(EDITOR_Y(0));
            w = QUOTE(EDITOR_W(EDITOR_COLUMNS));
            h = QUOTE(EDITOR_H(EDITOR_ROWS));
            colorBackground[] = {0.08, 0.09, 0.1, 0.92};
        };
        class Title: RscText {
            idc = -1;
            text = CSTRING(editor_title);
            x = QUOTE(EDITOR_X(0));
            y = QUOTE(EDITOR_Y(0));
            w = QUOTE(EDITOR_W(EDITOR_COLUMNS));
            h = QUOTE(EDITOR_H(1.2));
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.13])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.54])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.21])", 1};
        };
    };

    class Controls {
        class BaseLabel: RscText {
            idc = -1;
            text = CSTRING(editor_base);
            tooltip = CSTRING(editor_base_desc);
            x = QUOTE(EDITOR_X(0.5));
            y = QUOTE(EDITOR_Y(1.7));
            w = QUOTE(EDITOR_W(6));
            h = QUOTE(EDITOR_H(1));
        };
        class Base: RscCombo {
            idc = IDC_EDITOR_BASE;
            x = QUOTE(EDITOR_X(6.5));
            y = QUOTE(EDITOR_Y(1.7));
            w = QUOTE(EDITOR_W(11));
            h = QUOTE(EDITOR_H(1));
            onLBSelChanged = QUOTE([ARR_2('base',(_this select 0) lbData (_this select 1))] call FUNC(editor_changed));
        };

        class NameLabel: BaseLabel {
            text = CSTRING(editor_name);
            tooltip = CSTRING(editor_name_desc);
            y = QUOTE(EDITOR_Y(2.9));
        };
        class Name: RscEdit {
            idc = IDC_EDITOR_NAME;
            x = QUOTE(EDITOR_X(6.5));
            y = QUOTE(EDITOR_Y(2.9));
            w = QUOTE(EDITOR_W(11));
            h = QUOTE(EDITOR_H(1));
            colorBackground[] = {0, 0, 0, 0.5};
            onKillFocus = QUOTE([ARR_2('name',ctrlText (_this select 0))] call FUNC(editor_changed));
        };

        class IntensityLabel: BaseLabel {
            text = CSTRING(editor_intensity);
            tooltip = CSTRING(editor_intensity_desc);
            y = QUOTE(EDITOR_Y(4.1));
        };
        class Intensity: RscXSliderH {
            idc = IDC_EDITOR_INTENSITY;
            x = QUOTE(EDITOR_X(6.5));
            y = QUOTE(EDITOR_Y(4.1));
            w = QUOTE(EDITOR_W(8.5));
            h = QUOTE(EDITOR_H(1));
            sliderRange[] = {0, 1};
            sliderStep = 0.05;
            lineSize = 0.05;
            onSliderPosChanged = QUOTE([ARR_2('intensity',(round ((_this select 1) * 20)) / 20)] call FUNC(editor_changed));
        };
        class IntensityText: RscText {
            idc = IDC_EDITOR_INTENSITY_TEXT;
            style = 1;
            x = QUOTE(EDITOR_X(15.2));
            y = QUOTE(EDITOR_Y(4.1));
            w = QUOTE(EDITOR_W(2.3));
            h = QUOTE(EDITOR_H(1));
        };

        class DurationLabel: BaseLabel {
            text = CSTRING(editor_duration);
            tooltip = CSTRING(editor_duration_desc);
            y = QUOTE(EDITOR_Y(5.3));
        };
        class Duration: Name {
            idc = IDC_EDITOR_DURATION;
            w = QUOTE(EDITOR_W(4));
            y = QUOTE(EDITOR_Y(5.3));
            onKillFocus = QUOTE([ARR_2('duration',ctrlText (_this select 0))] call FUNC(editor_changed));
        };

        class Live: RscCheckBox {
            idc = IDC_EDITOR_LIVE;
            x = QUOTE(EDITOR_X(0.5));
            y = QUOTE(EDITOR_Y(6.6));
            w = QUOTE(EDITOR_W(1));
            h = QUOTE(EDITOR_H(1));
            tooltip = CSTRING(editor_live_desc);
            onCheckedChanged = QUOTE([ARR_2('live',(_this select 1) isEqualTo 1)] call FUNC(editor_changed));
        };
        class LiveLabel: BaseLabel {
            text = CSTRING(editor_live);
            tooltip = CSTRING(editor_live_desc);
            x = QUOTE(EDITOR_X(1.6));
            y = QUOTE(EDITOR_Y(6.6));
            w = QUOTE(EDITOR_W(15.9));
        };

        class Start: RscButtonMenu {
            idc = IDC_EDITOR_START;
            text = CSTRING(editor_start);
            tooltip = CSTRING(editor_start_desc);
            x = QUOTE(EDITOR_X(0.5));
            y = QUOTE(EDITOR_Y(8));
            w = QUOTE(EDITOR_W(5.5));
            h = QUOTE(EDITOR_H(1));
            onButtonClick = QUOTE(['start'] call FUNC(editor_request));
        };
        class Apply: Start {
            idc = IDC_EDITOR_APPLY;
            text = CSTRING(editor_apply);
            tooltip = CSTRING(editor_apply_desc);
            x = QUOTE(EDITOR_X(6.25));
            onButtonClick = QUOTE(['apply'] call FUNC(editor_request));
        };
        class Stop: Start {
            idc = IDC_EDITOR_STOP;
            text = CSTRING(editor_stop);
            tooltip = CSTRING(editor_stop_desc);
            x = QUOTE(EDITOR_X(12));
            onButtonClick = QUOTE(['stop'] call FUNC(editor_request));
        };

        class StatusLabel: BaseLabel {
            text = CSTRING(editor_status);
            y = QUOTE(EDITOR_Y(9.5));
            w = QUOTE(EDITOR_W(17));
        };
        class Status: RscStructuredText {
            idc = IDC_EDITOR_STATUS;
            x = QUOTE(EDITOR_X(0.5));
            y = QUOTE(EDITOR_Y(10.5));
            w = QUOTE(EDITOR_W(17));
            h = QUOTE(EDITOR_H(2.2));
            colorBackground[] = {0, 0, 0, 0.4};
        };
        class Warnings: Status {
            idc = IDC_EDITOR_WARNINGS;
            y = QUOTE(EDITOR_Y(12.9));
            h = QUOTE(EDITOR_H(4.6));
            colorBackground[] = {0.17, 0.14, 0.09, 0.6};
        };

        // --- Effects
        class EffectsLabel: BaseLabel {
            idc = IDC_EDITOR_EFFECTS_LABEL;
            text = CSTRING(editor_effects);
            x = QUOTE(EDITOR_X(18.5));
            y = QUOTE(EDITOR_Y(1.7));
            w = QUOTE(EDITOR_W(9));
        };
        class Effects: RscListBox {
            idc = IDC_EDITOR_EFFECTS;
            x = QUOTE(EDITOR_X(18.5));
            y = QUOTE(EDITOR_Y(2.9));
            w = QUOTE(EDITOR_W(9));
            h = QUOTE(EDITOR_H(14.6));
            colorBackground[] = {0, 0, 0, 0.4};
            onLBSelChanged = QUOTE([ARR_2('effect',(_this select 0) lbData (_this select 1))] call FUNC(editor_changed));
        };

        class EffectTitle: RscText {
            idc = IDC_EDITOR_EFFECT_TITLE;
            x = QUOTE(EDITOR_X(28));
            y = QUOTE(EDITOR_Y(1.7));
            w = QUOTE(EDITOR_W(19.5));
            h = QUOTE(EDITOR_H(1));
        };
        // exclusive effects: one preset
        class Preset: RscCombo {
            idc = IDC_EDITOR_PRESET;
            x = QUOTE(EDITOR_X(28));
            y = QUOTE(EDITOR_Y(2.9));
            w = QUOTE(EDITOR_W(19.5));
            h = QUOTE(EDITOR_H(1));
            onLBSelChanged = QUOTE([ARR_2('preset',(_this select 0) lbData (_this select 1))] call FUNC(editor_changePresets));
        };
        // stackable effects: a list
        class PresetList: RscListBox {
            idc = IDC_EDITOR_PRESET_LIST;
            x = QUOTE(EDITOR_X(28));
            y = QUOTE(EDITOR_Y(2.9));
            w = QUOTE(EDITOR_W(19.5));
            h = QUOTE(EDITOR_H(3));
            colorBackground[] = {0, 0, 0, 0.4};
            onLBSelChanged = QUOTE([ARR_2('select',(_this select 0) lbData (_this select 1))] call FUNC(editor_changePresets));
        };
        class PresetAdd: RscCombo {
            idc = IDC_EDITOR_PRESET_ADD;
            x = QUOTE(EDITOR_X(28));
            y = QUOTE(EDITOR_Y(6));
            w = QUOTE(EDITOR_W(14));
            h = QUOTE(EDITOR_H(1));
            onLBSelChanged = QUOTE([ARR_2('add',(_this select 0) lbData (_this select 1))] call FUNC(editor_changePresets));
        };
        class PresetRemove: Start {
            idc = IDC_EDITOR_PRESET_REMOVE;
            text = CSTRING(editor_remove);
            tooltip = CSTRING(editor_remove_desc);
            x = QUOTE(EDITOR_X(42.2));
            y = QUOTE(EDITOR_Y(6));
            w = QUOTE(EDITOR_W(5.3));
            onButtonClick = QUOTE([ARR_2('remove','')] call FUNC(editor_changePresets));
        };

        class CoefLabel: BaseLabel {
            idc = IDC_EDITOR_COEF_LABEL;
            text = CSTRING(editor_coef);
            tooltip = CSTRING(editor_coef_desc);
            x = QUOTE(EDITOR_X(28));
            y = QUOTE(EDITOR_Y(7.3));
            w = QUOTE(EDITOR_W(5));
        };
        class Coef: Intensity {
            idc = IDC_EDITOR_COEF;
            x = QUOTE(EDITOR_X(33));
            y = QUOTE(EDITOR_Y(7.3));
            w = QUOTE(EDITOR_W(11));
            sliderRange[] = {0, COEF_MAX};
            onSliderPosChanged = QUOTE([ARR_2('coef',(round ((_this select 1) * 20)) / 20)] call FUNC(editor_changePresets));
        };
        class CoefText: IntensityText {
            idc = IDC_EDITOR_COEF_TEXT;
            x = QUOTE(EDITOR_X(44.2));
            y = QUOTE(EDITOR_Y(7.3));
            w = QUOTE(EDITOR_W(3.3));
        };

        class ValuesTitle: BaseLabel {
            idc = IDC_EDITOR_VALUES_TITLE;
            text = "";
            x = QUOTE(EDITOR_X(28));
            y = QUOTE(EDITOR_Y(8.6));
            w = QUOTE(EDITOR_W(13.5));
        };
        class ResetAll: Start {
            idc = IDC_EDITOR_RESET_ALL;
            text = CSTRING(editor_resetAll);
            tooltip = CSTRING(editor_resetAll_desc);
            x = QUOTE(EDITOR_X(41.7));
            y = QUOTE(EDITOR_Y(8.6));
            w = QUOTE(EDITOR_W(5.8));
            onButtonClick = QUOTE([] call FUNC(editor_resetValues));
        };
        // one row per value, made by storm_dev_fnc_editor_showEffect
        class Values: RscControlsGroup {
            idc = IDC_EDITOR_VALUES;
            x = QUOTE(EDITOR_X(28));
            y = QUOTE(EDITOR_Y(9.8));
            w = QUOTE(EDITOR_W(19.5));
            h = QUOTE(EDITOR_H(7.7));
            class controls {};
        };

        // --- Tabs, in the title bar
        class TabEffects: Start {
            idc = IDC_EDITOR_TAB_EFFECTS;
            text = CSTRING(editor_effects);
            tooltip = "";
            x = QUOTE(EDITOR_X(21.6));
            y = QUOTE(EDITOR_Y(0.1));
            w = QUOTE(EDITOR_W(8.5));
            onButtonClick = QUOTE([ARR_2(ctrlParent (_this select 0),'effects')] call FUNC(editor_showTab));
        };
        class TabLibrary: TabEffects {
            idc = IDC_EDITOR_TAB_LIBRARY;
            text = CSTRING(editor_library);
            x = QUOTE(EDITOR_X(30.3));
            onButtonClick = QUOTE([ARR_2(ctrlParent (_this select 0),'library')] call FUNC(editor_showTab));
        };
        class TabPlace: TabEffects {
            idc = IDC_EDITOR_TAB_PLACE;
            text = CSTRING(editor_place);
            x = QUOTE(EDITOR_X(39));
            onButtonClick = QUOTE([ARR_2(ctrlParent (_this select 0),'place')] call FUNC(editor_showTab));
        };

        // --- Time, place and weather
        class PlaceDateLabel: BaseLabel {
            idc = IDC_EDITOR_PLACE_LABEL_DATE;
            text = CSTRING(editor_date);
            tooltip = CSTRING(editor_date_desc);
            x = QUOTE(EDITOR_X(18.5));
            y = QUOTE(EDITOR_Y(1.7));
            w = QUOTE(EDITOR_W(5.5));
        };
        class PlaceDate: Name {
            idc = IDC_EDITOR_DATE;
            tooltip = CSTRING(editor_date_desc);
            x = QUOTE(EDITOR_X(24.2));
            y = QUOTE(EDITOR_Y(1.7));
            w = QUOTE(EDITOR_W(8));
            onKillFocus = QUOTE([ARR_2('date',ctrlText (_this select 0))] call FUNC(editor_place));
        };
        class PlaceTimeLabel: PlaceDateLabel {
            idc = IDC_EDITOR_PLACE_LABEL_TIME;
            text = CSTRING(editor_time);
            tooltip = CSTRING(editor_time_desc);
            y = QUOTE(EDITOR_Y(2.9));
        };
        class PlaceTime: Intensity {
            idc = IDC_EDITOR_TIME;
            tooltip = CSTRING(editor_time_desc);
            x = QUOTE(EDITOR_X(24.2));
            y = QUOTE(EDITOR_Y(2.9));
            w = QUOTE(EDITOR_W(17));
            sliderRange[] = {0, 23.75};
            sliderPosition = 12;
            lineSize = 0.25;
            sliderStep = 0.25;
            onSliderPosChanged = QUOTE([ARR_2('time',(round ((_this select 1) * 4)) / 4)] call FUNC(editor_place));
        };
        class PlaceTimeText: IntensityText {
            idc = IDC_EDITOR_TIME_TEXT;
            x = QUOTE(EDITOR_X(41.7));
            y = QUOTE(EDITOR_Y(2.9));
            w = QUOTE(EDITOR_W(5.8));
        };
        class PlaceTimesLabel: PlaceDateLabel {
            idc = IDC_EDITOR_PLACE_LABEL_TIMES;
            text = CSTRING(editor_times);
            tooltip = CSTRING(editor_times_desc);
            y = QUOTE(EDITOR_Y(4.1));
        };
        class PlaceTimes: Base {
            idc = IDC_EDITOR_TIMES;
            tooltip = CSTRING(editor_times_desc);
            x = QUOTE(EDITOR_X(24.2));
            y = QUOTE(EDITOR_Y(4.1));
            w = QUOTE(EDITOR_W(17));
            onLBSelChanged = QUOTE([ARR_2('times',(_this select 0) lbData (_this select 1))] call FUNC(editor_place));
        };
        class PlaceSpotsLabel: PlaceDateLabel {
            idc = IDC_EDITOR_PLACE_LABEL_SPOTS;
            text = CSTRING(editor_spots);
            tooltip = CSTRING(editor_spots_desc);
            y = QUOTE(EDITOR_Y(5.9));
        };
        class PlaceSpots: PlaceTimes {
            idc = IDC_EDITOR_SPOTS;
            tooltip = CSTRING(editor_spots_desc);
            y = QUOTE(EDITOR_Y(5.9));
            w = QUOTE(EDITOR_W(12));
            onLBSelChanged = "";
        };
        class PlaceTeleport: Start {
            idc = IDC_EDITOR_TELEPORT;
            text = CSTRING(editor_teleport);
            tooltip = CSTRING(editor_teleport_desc);
            x = QUOTE(EDITOR_X(36.5));
            y = QUOTE(EDITOR_Y(5.9));
            w = QUOTE(EDITOR_W(5.3));
            onButtonClick = QUOTE([ARR_2('teleport','')] call FUNC(editor_place));
        };
        class PlaceMapClick: PlaceTeleport {
            idc = IDC_EDITOR_MAPCLICK;
            text = CSTRING(editor_mapClick);
            tooltip = CSTRING(editor_mapClick_desc);
            x = QUOTE(EDITOR_X(42.2));
            onButtonClick = QUOTE([true] call FUNC(editor_mapClick));
        };
        class PlaceWeatherLabel: PlaceDateLabel {
            idc = IDC_EDITOR_PLACE_LABEL_WEATHER;
            text = CSTRING(editor_weather);
            tooltip = CSTRING(editor_weather_desc);
            y = QUOTE(EDITOR_Y(7.7));
        };
        class PlaceWeathers: PlaceSpots {
            idc = IDC_EDITOR_WEATHERS;
            tooltip = CSTRING(editor_weather_desc);
            y = QUOTE(EDITOR_Y(7.7));
        };
        class PlaceWeatherApply: PlaceTeleport {
            idc = IDC_EDITOR_WEATHER_APPLY;
            text = CSTRING(editor_weather_apply);
            tooltip = CSTRING(editor_weather_apply_desc);
            y = QUOTE(EDITOR_Y(7.7));
            onButtonClick = QUOTE([ARR_2('weatherApply','')] call FUNC(editor_place));
        };
        class PlaceWeatherTake: PlaceTeleport {
            idc = IDC_EDITOR_WEATHER_TAKE;
            text = CSTRING(editor_weather_take);
            tooltip = CSTRING(editor_weather_take_desc);
            x = QUOTE(EDITOR_X(24.2));
            y = QUOTE(EDITOR_Y(8.9));
            w = QUOTE(EDITOR_W(11.5));
            onButtonClick = QUOTE([ARR_2('weatherTake','')] call FUNC(editor_place));
        };
        class PlaceWeatherReset: PlaceWeatherTake {
            idc = IDC_EDITOR_WEATHER_RESET;
            text = CSTRING(editor_weather_reset);
            tooltip = CSTRING(editor_weather_reset_desc);
            x = QUOTE(EDITOR_X(36));
            onButtonClick = QUOTE([ARR_2('weatherReset','')] call FUNC(editor_place));
        };
        class PlaceWeatherText: Status {
            idc = IDC_EDITOR_WEATHER_TEXT;
            x = QUOTE(EDITOR_X(24.2));
            y = QUOTE(EDITOR_Y(10.3));
            w = QUOTE(EDITOR_W(23.3));
            h = QUOTE(EDITOR_H(3));
        };
        class PlaceTerrainLabel: PlaceDateLabel {
            idc = IDC_EDITOR_PLACE_LABEL_TERRAIN;
            text = CSTRING(editor_terrain);
            tooltip = CSTRING(editor_terrain_desc);
            y = QUOTE(EDITOR_Y(14.1));
        };
        class PlaceTerrains: PlaceSpots {
            idc = IDC_EDITOR_TERRAINS;
            tooltip = CSTRING(editor_terrain_desc);
            y = QUOTE(EDITOR_Y(14.1));
            w = QUOTE(EDITOR_W(17.6));
        };
        class PlaceTerrainLoad: PlaceMapClick {
            idc = IDC_EDITOR_TERRAIN_LOAD;
            text = CSTRING(editor_terrain_load);
            tooltip = CSTRING(editor_terrain_load_desc);
            y = QUOTE(EDITOR_Y(14.1));
            onButtonClick = QUOTE([ARR_2((ctrlParent (_this select 0)) displayCtrl IDC_EDITOR_TERRAINS,0)] call FUNC(editor_changeTerrain));
        };

        // --- Library
        class LibList: RscListBox {
            idc = IDC_EDITOR_LIB_LIST;
            x = QUOTE(EDITOR_X(18.5));
            y = QUOTE(EDITOR_Y(1.7));
            w = QUOTE(EDITOR_W(14));
            h = QUOTE(EDITOR_H(8.3));
            colorBackground[] = {0, 0, 0, 0.4};
        };
        class LibSave: Start {
            idc = IDC_EDITOR_LIB_SAVE;
            text = CSTRING(editor_lib_save);
            tooltip = CSTRING(editor_lib_save_desc);
            x = QUOTE(EDITOR_X(33));
            y = QUOTE(EDITOR_Y(1.7));
            w = QUOTE(EDITOR_W(7));
            onButtonClick = QUOTE(['save'] call FUNC(editor_library));
        };
        class LibLoad: LibSave {
            idc = IDC_EDITOR_LIB_LOAD;
            text = CSTRING(editor_lib_load);
            tooltip = CSTRING(editor_lib_load_desc);
            y = QUOTE(EDITOR_Y(2.9));
            onButtonClick = QUOTE(['load'] call FUNC(editor_library));
        };
        class LibDuplicate: LibSave {
            idc = IDC_EDITOR_LIB_DUPLICATE;
            text = CSTRING(editor_lib_duplicate);
            tooltip = CSTRING(editor_lib_duplicate_desc);
            y = QUOTE(EDITOR_Y(4.1));
            onButtonClick = QUOTE(['duplicate'] call FUNC(editor_library));
        };
        class LibRename: LibSave {
            idc = IDC_EDITOR_LIB_RENAME;
            text = CSTRING(editor_lib_rename);
            tooltip = CSTRING(editor_lib_rename_desc);
            y = QUOTE(EDITOR_Y(5.3));
            onButtonClick = QUOTE(['rename'] call FUNC(editor_library));
        };
        class LibDelete: LibSave {
            idc = IDC_EDITOR_LIB_DELETE;
            text = CSTRING(editor_lib_delete);
            tooltip = CSTRING(editor_lib_delete_desc);
            y = QUOTE(EDITOR_Y(6.5));
            onButtonClick = QUOTE(['delete'] call FUNC(editor_library));
        };
        class LibExportConfig: LibSave {
            idc = IDC_EDITOR_LIB_EXPORT_CONFIG;
            text = CSTRING(editor_lib_exportConfig);
            tooltip = CSTRING(editor_lib_exportConfig_desc);
            x = QUOTE(EDITOR_X(40.5));
            onButtonClick = QUOTE(['exportConfig'] call FUNC(editor_library));
        };
        class LibExportText: LibExportConfig {
            idc = IDC_EDITOR_LIB_EXPORT_TEXT;
            text = CSTRING(editor_lib_exportText);
            tooltip = CSTRING(editor_lib_exportText_desc);
            y = QUOTE(EDITOR_Y(2.9));
            onButtonClick = QUOTE(['exportText'] call FUNC(editor_library));
        };
        class LibExportAll: LibExportConfig {
            idc = IDC_EDITOR_LIB_EXPORT_ALL;
            text = CSTRING(editor_lib_exportAll);
            tooltip = CSTRING(editor_lib_exportAll_desc);
            y = QUOTE(EDITOR_Y(4.1));
            onButtonClick = QUOTE(['exportAll'] call FUNC(editor_library));
        };
        class LibImport: LibExportConfig {
            idc = IDC_EDITOR_LIB_IMPORT;
            text = CSTRING(editor_lib_import);
            tooltip = CSTRING(editor_lib_import_desc);
            y = QUOTE(EDITOR_Y(5.3));
            onButtonClick = QUOTE(['import'] call FUNC(editor_library));
        };
        class LibNew: LibExportConfig {
            idc = IDC_EDITOR_LIB_NEW;
            text = CSTRING(editor_lib_new);
            tooltip = CSTRING(editor_lib_new_desc);
            y = QUOTE(EDITOR_Y(6.5));
            onButtonClick = QUOTE(['new'] call FUNC(editor_library));
        };
        class LibPrefixLabel: BaseLabel {
            idc = IDC_EDITOR_LIB_PREFIX_LABEL;
            text = CSTRING(editor_lib_prefix);
            tooltip = CSTRING(editor_lib_prefix_desc);
            x = QUOTE(EDITOR_X(33));
            y = QUOTE(EDITOR_Y(8.9));
            w = QUOTE(EDITOR_W(7));
        };
        class LibPrefix: Name {
            idc = IDC_EDITOR_LIB_PREFIX;
            x = QUOTE(EDITOR_X(40.5));
            y = QUOTE(EDITOR_Y(8.9));
            w = QUOTE(EDITOR_W(7));
            onKillFocus = QUOTE([ARR_2('prefix',ctrlText (_this select 0))] call FUNC(editor_changed));
        };
        class LibTextLabel: BaseLabel {
            idc = IDC_EDITOR_LIB_TEXT_LABEL;
            text = CSTRING(editor_lib_text);
            tooltip = CSTRING(editor_lib_text_desc);
            x = QUOTE(EDITOR_X(18.5));
            y = QUOTE(EDITOR_Y(10.3));
            w = QUOTE(EDITOR_W(29));
        };
        class LibText: Name {
            idc = IDC_EDITOR_LIB_TEXT;
            style = 16;
            x = QUOTE(EDITOR_X(18.5));
            y = QUOTE(EDITOR_Y(11.4));
            w = QUOTE(EDITOR_W(29));
            h = QUOTE(EDITOR_H(6.1));
            sizeEx = QUOTE(EDITOR_H(0.8));
            font = "EtelkaMonospacePro";
            onKillFocus = "";
        };

        class Close: Start {
            idc = 2;
            text = CSTRING(editor_close);
            tooltip = CSTRING(editor_close_desc);
            x = QUOTE(EDITOR_X(42));
            y = QUOTE(EDITOR_Y(17.8));
            onButtonClick = "";
        };
    };
};
