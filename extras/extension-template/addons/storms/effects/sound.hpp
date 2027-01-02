// Sound: plays sounds around the player, one after the other. The sound files are in CfgSounds.hpp.
class storm_core_sound_base;

class mytag_sound_Wind: storm_core_sound_base {
    scope = 2;

    // "around": somewhere around the player. "corner": at the corners of buildings.
    // "ambience": everywhere, without a break
    type = "around";
    sounds[] = {"mytag_sound_Gust1"};       // classes in CfgSounds.hpp, better more than one

    direction = "WIND";     // "WIND": from where the wind comes, "RAND": from anywhere
    distanceMin = 5;        // metres from the player in the full storm
    distanceMax = 40;       // and in a very weak one
    pauseMin = 2;           // seconds of silence between two sounds in the full storm
    pauseMax = 25;          // and in a very weak one
};
