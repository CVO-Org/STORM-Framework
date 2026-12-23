// Your sound files. effects\sound.hpp uses these classes.
// The files are .ogg, mono (one channel), in the folder "data".
class CfgSounds {
    class mytag_sound_Gust1 {
        name = "Gust 1";
        // file, volume, pitch, range in metres. STORM doesn't use this range, it makes its own from distanceMax in effects\sound.hpp
        sound[] = {"\mytag\mystorms\addons\storms\data\gust_1.ogg", "db+10", 1, 250};
        titles[] = {0, ""};
    };
};
