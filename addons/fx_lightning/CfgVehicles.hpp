class CfgVehicles {
    class Logic;
    class Module_F: Logic {
        class AttributesBase {
            class Edit;
            class Combo;
            class ModuleDescription;
        };
        class ModuleDescription {
            class EmptyDetector;
        };
    };

    // The lightning of the game. The server setting storm_sfx_lightning_set_vanilla can turn it into one of ours
    class ModuleLightning_F: Module_F {
        function = QFUNC(moduleVanilla);
    };

    // Eden: one or more strikes at the module or around it
    class GVAR(Module): Module_F {
        author = ECSTRING(main,author);
        scope = 2;
        scopeCurator = 0;
        displayName = CSTRING(module);
        category = QPVAR(modules);
        icon = "\a3\Modules_F_Curator\Data\iconLightning_ca.paa";
        portrait = "\a3\Modules_F_Curator\Data\portraitLightning_ca.paa";

        function = QFUNC(moduleStrike);
        functionPriority = 1;
        isGlobal = 0;               // only on the server, which sends every strike to everyone
        isTriggerActivated = 1;     // waits for synchronised triggers. Without any, it starts with the mission
        isDisposable = 0;

        class Attributes: AttributesBase {
            class Preset: Combo {
                property = QGVAR(Module_Preset);
                displayName = CSTRING(module_preset);
                tooltip = CSTRING(module_preset_desc);
                typeName = "STRING";
                defaultValue = "'storm_sfx_lightning_NonLethal'";
                class Values {
                    class NonLethal {
                        name = CSTRING(module_preset_harmless);
                        value = QGVAR(NonLethal);
                    };
                    class Lethal {
                        name = CSTRING(module_preset_lethal);
                        value = QGVAR(Lethal);
                    };
                };
            };
            class Count: Edit {
                property = QGVAR(Module_Count);
                displayName = CSTRING(module_count);
                tooltip = CSTRING(module_count_desc);
                typeName = "NUMBER";
                defaultValue = "1";
            };
            class Radius: Edit {
                property = QGVAR(Module_Radius);
                displayName = CSTRING(module_radius);
                tooltip = CSTRING(module_radius_desc);
                typeName = "NUMBER";
                defaultValue = "0";
            };
            class Pause: Edit {
                property = QGVAR(Module_Pause);
                displayName = CSTRING(module_pause);
                tooltip = CSTRING(module_pause_desc);
                typeName = "NUMBER";
                defaultValue = "10";
            };
            class ModuleDescription: ModuleDescription {};
        };

        class ModuleDescription: ModuleDescription {
            description = CSTRING(module_desc);
            sync[] = {};
            class EmptyDetector: EmptyDetector {};
        };
    };

    // Zeus: one strike where it is placed, or at the object it is placed on. Then the module is gone
    class GVAR(Module_Harmless): Module_F {
        author = ECSTRING(main,author);
        scope = 1;
        scopeCurator = 2;
        displayName = CSTRING(module_Harmless);
        category = QPVAR(modules);
        icon = "\a3\Modules_F_Curator\Data\iconLightning_ca.paa";
        portrait = "\a3\Modules_F_Curator\Data\portraitLightning_ca.paa";

        function = QFUNC(moduleStrike);
        functionPriority = 1;
        isGlobal = 1;               // like the one of the game. The function itself only acts on the server
        isTriggerActivated = 0;
        curatorCanAttach = 1;
        GVAR(preset) = QGVAR(NonLethal);
    };
    class GVAR(Module_Lethal): GVAR(Module_Harmless) {
        displayName = CSTRING(module_Lethal);
        GVAR(preset) = QGVAR(Lethal);
    };
};
