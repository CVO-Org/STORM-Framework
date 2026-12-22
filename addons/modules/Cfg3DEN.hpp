// list of the effect presets of one effect. START_FROM: for the modules that make one, see storm_modules_fnc_fillEffectPresets
#define EFFECT_LIST(CLASSNAME,EFFECT,START_FROM) \
    class CLASSNAME: Combo { \
        attributeLoad = QUOTE([ARR_4(_this controlsGroupCtrl 100,_value,'EFFECT',START_FROM)] call FUNC(fillEffectPresets)); \
        class Controls: Controls { \
            class Title: Title {}; \
            class Value: Value { \
                onLoad = QUOTE([ARR_4(_this select 0,'','EFFECT',START_FROM)] call FUNC(fillEffectPresets)); \
            }; \
        }; \
    }

class Cfg3DEN {
    class Attributes {
        class Default;
        class Title: Default {
            class Controls;
        };
        class Combo: Title {
            class Controls: Controls {
                class Title;
                class Value;
            };
        };

        // List of all storms. The combo box of the game can't show display names of the mission and the mods together
        class GVAR(Preset): Combo {
            attributeLoad = QUOTE([ARR_2(_this controlsGroupCtrl 100,_value)] call FUNC(fillPresets));
            class Controls: Controls {
                class Title: Title {};
                class Value: Value {
                    // without this, the list is empty when several modules are edited at once
                    onLoad = QUOTE([_this select 0] call FUNC(fillPresets));
                };
            };
        };

        EFFECT_LIST(GVAR(Effect_Weather),weather,false);
        EFFECT_LIST(GVAR(Effect_Fog),fog,false);
        EFFECT_LIST(GVAR(Effect_AiSkill),ai_skill,false);
        EFFECT_LIST(GVAR(Effect_Lightning),lightning,false);
        EFFECT_LIST(GVAR(StartFrom_Weather),weather,true);
        EFFECT_LIST(GVAR(StartFrom_Fog),fog,true);
        EFFECT_LIST(GVAR(StartFrom_AiSkill),ai_skill,true);
        EFFECT_LIST(GVAR(StartFrom_Lightning),lightning,true);
    };
};
