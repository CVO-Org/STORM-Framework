// The icons of the game for animals, until the birds have their own
#define MODULE_ICON "\a3\Modules_F_Curator\Data\iconAnimals_ca.paa"
#define MODULE_PORTRAIT "\a3\Modules_F_Curator\Data\portraitAnimalsSeagulls_ca.paa"

class CfgVehicles {
    class Logic;
    class Module_F: Logic {
        class AttributesBase {
            class Default;
            class Edit;
            class Combo;
            class Checkbox;
            class ModuleDescription;
        };
        class ModuleDescription {
            class EmptyDetector;
        };
    };

    // Eden: whether the mission has birds, how many, and how easily they are frightened. One per mission
    class GVAR(Mission): Module_F {
        author = ECSTRING(main,author);
        scope = 2;
        scopeCurator = 0;
        displayName = CSTRING(module_Mission);
        category = QPVAR(modules);
        icon = MODULE_ICON;
        portrait = MODULE_PORTRAIT;

        function = QFUNC(moduleMission);
        functionPriority = 1;
        isGlobal = 0;               // only on the server, which places the flocks
        isTriggerActivated = 0;     // it counts from the start of the mission
        isDisposable = 0;

        class Attributes: AttributesBase {
            class Mode: Combo {
                property = QGVAR(Mission_Mode);
                displayName = CSTRING(set_mode);
                tooltip = CSTRING(module_mode_desc);
                typeName = "NUMBER";
                defaultValue = "1";
                class Values {
                    class Off {
                        name = CSTRING(set_mode_off);
                        value = MODE_OFF;
                    };
                    class Terrain {
                        name = CSTRING(set_mode_terrain);
                        value = MODE_TERRAIN;
                    };
                    class Everywhere {
                        name = CSTRING(set_mode_everywhere);
                        value = MODE_EVERYWHERE;
                    };
                };
            };
            // in percent, because a text field shows no unit. 100 is the value 1 of the settings
            class Amount: Edit {
                property = QGVAR(Mission_Amount);
                displayName = CSTRING(module_amount);
                tooltip = CSTRING(module_amount_desc);
                typeName = "NUMBER";
                defaultValue = "100";
            };
            class Sensitivity: Edit {
                property = QGVAR(Mission_Sensitivity);
                displayName = CSTRING(module_sensitivity);
                tooltip = CSTRING(module_sensitivity_desc);
                typeName = "NUMBER";
                defaultValue = "100";
            };
            class ModuleDescription: ModuleDescription {};
        };

        class ModuleDescription: ModuleDescription {
            description = CSTRING(module_Mission_desc);
            sync[] = {};
        };
    };

    // Eden: puts a flock into the tree next to the module, onto a synchronised object, or where the module is
    class GVAR(Tree): Module_F {
        author = ECSTRING(main,author);
        scope = 2;
        scopeCurator = 0;
        displayName = CSTRING(module_Tree);
        category = QPVAR(modules);
        icon = MODULE_ICON;
        portrait = MODULE_PORTRAIT;

        function = QFUNC(moduleTree);
        functionPriority = 2;       // after the modules that remove flocks
        isGlobal = 0;               // only on the server. The server tells the flock to everyone, also to late joiners
        isTriggerActivated = 1;     // waits for synchronised triggers. Without any, it starts with the mission
        isDisposable = 0;

        class Attributes: AttributesBase {
            class Kind: Combo {
                property = QGVAR(Tree_Kind);
                displayName = CSTRING(module_kind);
                tooltip = CSTRING(module_kind_desc);
                typeName = "STRING";
                defaultValue = "'group'";
                class Values {
                    class Group {
                        name = CSTRING(module_kind_group);
                        value = "group";
                    };
                    class Pair {
                        name = CSTRING(module_kind_pair);
                        value = "pair";
                    };
                };
            };
            class Tame: Checkbox {
                property = QGVAR(Tree_Tame);
                displayName = CSTRING(module_tame);
                tooltip = CSTRING(module_tame_desc);
                typeName = "BOOL";
                defaultValue = "false";
            };
            class ModuleDescription: ModuleDescription {};
        };

        class ModuleDescription: ModuleDescription {
            description = CSTRING(module_Tree_desc);
            sync[] = {"AnyStaticObject"};
            class EmptyDetector: EmptyDetector {};
        };
    };

    // Zeus: place it on a tree, or where the birds are to sit. Deleting it, or placing another one on the same tree, takes the flock away
    class GVAR(Tree_Group): Module_F {
        author = ECSTRING(main,author);
        scope = 1;
        scopeCurator = 2;
        displayName = CSTRING(module_Tree_Group);
        category = QPVAR(modules);
        icon = MODULE_ICON;
        portrait = MODULE_PORTRAIT;

