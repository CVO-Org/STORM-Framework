    // Post-processing. Included in CfgStorm_EffectPresets

    // --- Exposure
    class GVAR(Exposure_Dark): EGVAR(core_post,Exposure_base) {
        scope = 2;
        darken = 4;
    };
    // dense smoke in front of the sun
    class GVAR(Exposure_Smoke): GVAR(Exposure_Dark) {
        darken = 2.2;
    };


    // --- Colour corrections
    class GVAR(CC_Alias): EGVAR(core_post,CC_base) {
        scope = 2;
        brightness = 0.86;
        offset = 0.01;
        blending_rgba[] = {-0.14, 0.17, 0.33, -0.14};
        colorization_rgba[] = {0.86, -0.4, 0.86, 0.86};
        desaturation_rgb0[] = {-0.57, 0.86, -1.2, 0.86};
    };

    class GVAR(CC_01): EGVAR(core_post,CC_base) {
        scope = 2;
        brightness = 0.98;
        contrast = 0.93;
        offset = 0.08;
        blending_rgba[] = {-0.28, -0.28, -0.81, -0.04};
        colorization_rgba[] = {1.23, 0.44, -0.54, 0.57};
        desaturation_rgb0[] = {0.33, 0.33, 0.33, 0};
    };

    class GVAR(CC_Mars_Storm): EGVAR(core_post,CC_base) {
        scope = 2;
        brightness = 0.8;
        contrast = 0.8;
        offset = 0.05;
        blending_rgba[] = {0.5, -0.1, -0.6, 0.2};
        colorization_rgba[] = {-0.4, 1, 2.4, 1.3};
        desaturation_rgb0[] = {0.33, 0.33, 0.33, 0};
    };
    // half of it, so that the shades of moving sand stay visible
    class GVAR(CC_Mars_Storm_50): GVAR(CC_Mars_Storm) {
        minimum = 0.8;
        brightness = 0.9;
        contrast = 0.9;
        offset = 0.025;
        blending_rgba[] = {0.5, -0.1, -0.6, 0.1};
        colorization_rgba[] = {-0.4, 1, 2.4, 1.15};
    };

    class GVAR(CC_Muted_Green_Yellow): EGVAR(core_post,CC_base) {
        scope = 2;
        brightness = 0.8;
        blending_rgba[] = {0.14, 1.16, 0.26, 0.04};
        colorization_rgba[] = {0.34, 0.89, 1.03, 1.22};
        desaturation_rgb0[] = {-0.63, 1.73, 0.33, 0};
    };

    class GVAR(CC_Muted_Pale_Blue): EGVAR(core_post,CC_base) {
        scope = 2;
        brightness = 1.07;
        contrast = 0.9;
        blending_rgba[] = {-0.04, 0.14, 0.67, 0.12};
        colorization_rgba[] = {0.3, 0.64, 0.74, 0.99};
        desaturation_rgb0[] = {0.33, 0.33, 0.33, 0};
    };

    class GVAR(CC_Frosted_Blue_Purple): EGVAR(core_post,CC_base) {
        scope = 2;
        contrast = 0.9;
        blending_rgba[] = {0, 0, 0.3, 0.15};
        colorization_rgba[] = {0.89, 1.28, 1.67, 0.8};
        desaturation_rgb0[] = {0.12, 0.67, 0.94, 0};
    };

    class GVAR(CC_ColdSnow): EGVAR(core_post,CC_base) {
        scope = 2;
        colorization_rgba[] = {1.31, 0.81, 0.62, 1.22};
    };
    class GVAR(CC_ColdSnow_Bleak): GVAR(CC_ColdSnow) {
        brightness = 0.7;
        contrast = 0.9;
        offset = 0.1;
    };


    // --- Film grain
    class GVAR(FG_Basic): EGVAR(core_post,FG_base) {
        scope = 2;
        intensity = 0.1;
        sharpness = 0.1;
        grainSize = 2;
        intensityX0 = 0.1;
        intensityX1 = 0.1;
    };

    class GVAR(FG_Storm): EGVAR(core_post,FG_base) {
        scope = 2;
        intensity = 0.15;
        sharpness = 0.7;
        grainSize = 2.4;
        intensityX0 = 0.2;
        intensityX1 = 0.5;
    };

    class GVAR(FG_Storm_10): EGVAR(core_post,FG_base) {
        scope = 2;
        intensity = 0.1;
        sharpness = 0.01;
        grainSize = 1;
        intensityX0 = 0.1;
        intensityX1 = 0;
    };

    class GVAR(FG_Storm_02): EGVAR(core_post,FG_base) {
        scope = 2;
        intensity = 0.78;
        sharpness = 1.5;
        grainSize = 1.46;
        intensityX0 = 0.56;
        intensityX1 = 0.69;
    };


    // --- Blur
    class GVAR(DB_05): EGVAR(core_post,DB_base) {
        scope = 2;
        blurriness = 0.05;
    };
    class GVAR(DB_10): GVAR(DB_05) {
        blurriness = 0.1;
    };
    class GVAR(DB_15): GVAR(DB_05) {
        blurriness = 0.15;
    };
    class GVAR(DB_20): GVAR(DB_05) {
        blurriness = 0.2;
    };
    class GVAR(DB_25): GVAR(DB_05) {
        blurriness = 0.25;
    };
    class GVAR(DB_30): GVAR(DB_05) {
        blurriness = 0.3;
    };
