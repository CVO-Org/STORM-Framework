class CfgSounds {
    class GVAR(base) {
        titles[] = {0, ""};
        forceTitles = 0;
        titlesStructured = 0;
    };

    // about a minute each, for the preset WindLong
    class GVAR(WindLong1): GVAR(base) {
        name = CSTRING(WindLong1);
        sound[] = {PATH_TO_ADDON_2(data,hurricane.ogg), "db+20", 1, 5000};
    };
    class GVAR(WindLong2): GVAR(base) {
        name = CSTRING(WindLong2);
        sound[] = {PATH_TO_ADDON_2(data,strong_wind.ogg), "db+20", 1, 5000};
    };

    // 4 to 16 seconds, for the preset WindBursts
    class GVAR(WindBurst1): GVAR(base) {
        name = CSTRING(WindBurst1);
        sound[] = {PATH_TO_ADDON_2(data,windburst_1.ogg), "db+20", 1, 250};
    };
    class GVAR(WindBurst2): GVAR(base) {
        name = CSTRING(WindBurst2);
        sound[] = {PATH_TO_ADDON_2(data,windburst_2.ogg), "db+20", 1, 250};
    };
    class GVAR(WindBurst3): GVAR(base) {
        name = CSTRING(WindBurst3);
        sound[] = {PATH_TO_ADDON_2(data,windburst_3_dr.ogg), "db+20", 1, 250};
    };
    class GVAR(WindBurst4): GVAR(base) {
        name = CSTRING(WindBurst4);
        sound[] = {PATH_TO_ADDON_2(data,windburst_4_st.ogg), "db+20", 1, 250};
    };
    // like wind in treetops
    class GVAR(WindBurst5): GVAR(base) {
        name = CSTRING(WindBurst5);
        sound[] = {PATH_TO_ADDON_2(data,sandstorm.ogg), "db+20", 1, 250};
    };

    // sections of the two long sounds for the ambience presets: 20 seconds, fading in and out for 5 seconds at each end
    class GVAR(AmbienceWind1): GVAR(base) {
        name = CSTRING(AmbienceWind1);
        sound[] = {PATH_TO_ADDON_2(data,ambience_wind_1.ogg), 1, 1};
    };
    class GVAR(AmbienceWind2): GVAR(base) {
        name = CSTRING(AmbienceWind2);
        sound[] = {PATH_TO_ADDON_2(data,ambience_wind_2.ogg), 1, 1};
    };
    class GVAR(AmbienceWind3): GVAR(base) {
        name = CSTRING(AmbienceWind3);
        sound[] = {PATH_TO_ADDON_2(data,ambience_wind_3.ogg), 1, 1};
    };
    class GVAR(AmbienceHurricane1): GVAR(base) {
        name = CSTRING(AmbienceHurricane1);
        sound[] = {PATH_TO_ADDON_2(data,ambience_hurricane_1.ogg), 1, 1};
    };
    class GVAR(AmbienceHurricane2): GVAR(base) {
        name = CSTRING(AmbienceHurricane2);
        sound[] = {PATH_TO_ADDON_2(data,ambience_hurricane_2.ogg), 1, 1};
    };
    class GVAR(AmbienceHurricane3): GVAR(base) {
        name = CSTRING(AmbienceHurricane3);
        sound[] = {PATH_TO_ADDON_2(data,ambience_hurricane_3.ogg), 1, 1};
    };
};