        function = QFUNC(moduleTree);
        functionPriority = 2;
        isGlobal = 1;               // the function itself only acts where the module is local: on the machine of the Zeus
        isTriggerActivated = 0;
        curatorCanAttach = 0;
        GVAR(kind) = "group";
        GVAR(isTame) = 0;
    };
    class GVAR(Tree_Pair): GVAR(Tree_Group) {
        displayName = CSTRING(module_Tree_Pair);
        GVAR(kind) = "pair";
    };
    class GVAR(Tree_Group_Tame): GVAR(Tree_Group) {
        displayName = CSTRING(module_Tree_Group_Tame);
        GVAR(isTame) = 1;
    };
    class GVAR(Tree_Pair_Tame): GVAR(Tree_Pair) {
        displayName = CSTRING(module_Tree_Pair_Tame);
        GVAR(isTame) = 1;
    };

    // Eden: the nearest flock takes off and moves to a plant nearby
    class GVAR(Scare): Module_F {
        author = ECSTRING(main,author);
        scope = 2;
        scopeCurator = 0;
        displayName = CSTRING(module_Scare);
        category = QPVAR(modules);
        icon = MODULE_ICON;
        portrait = MODULE_PORTRAIT;

        function = QFUNC(moduleScare);
        functionPriority = 3;       // after the modules that put a flock into a tree
        isGlobal = 0;               // only on the server, which tells the flight to everyone
        isTriggerActivated = 1;     // waits for synchronised triggers. Without any, it starts with the mission
        isDisposable = 0;           // a repeatable trigger can start it again

        class Attributes: AttributesBase {
            class ModuleDescription: ModuleDescription {};
        };

        class ModuleDescription: ModuleDescription {
            description = CSTRING(module_Scare_desc);
            sync[] = {};
            class EmptyDetector: EmptyDetector {};
        };
    };

    // Zeus: the same, where it is placed. Then the module is gone
    class GVAR(Scare_Zeus): Module_F {
        author = ECSTRING(main,author);
        scope = 1;
        scopeCurator = 2;
        displayName = CSTRING(module_Scare);
        category = QPVAR(modules);
        icon = MODULE_ICON;
        portrait = MODULE_PORTRAIT;

        function = QFUNC(moduleScare);
        functionPriority = 3;
        isGlobal = 1;               // the function itself only acts where the module is local: on the machine of the Zeus
        isTriggerActivated = 0;
        curatorCanAttach = 0;
        GVAR(isZeus) = 1;
    };

    // Eden: removes the flocks around the module or on the whole map, and can keep the place free of birds
    class GVAR(Remove): Module_F {
        author = ECSTRING(main,author);
        scope = 2;
        scopeCurator = 0;
        displayName = CSTRING(module_Remove);
        category = QPVAR(modules);
        icon = MODULE_ICON;
        portrait = MODULE_PORTRAIT;

        function = QFUNC(moduleRemove);
        functionPriority = 1;       // before the modules that put a flock into a tree
        isGlobal = 0;               // only on the server, which keeps the flocks
        isTriggerActivated = 1;     // waits for synchronised triggers. Without any, it starts with the mission
        isDisposable = 0;           // a repeatable trigger can start it again

        class Attributes: AttributesBase {
            class Radius: Edit {
                property = QGVAR(Remove_Radius);
                displayName = CSTRING(module_radius);
                tooltip = CSTRING(module_radius_desc);
                typeName = "NUMBER";
                defaultValue = "300";
            };
            class Manner: Combo {
                property = QGVAR(Remove_Manner);
                displayName = CSTRING(module_manner);
                tooltip = CSTRING(module_manner_desc);
                typeName = "NUMBER";
                defaultValue = "0";
                class Values {
                    class Away {
                        name = CSTRING(module_manner_away);
                        value = 0;
                    };
                    class Instant {
                        name = CSTRING(module_manner_instant);
                        value = 1;
                    };
                };
            };
            class Afterwards: Combo {
                property = QGVAR(Remove_Afterwards);
                displayName = CSTRING(module_afterwards);
                tooltip = CSTRING(module_afterwards_desc);
                typeName = "NUMBER";
                defaultValue = "2";
                class Values {
                    class Free {
                        name = CSTRING(module_afterwards_free);
                        value = 0;
                    };
                    class Time {
                        name = CSTRING(module_afterwards_time);
                        value = 1;
                    };
                    class Module {
                        name = CSTRING(module_afterwards_module);
                        value = 2;
                    };
                };
            };
            class Time: Default {
                property = QGVAR(Remove_Time);
                displayName = CSTRING(module_time);
                tooltip = CSTRING(module_time_desc);
                control = "SliderTime";     // hours, minutes and seconds. The value is in seconds
                defaultValue = "600";
            };
            class ModuleDescription: ModuleDescription {};
        };

