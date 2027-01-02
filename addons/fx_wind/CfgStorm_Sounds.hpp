    // The sounds of the wind, all of them follow the signal "wind". Included in CfgStorm_EffectPresets

    // 2D layers of the steady wind. They play all the time, also without a storm, so a storm doesn't have to name them, see
    // storm_fx_wind_fnc_soundTick. Light wind can just be heard, 15 m/s is loud, and in a strong storm a deeper roar joins in
    class GVAR(AmbienceWind): EGVAR(core_sound,base) {
        scope = 2;
        type = "ambience";
        sounds[] = {QGVAR(AmbienceWind1), QGVAR(AmbienceWind2), QGVAR(AmbienceWind3)};
        volume = 1.8;
        signal = "wind";
        signalMin = 2;
        signalMax = 20;
    };
    class GVAR(AmbienceHurricane): EGVAR(core_sound,base) {
        scope = 2;
        type = "ambience";
        sounds[] = {QGVAR(AmbienceHurricane1), QGVAR(AmbienceHurricane2), QGVAR(AmbienceHurricane3)};
        volume = 1.4;
        signal = "wind";
        signalMin = 16;
        signalMax = 32;
    };


    class GVAR(Corners): EGVAR(core_sound,base) {
        scope = 2;
        type = "corner";
        sounds[] = {QGVAR(WindBurst1), QGVAR(WindBurst2), QGVAR(WindBurst3), QGVAR(WindBurst4), QGVAR(WindBurst5)};
        distanceMin = 10;
        distanceMax = 75;
        pauseMin = 2;
        signal = "wind";
    };


    class GVAR(WindLong): EGVAR(core_sound,base) {
        scope = 2;
        sounds[] = {QGVAR(WindLong1), QGVAR(WindLong2)};
        direction = "WIND";
        distanceMin = 250;
        distanceMax = 1000;
        signal = "wind";
    };


    class GVAR(WindBursts): EGVAR(core_sound,base) {
        scope = 2;
        sounds[] = {QGVAR(WindBurst1), QGVAR(WindBurst2), QGVAR(WindBurst3), QGVAR(WindBurst4), QGVAR(WindBurst5)};
        signal = "wind";
    };


    // single gusts close by, from upwind, only in stronger wind. For now they come at random times.
    // To play one when a gust of the storm's own wind rises: the server sends a CBA event to all clients when a gust starts.
    // Its handler sets "pauseStart" of this slot in storm_core_sound_slots to -1e6, and storm_core_sound_fnc_tick plays the next gust
    // at once. With pauseMin and pauseMax at 1e6 they then come only with a gust of the wind
    class GVAR(Gusts): EGVAR(core_sound,base) {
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
