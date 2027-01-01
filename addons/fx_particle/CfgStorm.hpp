#include "\zrn\storm\addons\core\script_entries.hpp"

class CfgStorm_Effects {
    class particle {
        runOn = "client";
        onApply = QFUNC(apply);
        onUpdate = QFUNC(update);
        onRemove = QFUNC(remove);
        property = "particles";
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
            class cloudletInside {
                type = "string";
                allowEmpty = 1;
                fixed = 1;
            };
            // the lowest value is MIN_INTERVAL in fn_getInterval.sqf
            ENTRY_NUMBER(interval,0.001,1,0.0001,"s");
            ENTRY_NUMBER(intervalNight,0,1,0.0001,"s");
            ENTRY_NUMBER(leadTime,0,20,0.1,"s");
            ENTRY_NUMBER(leadTimeAir,0,30,0.1,"s");
            ENTRY_NUMBER(windTime,0,10,0.1,"s");
            ENTRY_NUMBER(height,-5,50,0.1,"m");
            ENTRY_NUMBER(holdTime,0,10,0.05,"s");
            ENTRY_NUMBER(pauseTime,0,60,0.5,"s");
            ENTRY_NUMBER(sources,1,16,1,"");
            ENTRY_NUMBER(followWind,0,1,0.05,"");
            ENTRY_NUMBER(placeRadius,0,200,1,"m");
            ENTRY_NUMBER(placeHeight,0,50,0.5,"m");
            ENTRY_NUMBER(intensityStart,0,0.95,0.05,"");
            ENTRY_NUMBER(altitudeMax,0,500,5,"m");
            ENTRY_BOOL(needsRain);
        };
    };
};

class CfgStorm_EffectPresets {
    class GVAR(base) {
        scope = 0;
        effect = "particle";

        // class in CfgCloudlets of any loaded mod or the base game. It can't come from a mission
        cloudlet = "";
        // seconds between two particles at intensity 1, at least 0.001. Half the intensity gives half the particles
        interval = 0.01;
        // the same at night, both optional. Lamps light up particles but not the fog, so dust has to be darker and fainter then
        cloudletNight = "";
        intervalNight = 0;
        // Optional, for everything that falls or flies: the class while the player is in a building or under a roof. Particles go
        // through roofs and walls. So there are more sources then, and they only stand where the way of the particles is free.
        // Needs a small positionVar and no circleRadius. Without it, nothing changes in a building
        cloudletInside = "";

        // nothing below this intensity, and all of it at 1
        intensityStart = 0;
        // 1: never more than the rain of the moment, and nothing while it snows
        needsRain = 0;
        // Metres above the ground up to which there are particles, for everything that belongs to the ground: no leaves around a
        // helicopter. 0: at any height
        altitudeMax = 0;

        // The source flies ahead, so that the particles are there when the player arrives
        // seconds ahead of the player
        leadTime = 5;
        // the same in aircraft
        leadTimeAir = 9;
        // seconds upwind of the player
        windTime = 2;
        // metres above the player. With a holdTime: above the ground
        height = 2;

        // Sand or snow in bands and groups: a source stays at one place, then it jumps to the next one.
        // Seconds at one place, 0: always at the player
        holdTime = 0;
        // Only with a holdTime: single gusts. Seconds without particles between two places, about, at intensity 1. Up to twice as long in
        // a weak storm. 0: no pause
        pauseTime = 0;
        // how many places at the same time. They share the interval, so the number of particles stays the same
        sources = 1;
        // 0: it stands still, and the wind draws the particles out into a band. 1: it flies with the wind, for a dense group
        followWind = 0;
        // metres around the player in which the places are, and how much higher than height they can be
        placeRadius = 25;
        placeHeight = 0;
    };


    class GVAR(Dust_35): GVAR(base) {
        scope = 2;
        cloudlet = QGVAR(Dust_35);
        interval = 0.0114;      // the upper layer is Dust_High
        leadTime = 4;
        leadTimeAir = 6;
        windTime = 4;           // they fly with the wind for 12 seconds
    };
    class GVAR(Dust_50): GVAR(Dust_35) {
        cloudlet = QGVAR(Dust_50);
    };
    class GVAR(Dust_100): GVAR(Dust_35) {
        cloudlet = QGVAR(Dust_100);
    };
    // the upper layer of the dust, for a storm with one of the three above
    class GVAR(Dust_High): GVAR(Dust_35) {
        cloudlet = QGVAR(Dust_High);
        interval = 0.06;
    };


    class GVAR(SnowBurst_35): GVAR(base) {
        scope = 2;
        cloudlet = QGVAR(SnowBurst_35);
        interval = 0.008;
        leadTime = 4;
        leadTimeAir = 6;
        windTime = 4;
    };
    class GVAR(SnowBurst_50): GVAR(SnowBurst_35) {
        cloudlet = QGVAR(SnowBurst_50);
    };
    class GVAR(SnowBurst_75): GVAR(SnowBurst_35) {
        cloudlet = QGVAR(SnowBurst_75);
    };


    class GVAR(Branches): GVAR(base) {
        scope = 2;
        cloudlet = QGVAR(Branches);
        cloudletInside = QGVAR(Branches_Inside);
        interval = 0.05;
        altitudeMax = 60;
    };
    // half of them, for the sandstorms: there are few trees in the sand
    class GVAR(Branches_Light): GVAR(Branches) {
        interval = 0.1;
    };


    class GVAR(Snow): GVAR(base) {
        scope = 2;
        cloudlet = QGVAR(Snow);
        cloudletInside = QGVAR(Snow_Inside);
        interval = 0.001;
        leadTime = 2;
        leadTimeAir = 3;
        windTime = 1.5;
        height = 11;
    };
    class GVAR(Snow_25): GVAR(Snow) {
        cloudlet = QGVAR(Snow_25);
    };

    #include "CfgStorm_More.hpp"
    #include "CfgStorm_Sand.hpp"
    #include "CfgStorm_Own.hpp"
};
