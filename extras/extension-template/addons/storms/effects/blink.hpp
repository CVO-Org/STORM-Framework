// Blinking: players without eye protection have to blink outside.
class storm_sfx_blink_base;

class mytag_blink_RedDust: storm_sfx_blink_base {
    scope = 2;

    pauseMin = 8;           // seconds between two blinks in the full storm, at least 3
    pauseMax = 60;          // and in a very weak one
    duration = 0.35;        // seconds one blink takes, 0.1 to 1
    darkness = 0.9;         // 0: not dark at all, 1: black
    blur = 1.5;             // 0: none
};
