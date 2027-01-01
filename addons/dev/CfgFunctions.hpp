// No function has preInit, postInit or preStart: the add-on runs nothing until a scenario or someone calls one
class CfgFunctions {
    class ADDON {

        // The preset editor: storm_dev_fnc_editor_*
        class editor {

            file = PATH_TO_FUNC_SUB(editor);

            class editor_addAction {};
            class editor_baseEffects {};
            class editor_buildStorm {};
            class editor_changed {};
            class editor_changeTerrain {};
            class editor_changePresets {};
            class editor_effectName {};
            class editor_effectPresets {};
            class editor_exportConfig {};
            class editor_exportPreset {};
            class editor_fillEffects {};
            class editor_fillLibrary {};
            class editor_fillPlace {};
            class editor_fromEntry {};
            class editor_init {};
            class editor_library {};
            class editor_mapClick {};
            class editor_onLoad {};
            class editor_onUnload {};
            class editor_open {};
            class editor_place {};
            class editor_presetType {};
            class editor_presetValues {};
            class editor_refresh {};
            class editor_request {};
            class editor_resetRow {};
            class editor_resetValues {};
            class editor_setValue {};
            class editor_sliderValue {};
            class editor_showEffect {};
            class editor_showStatus {};
            class editor_spots {};
            class editor_terrains {};
            class editor_showTab {};
            class editor_showValue {};
            class editor_toEntry {};
            class editor_toStorm {};

        };

        // The feedback scenario: storm_dev_fnc_feedback_*
        class feedback {

            file = PATH_TO_FUNC_SUB(feedback);

            class feedback_actions {};
            class feedback_changeTerrain {};
            class feedback_clouds {};
            class feedback_describe {};
            class feedback_dialog {};
            class feedback_dialogResult {};
            class feedback_effects {};
            class feedback_export {};
            class feedback_getLevel {};
            class feedback_getRating {};
            class feedback_getTemperature {};
            class feedback_getValue {};
            class feedback_hud {};
            class feedback_list {};
            class feedback_listResult {};
            class feedback_log {};
            class feedback_logRating {};
            class feedback_moveDialog {};
            class feedback_pause {};
            class feedback_playPreset {};
            class feedback_reset {};
            class feedback_run {};
            class feedback_save {};
            class feedback_selftestCheck {};
            class feedback_setChoice {};
            class feedback_setHour {};
            class feedback_setLevel {};
            class feedback_setView {};
            class feedback_spots {};

        };
    };
};
