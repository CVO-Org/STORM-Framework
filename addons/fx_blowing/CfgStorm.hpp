#include "\zrn\storm\addons\core\script_entries.hpp"

class CfgStorm_Effects {
    // Sand and snow that the wind blows over the ground. The server finds the spots, so all players see the same. Every client draws the
    // particles on its own
    class blowing {
        runOn = "server";
        onApply  = QFUNC(apply);
        onUpdate = QFUNC(update);
        onRemove = QFUNC(remove);
        property = "blowing";
        stackable = 1;

        class entries {
            // CfgCloudlets can't change while the game runs, and a mission can't add classes there
            class cloudlet {
                type = "string";
                fixed = 1;
            };
            class cloudletNight {
                type = "string";
                allowEmpty = 1;
                fixed = 1;
            };
            ENTRY_NUMBER(spots,0,30,1,"");
            // the lowest value is MIN_INTERVAL of storm_core_particle_fnc_getInterval
            ENTRY_NUMBER(interval,0.001,1,0.0001,"s");
            ENTRY_NUMBER(radius,5,100,1,"m");
            ENTRY_NUMBER(windTime,0,10,0.1,"s");
            ENTRY_NUMBER(height,0,10,0.01,"m");
            ENTRY_NUMBER(placeHeight,0,10,0.01,"m");
            ENTRY_NUMBER(burstTime,0.5,30,0.1,"s");
            ENTRY_NUMBER(pauseTime,0,60,0.5,"s");
            ENTRY_NUMBER(lifeMin,5,600,1,"s");
            ENTRY_NUMBER(lifeMax,5,600,1,"s");
            ENTRY_SIGNAL;
        };
    };

    // Long clouds of sand or snow that fly past with the wind. Works like "blowing" and shares its functions
    class plumes {
        runOn = "server";
        onApply  = QFUNC(apply);
        onUpdate = QFUNC(update);
        onRemove = QFUNC(remove);
        property = "plumes";
        stackable = 1;

        class entries {
            class cloudlet {
                type = "string";
                fixed = 1;
            };
            class cloudletNight {
                type = "string";
                allowEmpty = 1;
                fixed = 1;
            };
            class kinds {
                type = "class";
                fixed = 1;
            };
            ENTRY_NUMBER(spots,0,30,1,"");
            // the lowest value is MIN_INTERVAL of storm_core_particle_fnc_getInterval
            ENTRY_NUMBER(spotInterval,0.001,1,0.0001,"s");
            ENTRY_NUMBER(spotIntervalNight,0,1,0.0001,"s");
            ENTRY_NUMBER(radius,5,100,1,"m");
            ENTRY_NUMBER(windTime,0,10,0.1,"s");
            ENTRY_NUMBER(height,0,10,0.01,"m");
            ENTRY_NUMBER(placeHeight,0,10,0.01,"m");
            ENTRY_NUMBER(burstTime,0.5,30,0.1,"s");
            ENTRY_NUMBER(pauseTime,0,60,0.5,"s");
            ENTRY_NUMBER(lifeMin,5,600,1,"s");
            ENTRY_NUMBER(lifeMax,5,600,1,"s");
            ENTRY_SIGNAL;
        };
    };
};

class CfgStorm_EffectPresets {
    class GVAR(base) {
        scope = 0;
        effect = "blowing";

        // class in CfgCloudlets of any loaded mod. Its particles have to lie along the wind, see storm_fx_blowing_fnc_alignSource
        cloudlet = "";
        // the same at night, optional. Lamps light up particles but not the fog
        cloudletNight = "";