        class ModuleDescription: ModuleDescription {
            description = CSTRING(module_Remove_desc);
            sync[] = {};
            class EmptyDetector: EmptyDetector {};
        };
    };

    // Zeus: the flocks within 300 m fly away. The module stays, and no new flock comes until a Zeus deletes it
    class GVAR(Remove_Away): Module_F {
        author = ECSTRING(main,author);
        scope = 1;
        scopeCurator = 2;
        displayName = CSTRING(module_Remove_Away);
        category = QPVAR(modules);
        icon = MODULE_ICON;
        portrait = MODULE_PORTRAIT;

        function = QFUNC(moduleRemove);
        functionPriority = 1;
        isGlobal = 1;               // the function itself only acts where the module is local: on the machine of the Zeus
        isTriggerActivated = 0;
        curatorCanAttach = 0;
        GVAR(radius) = 300;         // metres, 0 for the whole map
        GVAR(isInstant) = 0;        // 1: the flocks are gone at once
    };
    class GVAR(Remove_Instant): GVAR(Remove_Away) {
        displayName = CSTRING(module_Remove_Instant);
        GVAR(isInstant) = 1;
    };
    class GVAR(Remove_All_Away): GVAR(Remove_Away) {
        displayName = CSTRING(module_Remove_All_Away);
        GVAR(radius) = 0;
    };
    class GVAR(Remove_All_Instant): GVAR(Remove_All_Away) {
        displayName = CSTRING(module_Remove_All_Instant);
        GVAR(isInstant) = 1;
    };

    // Eden: crows circle over a synchronised unit, vehicle or object, or over the place of the module
    class GVAR(Circle): Module_F {
        author = ECSTRING(main,author);
        scope = 2;
        scopeCurator = 0;
        displayName = CSTRING(module_Circle);
        category = QPVAR(modules);
        icon = MODULE_ICON;
        portrait = MODULE_PORTRAIT;

        function = QFUNC(moduleCircle);
        functionPriority = 2;       // after the modules that remove flocks
        isGlobal = 0;               // only on the server, which tells the flight to everyone, also to late joiners
        isTriggerActivated = 1;     // waits for synchronised triggers. Without any, it starts with the mission
        isDisposable = 0;           // a repeatable trigger can start it again

        class Attributes: AttributesBase {
            class Count: Edit {
                property = QGVAR(Circle_Count);
                displayName = CSTRING(module_circle_count);
                tooltip = CSTRING(module_circle_count_desc);
                typeName = "NUMBER";
                defaultValue = "0";
            };
            // in minutes, because a text field shows no unit
            class Time: Edit {
                property = QGVAR(Circle_Time);
                displayName = CSTRING(module_circle_time);
                tooltip = CSTRING(module_circle_time_desc);
                typeName = "NUMBER";
                defaultValue = "0";
            };
            class ModuleDescription: ModuleDescription {};
        };

        class ModuleDescription: ModuleDescription {
            description = CSTRING(module_Circle_desc);
            sync[] = {"AnyPerson", "AnyVehicle", "AnyStaticObject"};
            class EmptyDetector: EmptyDetector {};
        };
    };

    // Zeus: place it on a unit or a vehicle, or somewhere else. The crows circle until a Zeus deletes the module
    class GVAR(Circle_Zeus): Module_F {
        author = ECSTRING(main,author);
        scope = 1;
        scopeCurator = 2;
        displayName = CSTRING(module_Circle);
        category = QPVAR(modules);
        icon = MODULE_ICON;
        portrait = MODULE_PORTRAIT;

        function = QFUNC(moduleCircle);
        functionPriority = 2;
        isGlobal = 1;               // the function itself only acts where the module is local: on the machine of the Zeus
        isTriggerActivated = 0;
        curatorCanAttach = 1;       // placed on a unit or a vehicle, the module goes with it
        GVAR(isZeus) = 1;
        GVAR(kind) = "circle";      // the server deletes the module when the crows are gone, see storm_fx_avifauna_fnc_removeHelper
    };

    // The server puts one at every flock of a script, so a Zeus can see and delete it. No module: nothing runs on creation
    class GVAR(Helper): Logic {
        author = ECSTRING(main,author);
        scope = 1;
        scopeCurator = 0;
        displayName = CSTRING(helper);
        icon = MODULE_ICON;
    };
};
