class CfgVehicles {
    class Logic;
    class Module_F: Logic {
        class AttributesBase {
            class Default;
            class Edit;
            class Combo;
            class ModuleDescription;
        };
        class ModuleDescription {
            class EmptyDetector;
        };
    };

    // One module for Eden and Zeus. In Eden the input comes from the attributes, in Zeus from the dialog in curatorInfoType
    class GVAR(Storm): Module_F {
        author = ECSTRING(main,author);
        scope = 2;
        scopeCurator = 2;
        displayName = CSTRING(storm);
        category = QADDON;
        icon = "\a3\Modules_F_Curator\Data\portraitWeather_ca.paa";
        portrait = "\a3\Modules_F_Curator\Data\portraitWeather_ca.paa";

        function = QFUNC(moduleStorm);
        functionPriority = 1;
        isGlobal = 0;               // only on the server. core brings the storm to everyone, also to late joiners
        isTriggerActivated = 1;     // waits for synchronised triggers. Without any, it starts with the mission
        isDisposable = 0;           // a repeatable trigger can start it again
        is3DEN = 1;                 // for the warnings in the editor. Changes the arguments of the function
        curatorInfoType = QGVAR(RscStorm);
        curatorCanAttach = 0;

        class Attributes: AttributesBase {
            class Action: Combo {
                property = QGVAR(Storm_Action);
                displayName = CSTRING(action);
                tooltip = CSTRING(action_desc);
                typeName = "STRING";
                defaultValue = "'START'";
                class Values {
                    class Start {
                        name = CSTRING(action_start);
                        value = "START";
                    };
                    class Stop {
                        name = CSTRING(action_stop);
                        value = "STOP";
                    };
                };
            };
            class Preset: Default {
                property = QGVAR(Storm_Preset);
                displayName = CSTRING(preset);
                tooltip = CSTRING(preset_desc);
                control = QGVAR(Preset);
                typeName = "STRING";
                defaultValue = QUOTE([] call FUNC(getDefaultPreset));
            };
            class Modifiers: Default {
                property = QGVAR(Storm_Modifiers);
                displayName = CSTRING(modifiers);
                tooltip = CSTRING(modifiers_desc);
                control = QGVAR(Modifiers);
                typeName = "STRING";
                defaultValue = "''";
            };
            class Duration: Default {
                property = QGVAR(Storm_Duration);
                displayName = CSTRING(duration);
                tooltip = CSTRING(duration_desc);
                control = "SliderTime";     // hours, minutes and seconds. The value is in seconds
                defaultValue = "600";
            };
            class Intensity: Default {
                property = QGVAR(Storm_Intensity);
                displayName = CSTRING(intensity);
                tooltip = CSTRING(intensity_desc);
                control = "Slider";         // shows percent. The value is 0..1
                defaultValue = "1";
            };
            // "" is the effect preset of the storm
            class Weather: Default {
                property = QGVAR(Storm_Weather);
                displayName = CSTRING(effect_Weather);
                tooltip = CSTRING(effect_desc);
                control = QGVAR(Effect_Weather);
                typeName = "STRING";
                defaultValue = "''";
            };
            class Wind: Default {
                property = QGVAR(Storm_Wind);
                displayName = CSTRING(effect_Wind);
                tooltip = CSTRING(effect_desc);
                control = QGVAR(Effect_Wind);
                typeName = "STRING";
                defaultValue = "''";
            };
            class Fog: Default {
                property = QGVAR(Storm_Fog);
                displayName = CSTRING(effect_Fog);
                tooltip = CSTRING(effect_desc);
                control = QGVAR(Effect_Fog);
                typeName = "STRING";
                defaultValue = "''";
            };
            // text, so it can be empty. Counts more than the fog preset and the modifiers
            class ViewDistance: Default {
                property = QGVAR(Storm_ViewDistance);
                displayName = CSTRING(value_ViewDistance);
                tooltip = CSTRING(viewDistance_desc);
                control = "Edit";
                typeName = "STRING";
                defaultValue = "''";
            };
            class AiSkill: Default {
                property = QGVAR(Storm_AiSkill);
                displayName = CSTRING(effect_AiSkill);
                tooltip = CSTRING(effect_desc);
                control = QGVAR(Effect_AiSkill);
                typeName = "STRING";
                defaultValue = "''";
            };
            // replaces all lightning of the storm: near, lethal and distant strikes
            class Lightning: Default {
                property = QGVAR(Storm_Lightning);
                displayName = CSTRING(effect_Lightning);
                tooltip = CSTRING(effect_Lightning_desc);
                control = QGVAR(Effect_Lightning);
                typeName = "STRING";
                defaultValue = "''";
            };
            class ModuleDescription: ModuleDescription {};
        };

        class ModuleDescription: ModuleDescription {
            description = CSTRING(storm_desc);
            sync[] = {"EmptyDetector"};
            class EmptyDetector: EmptyDetector {
                description = CSTRING(trigger_desc);
                optional = 1;
            };
        };
    };

    #include "CfgVehicles_Presets.hpp"
};
