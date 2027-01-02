    // Colours of the storms in CfgStorm_More.hpp. Included in CfgStorm_EffectPresets.

    // dark and nearly without colour, with a reddish light
    class GVAR(CC_Ash): EGVAR(core_post,CC_base) {
        scope = 2;
        brightness = 0.7;
        contrast = 0.95;
        blending_rgba[] = {0.35, 0.12, 0.05, 0.1};
        colorization_rgba[] = {1.2, 0.9, 0.75, 0.4};
    };

    // the end of the world: dark and hard, lit by fire
    class GVAR(CC_Armageddon): EGVAR(core_post,CC_base) {
        scope = 2;
        brightness = 0.9;
        contrast = 1.2;
        offset = -0.02;
        blending_rgba[] = {0.6, 0.15, 0.02, 0.07};
        // the flames keep their colour, so only a little of the picture turns grey
        colorization_rgba[] = {1.4, 0.85, 0.55, 0.75};
    };

    // washed out, with a sickly yellow green
    class GVAR(CC_Fallout): EGVAR(core_post,CC_base) {
        scope = 2;
        brightness = 0.9;
        contrast = 0.85;
        offset = 0.03;
        blending_rgba[] = {0.5, 0.55, 0.3, 0.08};
        colorization_rgba[] = {1.02, 1.05, 0.8, 0.3};
    };


    // a hot day without clouds: clear, bright, with hard shadows and golden light
    class GVAR(CC_Heat): EGVAR(core_post,CC_base) {
        scope = 2;
        contrast = 1.1;
        blending_rgba[] = {1, 0.75, 0.4, 0.1};
        colorization_rgba[] = {1.1, 1, 0.78, 0.7};
    };


    // more sand colours. Unlike CC_Mars_Storm, everything else keeps a bit of its own colour
    class GVAR(CC_Sand_Red): EGVAR(core_post,CC_base) {
        scope = 2;
        brightness = 0.85;
        contrast = 0.95;
        colorization_rgba[] = {1.15, 0.55, 0.3, 0.2};
    };
    class GVAR(CC_Sand_Yellow): EGVAR(core_post,CC_base) {
        scope = 2;
        brightness = 0.95;
        contrast = 0.9;
        offset = 0.02;
        blending_rgba[] = {0.8, 0.65, 0.3, 0.15};
        colorization_rgba[] = {1.12, 0.95, 0.55, 0.3};
    };
    class GVAR(CC_Sand_Brown): EGVAR(core_post,CC_base) {
        scope = 2;
        brightness = 0.65;
        contrast = 0.95;
        blending_rgba[] = {0.3, 0.2, 0.1, 0.15};
        colorization_rgba[] = {1.15, 0.88, 0.6, 0.35};
    };


    // very cold air: pale, with a touch of blue
    class GVAR(CC_IceFog): EGVAR(core_post,CC_base) {
        scope = 2;
        brightness = 1.05;
        blending_rgba[] = {0.7, 0.85, 1, 0.08};
        colorization_rgba[] = {0.88, 1, 1.15, 0.4};
    };


    // warm rain in the tropics: dull and blue green
    class GVAR(CC_Monsoon): EGVAR(core_post,CC_base) {
        scope = 2;
        brightness = 0.85;
        contrast = 0.95;
        blending_rgba[] = {0.1, 0.35, 0.4, 0.08};
        colorization_rgba[] = {0.7, 1, 1.1, 0.8};
    };


    // Smoke of a wildfire with the sun behind it: amber, dark shapes, hardly any blue. Use it with Exposure_Smoke, which makes the day darker.
    // Bright by itself, so sparks and fires can glow
    class GVAR(CC_Wildfire): EGVAR(core_post,CC_base) {
        scope = 2;
        blending_rgba[] = {0.5, 0.25, 0.08, 0.04};
        colorization_rgba[] = {1.8, 0.93, 0.05, 0.5};
    };


    // The middle of a fire: deep orange, and even the night isn't black
    class GVAR(CC_Firestorm): EGVAR(core_post,CC_base) {
        scope = 2;
        blending_rgba[] = {0.9, 0.4, 0.05, 0.3};
        colorization_rgba[] = {1.8, 0.5, 0, 0.2};
    };
