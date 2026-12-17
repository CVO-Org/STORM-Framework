    // Colours of the storms in addons\presets\CfgStorm_More.hpp. Included at the end of CfgStorm_EffectPresets.

    // dark and nearly without colour, with a reddish light
    class GVAR(CC_Ash): GVAR(CC_base) {
        scope = 2;
        brightness = 0.7;
        contrast = 0.95;
        blending_rgba[] = {0.35, 0.12, 0.05, 0.1};
        colorization_rgba[] = {1.2, 0.9, 0.75, 0.4};
    };

    // washed out, with a sickly yellow green
    class GVAR(CC_Fallout): GVAR(CC_base) {
        scope = 2;
        brightness = 0.9;
        contrast = 0.85;
        offset = 0.03;
        blending_rgba[] = {0.5, 0.55, 0.3, 0.08};
        colorization_rgba[] = {1.02, 1.05, 0.8, 0.3};
    };
