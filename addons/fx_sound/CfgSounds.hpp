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

    // 8 to 16 seconds, for the preset Gusts. CC0 recordings by ZIP.Creates on freesound.org, see data\LICENSE.md
    class GVAR(Gust1): GVAR(base) {
        name = CSTRING(Gust1);
        sound[] = {PATH_TO_ADDON_2(data,gust_1.ogg), "db+20", 1, 250};
    };
    class GVAR(Gust2): GVAR(base) {
        name = CSTRING(Gust2);
        sound[] = {PATH_TO_ADDON_2(data,gust_2.ogg), "db+20", 1, 250};
    };
    class GVAR(Gust3): GVAR(base) {
        name = CSTRING(Gust3);
        sound[] = {PATH_TO_ADDON_2(data,gust_3.ogg), "db+20", 1, 250};
    };
    class GVAR(Gust4): GVAR(base) {
        name = CSTRING(Gust4);
        sound[] = {PATH_TO_ADDON_2(data,gust_4.ogg), "db+20", 1, 250};
    };
    class GVAR(Gust5): GVAR(base) {
        name = CSTRING(Gust5);
        sound[] = {PATH_TO_ADDON_2(data,gust_5.ogg), "db+20", 1, 250};
    };
    class GVAR(Gust6): GVAR(base) {
        name = CSTRING(Gust6);
        sound[] = {PATH_TO_ADDON_2(data,gust_6.ogg), "db+20", 1, 250};
    };
    class GVAR(Gust7): GVAR(base) {
        name = CSTRING(Gust7);
        sound[] = {PATH_TO_ADDON_2(data,gust_7.ogg), "db+20", 1, 250};
    };
    class GVAR(Gust8): GVAR(base) {
        name = CSTRING(Gust8);
        sound[] = {PATH_TO_ADDON_2(data,gust_8.ogg), "db+20", 1, 250};
    };

    // sections of the two long sounds for the ambience presets: 20 seconds, fading in and out for 5 seconds at each end
    class GVAR(AmbienceHail1): GVAR(base) {
        name = CSTRING(AmbienceHail1);
        sound[] = {PATH_TO_ADDON_2(data,ambience_hail_1.ogg), 1, 1};
    };
    class GVAR(AmbienceHail2): GVAR(base) {
        name = CSTRING(AmbienceHail2);
        sound[] = {PATH_TO_ADDON_2(data,ambience_hail_2.ogg), 1, 1};
    };
    class GVAR(AmbienceHail3): GVAR(base) {
        name = CSTRING(AmbienceHail3);
        sound[] = {PATH_TO_ADDON_2(data,ambience_hail_3.ogg), 1, 1};
    };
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

    // the gusts in 2D, for the wind of the game (storm_fx_sound_fnc_windTick)
    class GVAR(WindGust1): GVAR(Gust1) {
        sound[] = {PATH_TO_ADDON_2(data,gust_1.ogg), 1, 1};
    };
    class GVAR(WindGust2): GVAR(Gust2) {
        sound[] = {PATH_TO_ADDON_2(data,gust_2.ogg), 1, 1};
    };
    class GVAR(WindGust3): GVAR(Gust3) {
        sound[] = {PATH_TO_ADDON_2(data,gust_3.ogg), 1, 1};
    };
    class GVAR(WindGust4): GVAR(Gust4) {
        sound[] = {PATH_TO_ADDON_2(data,gust_4.ogg), 1, 1};
    };
    class GVAR(WindGust5): GVAR(Gust5) {
        sound[] = {PATH_TO_ADDON_2(data,gust_5.ogg), 1, 1};
    };
    class GVAR(WindGust6): GVAR(Gust6) {
        sound[] = {PATH_TO_ADDON_2(data,gust_6.ogg), 1, 1};
    };
    class GVAR(WindGust7): GVAR(Gust7) {
        sound[] = {PATH_TO_ADDON_2(data,gust_7.ogg), 1, 1};
    };
    class GVAR(WindGust8): GVAR(Gust8) {
        sound[] = {PATH_TO_ADDON_2(data,gust_8.ogg), 1, 1};
    };
};
