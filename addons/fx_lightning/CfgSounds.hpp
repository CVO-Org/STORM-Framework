// the thunder of the game's own lightning strike
class CfgSounds {
    class GVAR(Thunder1) {
        name = CSTRING(Thunder1);
        sound[] = {"\A3\Sounds_F\ambient\thunder\thunder_02.wss", "db+20", 1, 3000};
        titles[] = {0, ""};
    };
    class GVAR(Thunder2): GVAR(Thunder1) {
        name = CSTRING(Thunder2);
        sound[] = {"\A3\Sounds_F\ambient\thunder\thunder_03.wss", "db+20", 1, 3000};
    };
    class GVAR(Thunder3): GVAR(Thunder1) {
        name = CSTRING(Thunder3);
        sound[] = {"\A3\Sounds_F\ambient\thunder\thunder_06.wss", "db+20", 1, 3000};
    };
};
