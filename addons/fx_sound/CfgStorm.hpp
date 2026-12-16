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

        // classes in CfgSounds, from the mission or any loaded mod. Each one plays once before the first one comes again
        sounds[] = {};

        // Where the sound comes from: "WIND" (upwind), "RAND" (any direction) or a fixed one in degrees
        direction = "RAND";

        // metres from the player, at intensity 1 and near 0
        distanceMin = 5;
        distanceMax = 50;

        // seconds between the end of a sound and the next one, at intensity 1 and near 0
        pauseMin = 0;
        pauseMax = 30;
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
