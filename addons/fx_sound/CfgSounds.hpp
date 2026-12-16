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
};
