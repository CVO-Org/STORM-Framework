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
// ENTRY: entry of the effect preset, its type and limits are in CfgStorm_Effects >> <effect> >> entries. The texts are the module's own,
// with unit and limits, because a text field in Eden shows neither
#define PRESET_VALUE(MODULE,CLASSNAME,ENTRY) \
    class CLASSNAME: Edit { \
        property = QGVAR(DOUBLES(MODULE,CLASSNAME)); \
        displayName = CSTRING(DOUBLES(value,CLASSNAME)); \
        tooltip = CSTRING(TRIPLES(value,CLASSNAME,desc)); \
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
            PRESET_VALUE(Preset_Weather,Overcast,overcast);
            PRESET_VALUE(Preset_Weather,Rain,rain);
            PRESET_VALUE(Preset_Weather,Wind,wind);
            PRESET_VALUE(Preset_Weather,Gusts,gusts);
            PRESET_VALUE(Preset_Weather,Waves,waves);
            PRESET_VALUE(Preset_Weather,Lightnings,lightnings);
            PRESET_VALUE(Preset_Weather,Temperature,temperature);
            PRESET_VALUE(Preset_Weather,TemperatureMax,temperatureMax);
            PRESET_VALUE(Preset_Weather,TemperatureMin,temperatureMin);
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
            PRESET_VALUE(Preset_Fog,Density,value);
            PRESET_VALUE(Preset_Fog,Decay,decay);
            PRESET_VALUE(Preset_Fog,Altitude,base);
            class Dynamic: Combo {
                property = QGVAR(Preset_Fog_Dynamic);
                displayName = CSTRING(value_Dynamic);
                tooltip = CSTRING(value_Dynamic_desc);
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
            PRESET_VALUE(Preset_AiSkill,General,general);
            PRESET_VALUE(Preset_AiSkill,Courage,courage);
            PRESET_VALUE(Preset_AiSkill,AimingAccuracy,aimingAccuracy);
            PRESET_VALUE(Preset_AiSkill,AimingShake,aimingShake);
            PRESET_VALUE(Preset_AiSkill,AimingSpeed,aimingSpeed);
            PRESET_VALUE(Preset_AiSkill,Commanding,commanding);
            PRESET_VALUE(Preset_AiSkill,SpotDistance,spotDistance);
            PRESET_VALUE(Preset_AiSkill,SpotTime,spotTime);
            PRESET_VALUE(Preset_AiSkill,ReloadSpeed,reloadSpeed);
            class ModuleDescription: ModuleDescription {};
        };

        class ModuleDescription: ModuleDescription {
            description = CSTRING(Preset_AiSkill_desc);
        };
    };

    // Distance decides what the players get: 50 to 600 m near strikes, 1500 to 8000 m only distant ones
    class GVAR(Preset_Lightning): GVAR(PresetBase) {
        scope = 2;
        displayName = CSTRING(Preset_Lightning);
        icon = "\a3\Modules_F_Curator\Data\iconLightning_ca.paa";
        portrait = "\a3\Modules_F_Curator\Data\portraitLightning_ca.paa";
        GVAR(effect) = "lightning";
        GVAR(base) = QEGVAR(sfx_lightning,base);

        class Attributes: AttributesBase {
            PRESET_START(Preset_Lightning,StartFrom_Lightning);
            PRESET_VALUE(Preset_Lightning,DistanceMin,distanceMin);
            PRESET_VALUE(Preset_Lightning,DistanceMax,distanceMax);
            PRESET_VALUE(Preset_Lightning,DistanceMinStart,distanceMinStart);
            PRESET_VALUE(Preset_Lightning,DistanceMaxStart,distanceMaxStart);
            class DirectionMode: Combo {
                property = QGVAR(Preset_Lightning_DirectionMode);
                displayName = CSTRING(value_DirectionMode);
                tooltip = CSTRING(value_DirectionMode_desc);
                typeName = "STRING";
                defaultValue = "''";
                GVAR(entry) = "directionMode";
                class Values {
                    class Keep {
                        name = CSTRING(keep);
                        value = "";
                    };
                    class Around {
                        name = CSTRING(direction_around);
                        value = "0";
                    };
                    class Wind {
                        name = CSTRING(direction_wind);
                        value = "1";
                    };
                    class Fixed {
                        name = CSTRING(direction_fixed);
                        value = "2";
                    };
                };
            };
            PRESET_VALUE(Preset_Lightning,Direction,direction);
            PRESET_VALUE(Preset_Lightning,Spread,spread);
            PRESET_VALUE(Preset_Lightning,SpreadStart,spreadStart);
            PRESET_VALUE(Preset_Lightning,IntervalMin,intervalMin);
            PRESET_VALUE(Preset_Lightning,IntervalMax,intervalMax);
            PRESET_VALUE(Preset_Lightning,Attraction,attraction);
            PRESET_VALUE(Preset_Lightning,Damage,damage);
            PRESET_VALUE(Preset_Lightning,DamageVehicle,damageVehicle);
            PRESET_VALUE(Preset_Lightning,DamageRadius,damageRadius);
            class ModuleDescription: ModuleDescription {};
        };

        class ModuleDescription: ModuleDescription {
            description = CSTRING(Preset_Lightning_desc);
        };
    };
