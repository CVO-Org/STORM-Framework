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
            // the lowest value is MIN_INTERVAL of storm_fx_particle_fnc_getInterval
            ENTRY_NUMBER(interval,0.001,1,0.0001,"s");
            ENTRY_NUMBER(radius,5,100,1,"m");
            ENTRY_NUMBER(windTime,0,10,0.1,"s");
            ENTRY_NUMBER(height,0,10,0.01,"m");
            ENTRY_NUMBER(placeHeight,0,10,0.01,"m");
            ENTRY_NUMBER(burstTime,0.5,30,0.1,"s");
            ENTRY_NUMBER(pauseTime,0,60,0.5,"s");
            ENTRY_NUMBER(lifeMin,5,600,5,"s");
            ENTRY_NUMBER(lifeMax,5,600,5,"s");
        };
    };
};

class CfgStorm_EffectPresets {
    class GVAR(base) {
        scope = 0;
        effect = "blowing";

        // class in CfgCloudlets of any loaded mod. Its particles have to lie along the wind, see storm_sfx_blowing_fnc_alignSource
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
        lifeMin = 20;
        lifeMax = 40;
    };

    // Streamers: long, thin bands of sand or snow over the ground. About 100 live streaks around a group at full intensity
    class GVAR(SandStreamers): GVAR(base) {
        scope = 2;
        cloudlet = QGVAR(SandStreamers);
        cloudletNight = QGVAR(SandStreamers_Night);
    };
    class GVAR(SnowStreamers): GVAR(SandStreamers) {
        cloudlet = QGVAR(SnowStreamers);
        cloudletNight = QGVAR(SnowStreamers_Night);
    };
};
