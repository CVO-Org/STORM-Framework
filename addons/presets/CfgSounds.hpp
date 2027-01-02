class CfgSounds {
    class GVAR(base) {
        titles[] = {0, ""};
        forceTitles = 0;
        titlesStructured = 0;
    };

    // 20 seconds, fading in and out for 5 seconds at each end, for an ambience preset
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
};
