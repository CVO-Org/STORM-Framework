// Modules that make an own effect preset in Eden, one type per effect.
// Another effect needs a class here, its lists in Cfg3DEN.hpp and a line in STORM_EFFECTS.

// name and the preset to start from
#define PRESET_START(MODULE,LIST) \
    class Name: Edit { \
        property = QGVAR(DOUBLES(MODULE,Name)); \
        displayName = CSTRING(presetName); \
        tooltip = CSTRING(presetName_desc); \
        typeName = "STRING"; \
        defaultValue = "''"; \
    }; \
    class StartFrom: Default { \
        property = QGVAR(DOUBLES(MODULE,StartFrom)); \
        displayName = CSTRING(startFrom); \
        tooltip = CSTRING(startFrom_desc); \
        control = QGVAR(LIST); \
        typeName = "STRING"; \
        defaultValue = "''"; \
    }

// A value of the preset. Empty leaves it as it is in the preset to start from.
// SOURCE: addon of the effect, with the texts. ENTRY: entry of the effect preset, its type and limits are in CfgStorm_Effects >> <effect> >> entries
#define PRESET_VALUE(MODULE,CLASSNAME,SOURCE,ENTRY) \
    class CLASSNAME: Edit { \
        property = QGVAR(DOUBLES(MODULE,CLASSNAME)); \
        displayName = ECSTRING(SOURCE,DOUBLES(entry,ENTRY)); \
        tooltip = ECSTRING(SOURCE,TRIPLES(entry,ENTRY,desc)); \
        typeName = "STRING"; \
        defaultValue = "''"; \
        GVAR(entry) = QUOTE(ENTRY); \
    }

    class GVAR(PresetBase): Module_F {
        author = ECSTRING(main,author);
        scope = 1;
        scopeCurator = 0;           // Zeus chooses the presets in the dialog of the storm module
        category = QADDON;
        icon = "\a3\Modules_F_Curator\Data\portraitPostprocess_ca.paa";
        portrait = "\a3\Modules_F_Curator\Data\portraitPostprocess_ca.paa";

        function = QFUNC(modulePreset);
        functionPriority = 0;
        isGlobal = 0;               // only on the server. core sends the values to the others
        isTriggerActivated = 0;
        is3DEN = 1;                 // for the messages in the editor. Changes the arguments of the function

        GVAR(effect) = "";          // class in CfgStorm_Effects
        GVAR(base) = "";            // base class of the effect presets, for a preset that starts with nothing
    };

    class GVAR(Preset_Weather): GVAR(PresetBase) {
        scope = 2;
        displayName = CSTRING(Preset_Weather);
        GVAR(effect) = "weather";
        GVAR(base) = QEGVAR(fx_weather,base);

        class Attributes: AttributesBase {
            PRESET_START(Preset_Weather,StartFrom_Weather);
            PRESET_VALUE(Preset_Weather,Overcast,fx_weather,overcast);
            PRESET_VALUE(Preset_Weather,Rain,fx_weather,rain);
            PRESET_VALUE(Preset_Weather,Wind,fx_weather,wind);
            PRESET_VALUE(Preset_Weather,Gusts,fx_weather,gusts);
            PRESET_VALUE(Preset_Weather,Waves,fx_weather,waves);
            PRESET_VALUE(Preset_Weather,Lightnings,fx_weather,lightnings);
            PRESET_VALUE(Preset_Weather,Temperature,fx_weather,temperature);
            class ModuleDescription: ModuleDescription {};
        };

        class ModuleDescription: ModuleDescription {
            description = CSTRING(Preset_Weather_desc);
        };
    };

    class GVAR(Preset_Fog): GVAR(PresetBase) {
        scope = 2;
        displayName = CSTRING(Preset_Fog);
        GVAR(effect) = "fog";
        GVAR(base) = QEGVAR(fx_weather,fog_base);

        class Attributes: AttributesBase {
            PRESET_START(Preset_Fog,StartFrom_Fog);
            PRESET_VALUE(Preset_Fog,Density,fx_weather,value);
            PRESET_VALUE(Preset_Fog,Decay,fx_weather,decay);
            PRESET_VALUE(Preset_Fog,Altitude,fx_weather,base);
            class Dynamic: Combo {
                property = QGVAR(Preset_Fog_Dynamic);
                displayName = ECSTRING(fx_weather,entry_dynamic);
                tooltip = ECSTRING(fx_weather,entry_dynamic_desc);
                typeName = "STRING";
                defaultValue = "''";
                GVAR(entry) = "dynamic";
                class Values {
                    class Keep {
                        name = CSTRING(keep);
                        value = "";
                    };
                    class No {
                        name = CSTRING(no);
                        value = "0";
                    };
                    class Yes {
                        name = CSTRING(yes);
                        value = "1";
                    };
                };
            };
            class ModuleDescription: ModuleDescription {};
        };

        class ModuleDescription: ModuleDescription {
            description = CSTRING(Preset_Fog_desc);
        };
    };

    class GVAR(Preset_AiSkill): GVAR(PresetBase) {
        scope = 2;
        displayName = CSTRING(Preset_AiSkill);
        GVAR(effect) = "ai_skill";
        GVAR(base) = QEGVAR(sfx_skill,base);

        class Attributes: AttributesBase {
            PRESET_START(Preset_AiSkill,StartFrom_AiSkill);
            PRESET_VALUE(Preset_AiSkill,General,sfx_skill,general);
            PRESET_VALUE(Preset_AiSkill,Courage,sfx_skill,courage);
            PRESET_VALUE(Preset_AiSkill,AimingAccuracy,sfx_skill,aimingAccuracy);
            PRESET_VALUE(Preset_AiSkill,AimingShake,sfx_skill,aimingShake);
            PRESET_VALUE(Preset_AiSkill,AimingSpeed,sfx_skill,aimingSpeed);
            PRESET_VALUE(Preset_AiSkill,Commanding,sfx_skill,commanding);
            PRESET_VALUE(Preset_AiSkill,SpotDistance,sfx_skill,spotDistance);
            PRESET_VALUE(Preset_AiSkill,SpotTime,sfx_skill,spotTime);
            PRESET_VALUE(Preset_AiSkill,ReloadSpeed,sfx_skill,reloadSpeed);
            class ModuleDescription: ModuleDescription {};
        };

        class ModuleDescription: ModuleDescription {
            description = CSTRING(Preset_AiSkill_desc);
        };
    };
