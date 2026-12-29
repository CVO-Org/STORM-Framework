class CfgVehicles {
    class Logic;
    class Module_F: Logic {
        class AttributesBase {
            class Default;
            class Combo;
            class ModuleDescription;
        };
        class ModuleDescription {
            class EmptyDetector;
        };
    };

    // Eden: gives the tree next to the module, or a synchronised one, falling leaves
    class GVAR(Tree): Module_F {
        author = ECSTRING(main,author);
        scope = 2;
        scopeCurator = 0;
        displayName = CSTRING(module_Tree);
        category = QPVAR(modules);
        icon = QPATHTOF(data\icon_storm_ca.paa);
        portrait = "\a3\Modules_F_Curator\Data\portraitWeather_ca.paa";

        function = QFUNC(moduleTree);
        functionPriority = 1;
        isGlobal = 0;               // only on the server. The server sends the trees to everyone, also to late joiners
        isTriggerActivated = 1;     // waits for synchronised triggers. Without any, it starts with the mission
        isDisposable = 0;

        class Attributes: AttributesBase {
            class Preset: Combo {
                property = QGVAR(Tree_Preset);
                displayName = CSTRING(module_preset);
                tooltip = CSTRING(module_preset_desc);
                typeName = "STRING";
                defaultValue = "'storm_sfx_leaves_Breeze'";
                class Values {
                    class Breeze {
                        name = CSTRING(preset_Breeze);
                        value = QGVAR(Breeze);
                    };
                    class Storm {
                        name = CSTRING(preset_Storm);
                        value = QGVAR(Storm);
                    };
                };
            };
            class Intensity: Default {
                property = QGVAR(Tree_Intensity);
                displayName = CSTRING(module_intensity);
                tooltip = CSTRING(module_intensity_desc);
                control = "Slider";         // shows percent. The value is 0..1
                defaultValue = "1";
            };
            class Duration: Default {
                property = QGVAR(Tree_Duration);
                displayName = CSTRING(module_duration);
                tooltip = CSTRING(module_duration_desc);
                control = "SliderTime";     // hours, minutes and seconds. The value is in seconds, 0 until the mission ends
                defaultValue = "0";
            };
            class ModuleDescription: ModuleDescription {};
        };

        class ModuleDescription: ModuleDescription {
            description = CSTRING(module_Tree_desc);
            sync[] = {"AnyStaticObject"};
            class EmptyDetector: EmptyDetector {};
        };
    };

    // Zeus: place it on a tree. Deleting it, or placing another one on the same tree, takes the leaves away
    class GVAR(Tree_Breeze): Module_F {
        author = ECSTRING(main,author);
        scope = 1;
        scopeCurator = 2;
        displayName = CSTRING(module_Tree_Breeze);
        category = QPVAR(modules);
        icon = QPATHTOF(data\icon_storm_ca.paa);
        portrait = "\a3\Modules_F_Curator\Data\portraitWeather_ca.paa";

        function = QFUNC(moduleTree);
        functionPriority = 1;
        isGlobal = 1;               // the function itself only acts where the module is local: on the machine of the Zeus
        isTriggerActivated = 0;
        curatorCanAttach = 0;
        GVAR(preset) = QGVAR(Breeze);
    };
    class GVAR(Tree_Storm): GVAR(Tree_Breeze) {
        displayName = CSTRING(module_Tree_Storm);
        GVAR(preset) = QGVAR(Storm);
    };

    // The server puts one at every other tree that drops leaves, so a Zeus can see and delete it. No module: nothing runs on creation
    class GVAR(Helper): Logic {
        author = ECSTRING(main,author);
        scope = 1;
        scopeCurator = 0;
        displayName = CSTRING(helper);
        icon = QPATHTOF(data\icon_storm_ca.paa);
    };
    class GVAR(Helper_Breeze): GVAR(Helper) {
        displayName = CSTRING(helper_Breeze);
    };
    class GVAR(Helper_Storm): GVAR(Helper) {
        displayName = CSTRING(helper_Storm);
    };
};
