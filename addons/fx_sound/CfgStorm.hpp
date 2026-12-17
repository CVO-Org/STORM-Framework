class CfgStorm_Effects {
    class sound {
        runOn = "client";
        onApply = QFUNC(apply);
        onUpdate = QFUNC(update);
        onRemove = QFUNC(remove);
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

        // "ambience"
        // volume at intensity 1, 0 to 5
        volume = 1;
        // silent up to this intensity
        intensityStart = 0;
        // seconds between two starts. The sounds have to be longer by the time they fade
        interval = 15;
    };


    // 2D layers for the whole storm. The hurricane joins in when it gets strong
    class GVAR(AmbienceWind): GVAR(base) {
        scope = 2;
        type = "ambience";
        sounds[] = {QGVAR(AmbienceWind1), QGVAR(AmbienceWind2), QGVAR(AmbienceWind3)};
        volume = 1.8;
    };
    class GVAR(AmbienceHurricane): GVAR(base) {
        scope = 2;
        type = "ambience";
        sounds[] = {QGVAR(AmbienceHurricane1), QGVAR(AmbienceHurricane2), QGVAR(AmbienceHurricane3)};
        volume = 1.4;
        intensityStart = 0.5;
    };


    class GVAR(Corners): GVAR(base) {
        scope = 2;
        type = "corner";
        sounds[] = {QGVAR(WindBurst1), QGVAR(WindBurst2), QGVAR(WindBurst3), QGVAR(WindBurst4), QGVAR(WindBurst5)};
        distanceMin = 10;
        distanceMax = 75;
        pauseMin = 2;
    };


    class GVAR(WindLong): GVAR(base) {
        scope = 2;
        sounds[] = {QGVAR(WindLong1), QGVAR(WindLong2)};
        direction = "WIND";
        distanceMin = 250;
        distanceMax = 1000;
    };


    class GVAR(WindBursts): GVAR(base) {
        scope = 2;
        sounds[] = {QGVAR(WindBurst1), QGVAR(WindBurst2), QGVAR(WindBurst3), QGVAR(WindBurst4), QGVAR(WindBurst5)};
    };
};
