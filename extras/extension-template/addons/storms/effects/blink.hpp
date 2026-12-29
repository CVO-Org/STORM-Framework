// Blinking: the storm irritates the eyes of players who are outside without eye protection. Then the lids close a bit, and now and
// then they blink a few times.
class storm_sfx_blink_base;

class mytag_blink_RedDust: storm_sfx_blink_base {
    scope = 2;

    irritation = 3;         // how fast the eyes get irritated. 3: sand, 1.5: snow, 0.5: only strong wind
    darkness = 0.9;         // of the lids. 0: not dark at all, 1: black
    blur = 1.5;             // of a blink. 0: none
    gogglesDust = 1.2;      // how fast dust collects on ACE goggles. 1.2: a bit more every 85 seconds, 0: never
};
