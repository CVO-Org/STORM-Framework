class CfgVehicles {
    class Module_F;

    // Zeus: a large meteor with small ones around it, where it is placed or at the object it is placed on. Then the module is gone
    class GVAR(Module_Meteor): Module_F {
        author = ECSTRING(main,author);
        scope = 1;
        scopeCurator = 2;
        displayName = CSTRING(module_Meteor);
        category = QPVAR(modules);
        icon = "\a3\Modules_F_Curator\Data\iconOrdnance_ca.paa";
        portrait = "\a3\Modules_F_Curator\Data\portraitOrdnance_ca.paa";

        function = QFUNC(moduleEvent);
        functionPriority = 1;
        isGlobal = 1;               // like those of the game. The function itself only acts on the server
        isTriggerActivated = 0;
        curatorCanAttach = 1;
        GVAR(event) = QFUNC(handleMeteor);
        GVAR(isDangerous) = 0;
    };
    class GVAR(Module_Meteor_Dangerous): GVAR(Module_Meteor) {
        displayName = CSTRING(module_Meteor_Dangerous);
        GVAR(isDangerous) = 1;
    };

    // Zeus: a station or a rocket breaks up in the sky, and its parts come down around the place
    class GVAR(Module_SpaceDebris): GVAR(Module_Meteor) {
        displayName = CSTRING(module_SpaceDebris);
        GVAR(event) = QFUNC(handleSpaceDebris);
    };
    class GVAR(Module_SpaceDebris_Dangerous): GVAR(Module_SpaceDebris) {
        displayName = CSTRING(module_SpaceDebris_Dangerous);
        GVAR(isDangerous) = 1;
    };
};
