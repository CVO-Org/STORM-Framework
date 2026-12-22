// Your sound files. effects\sound.hpp uses these classes.
// The files are .ogg, mono (one channel), in the folder "data".
class CfgSounds {
    class mytag_sound_Gust1 {
        name = "Gust 1";
        // file, volume, pitch, how many metres away you can still hear it
        sound[] = {"\mytag\mystorms\addons\storms\data\gust_1.ogg", "db+10", 1, 250};
        titles[] = {0, ""};
    };
};
