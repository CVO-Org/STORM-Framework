#include "\zrn\storm\addons\core\script_entries.hpp"

class CfgStorm_Effects {
    class sound {
        runOn = "client";
        onApply = QFUNC(apply);
        onUpdate = QFUNC(update);
        onRemove = QFUNC(remove);
        property = "sounds";
        stackable = 1;

        class entries {
            class type {
                type = "enum";
                values[] = {"around", "corner", "ambience"};
                ENTRY_TEXTS(type);
            };
            // classes in CfgSounds. Can't be changed: a mission can't add sounds to a running game, only to its own config
            class sounds {
                type = "array";
                elementType = "string";
                fixed = 1;
            };
            // "WIND", "RAND" or degrees
            class direction {
                type = "enum";
                values[] = {"WIND", "RAND"};
                min = 0;
                max = 360;
                step = 1;
                unit = "°";
                ENTRY_TEXTS(direction);
            };
            ENTRY_NUMBER(distanceMin,0,2000,5,"m");
            ENTRY_NUMBER(distanceMax,0,2000,5,"m");
            ENTRY_NUMBER(pauseMin,0,600,1,"s");
            ENTRY_NUMBER(pauseMax,0,600,1,"s");
            ENTRY_NUMBER(intensityStart,0,0.95,0.05,"");
            ENTRY_NUMBER(volume,0,5,0.1,"");
            ENTRY_NUMBER(interval,1,120,1,"s");
            ENTRY_SIGNAL;
        };
    };
};

class CfgStorm_EffectPresets {
    class GVAR(base) {
        scope = 0;
        effect = "sound";

        // "around":   3D, somewhere around the player
        // "corner":   3D, at the corners of buildings nearby. In open terrain like "around", but rarely
        // "ambience": 2D, without a break. The sounds must fade in and out, because they overlap
        type = "around";

        // classes in CfgSounds, from the mission or any loaded mod. Each one plays once before the first one comes again
        sounds[] = {};

        // "around" and "corner"
        // Where the sound comes from: "WIND" (upwind), "RAND" (any direction) or a fixed one in degrees
        direction = "RAND";

        // metres from the player, at intensity 1 and near 0
        distanceMin = 5;
        distanceMax = 50;

        // seconds between the end of a sound and the next one, at intensity 1 and near 0
        pauseMin = 0;
        pauseMax = 30;

        // all types: silent up to this intensity
        intensityStart = 0;

        // value of the world that the sound follows, and where the intensity is 0 and 1. "": only the storm counts
        signal = "";
        signalMin = 3;
        signalMax = 12;

        // "ambience"
        // volume at intensity 1, 0 to 5
        volume = 1;
        // seconds between two starts. The sounds have to be longer by the time they fade
        interval = 15;
    };


    // 2D layers of the steady wind. They play all the time, also without a storm, so a storm doesn't have to name them, see
    // storm_fx_sound_fnc_windTick. Light wind can just be heard, 15 m/s is loud, and in a strong storm a deeper roar joins in
    class GVAR(AmbienceWind): GVAR(base) {
        scope = 2;
        type = "ambience";
        sounds[] = {QGVAR(AmbienceWind1), QGVAR(AmbienceWind2), QGVAR(AmbienceWind3)};
        volume = 1.8;
        signal = "wind";
        signalMin = 2;
        signalMax = 20;
    };
    class GVAR(AmbienceHurricane): GVAR(base) {
        scope = 2;
        type = "ambience";
        sounds[] = {QGVAR(AmbienceHurricane1), QGVAR(AmbienceHurricane2), QGVAR(AmbienceHurricane3)};
        volume = 1.4;
        signal = "wind";
        signalMin = 16;
        signalMax = 32;
    };
    // hailstones that patter down everywhere around the player. The single large ones are in sfx_debris
    class GVAR(AmbienceHail): GVAR(base) {
        scope = 2;
        type = "ambience";
        sounds[] = {QGVAR(AmbienceHail1), QGVAR(AmbienceHail2), QGVAR(AmbienceHail3)};
        volume = 1.8;
    };


    class GVAR(Corners): GVAR(base) {
        scope = 2;
        type = "corner";
        sounds[] = {QGVAR(WindBurst1), QGVAR(WindBurst2), QGVAR(WindBurst3), QGVAR(WindBurst4), QGVAR(WindBurst5)};
        distanceMin = 10;
        distanceMax = 75;
        pauseMin = 2;
        signal = "wind";
    };


    class GVAR(WindLong): GVAR(base) {
        scope = 2;
        sounds[] = {QGVAR(WindLong1), QGVAR(WindLong2)};
        direction = "WIND";
        distanceMin = 250;
        distanceMax = 1000;
        signal = "wind";
    };


    class GVAR(WindBursts): GVAR(base) {
        scope = 2;
        sounds[] = {QGVAR(WindBurst1), QGVAR(WindBurst2), QGVAR(WindBurst3), QGVAR(WindBurst4), QGVAR(WindBurst5)};
        signal = "wind";
    };


    // single gusts close by, from upwind, only in stronger wind. For now they come at random times.
    // To play one when a gust of the storm's own wind rises: the server sends a CBA event to all clients when a gust starts.
    // Its handler sets "pauseStart" of this slot in storm_fx_sound_slots to -1e6, and storm_fx_sound_fnc_tick plays the next gust
    // at once. With pauseMin and pauseMax at 1e6 they then come only with a gust of the wind
    class GVAR(Gusts): GVAR(base) {
        scope = 2;
        sounds[] = {QGVAR(Gust1), QGVAR(Gust2), QGVAR(Gust3), QGVAR(Gust4), QGVAR(Gust5), QGVAR(Gust6), QGVAR(Gust7), QGVAR(Gust8)};
        direction = "WIND";
        distanceMin = 5;
        distanceMax = 40;
        pauseMin = 3;
        pauseMax = 25;
        signal = "wind";
        signalMin = 8;
        signalMax = 20;
    };
};