        // spots around a group of players at intensity 1. Half the intensity gives half of them
        spots = 12;
        // Seconds between two streaks, all spots together and as if they all blew all the time. So many that these thin streaks lie over
        // each other
        interval = 0.019;
        // metres around a player that the streaks fly through
        radius = 20;
        // they start this many seconds of wind before that
        windTime = 2;
        // metres above the ground, and how much higher they can be
        height = 0.1;
        placeHeight = 0.06;
        // Seconds of a burst, and of the pause until the next one at the same spot. Long enough for a long band: after a second it is
        // only a lump
        burstTime = 2.5;
        pauseTime = 4;
        // seconds a spot stays. Every spot gets a random time in between
        lifeMin = 8;
        lifeMax = 16;

        // value of the world that the streaks follow, and where the intensity is 0 and 1. "": only the storm counts
        signal = "";
        signalMin = 5;
        signalMax = 14;
    };

    // Streamers: long, thin bands of sand or snow over the ground. About 100 live streaks around a group at full intensity
    class GVAR(SandStreamers): GVAR(base) {
        scope = 2;
        cloudlet = QGVAR(SandStreamers);
        cloudletNight = QGVAR(SandStreamers_Night);
        signal = "wind";
    };
    class GVAR(SnowStreamers): GVAR(SandStreamers) {
        cloudlet = QGVAR(SnowStreamers);
        cloudletNight = QGVAR(SnowStreamers_Night);
        // snow is lighter than sand
        signalMin = 3;
        signalMax = 8;
    };


    class GVAR(base_plumes) {
        scope = 0;
        effect = "plumes";

        // class in CfgCloudlets of any loaded mod, and the same at night, optional
        cloudlet = "";
        cloudletNight = "";

        // spots around a group of players at intensity 1. Half the intensity gives half of them
        spots = 8;
        // Seconds between two particles of one spot while it blows. At night: 0 for the same as by day
        spotInterval = 0.017;
        spotIntervalNight = 0;
        // metres around a player that the clouds fly through
        radius = 28;
        // they start this many seconds of wind before that
        windTime = 2;
        // metres above the ground, and how much higher they can be
        height = 1.5;
        placeHeight = 2;
        // Seconds of a burst, and of the pause until the next one at the same spot. Shorter and denser bursts make balls with an edge
        burstTime = 3;
        pauseTime = 2;
        // seconds a spot stays. Every spot gets a random time in between
        lifeMin = 8;
        lifeMax = 16;

        // Optional: different clouds in one preset. The server picks one for every spot, so all players see the same. "share" says how often
        // compared with the others. Every other entry replaces the one of the preset: cloudlet, cloudletNight, spotInterval,
        // spotIntervalNight, height, placeHeight, and radius if it is smaller
        class kinds {};

        // value of the world that the clouds follow, and where the intensity is 0 and 1. "": only the storm counts
        signal = "";
        signalMin = 5;
        signalMax = 14;
    };

    // Plumes: about 2,700 live particles around a group at full intensity, also at night
    class GVAR(SandPlumes): GVAR(base_plumes) {
        scope = 2;
        cloudlet = QGVAR(SandPlumes);
        cloudletNight = QGVAR(SandPlumes_Night);
        spots = 16;
        spotIntervalNight = 0.015;
        radius = 35;
        signal = "wind";
        class kinds {
            class Normal {
                share = 5;
                radius = 28;
            };
            class Dark {
                share = 4;
                radius = 28;
                cloudlet = QGVAR(SandPlumes_Dark);
                spotInterval = 0.0272;
                spotIntervalNight = 0.024;
            };
            // above the horizon
            class High {
                share = 7;
                cloudlet = QGVAR(SandPlumes_High);
                spotInterval = 0.0154;
                spotIntervalNight = 0.014;
                height = 4;
                placeHeight = 7;
            };
        };
    };
    // the same number
    class GVAR(SnowPlumes): GVAR(base_plumes) {
        scope = 2;
        cloudlet = QGVAR(SnowPlumes);
        cloudletNight = QGVAR(SnowPlumes_Night);
        spotInterval = 0.008;
        signal = "wind";
        // as for the streamers
        signalMin = 3;
        signalMax = 8;
    };
};
