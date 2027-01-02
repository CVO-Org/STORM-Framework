#include "\zrn\storm\addons\core\script_entries.hpp"

class CfgStorm_Effects {
    // Darkens the picture like a camera: the sky gets dark, but fire stays bright. Only by day, a night isn't changed.
    // Colour corrections can't do this, they make everything darker
    class exposure {
        runOn = "client";
        onApply = QFUNC(applyExposure);
        onUpdate = QFUNC(applyExposure);
        onRemove = QFUNC(removeExposure);
        property = "exposure";
        slot = "exposure";

        class entries {
            ENTRY_NUMBER(darken,1,10,0.1,"x");
        };
    };

    class post {
        runOn = "client";
        onApply = QFUNC(apply);
        onRemove = QFUNC(remove);
        property = "postProcessing";
        types[] = {"colorCorrections", "filmGrain", "blur"};

        // one list for all types: each preset only has the entries of its type
        class entries {
            // they make it another effect
            class type {
                type = "string";
                allowEmpty = 1;
                fixed = 1;
            };
            class parameters {
                type = "array";
                elementType = "string";
                fixed = 1;
            };
            // numbers and "same", see the base class
            class neutral {
                type = "array";
                elementType = "any";
                fixed = 1;
            };
            ENTRY_NUMBER(priority,0,10000,1,"");
            ENTRY_NUMBER(minimum,0,1,0.05,"");

            // ColorCorrections. The colour arrays of ppEffectAdjust go outside 0..1, so they are no "color"
            ENTRY_NUMBER(brightness,0,2,0.01,"");
            ENTRY_NUMBER(contrast,0,2,0.01,"");
            ENTRY_NUMBER(offset,-1,1,0.01,"");
            ENTRY_ARRAY(blending_rgba,4,-3,3,0.01);
            ENTRY_ARRAY(colorization_rgba,4,-3,3,0.01);
            ENTRY_ARRAY(desaturation_rgb0,4,-3,3,0.001);

            // FilmGrain
            ENTRY_NUMBER(intensity,0,1,0.01,"");
            // not 0, see FG_base
            ENTRY_NUMBER(sharpness,0.01,5,0.01,"");
            ENTRY_NUMBER(grainSize,0,10,0.01,"");
            ENTRY_NUMBER(intensityX0,0,2,0.01,"");
            ENTRY_NUMBER(intensityX1,0,2,0.01,"");
            ENTRY_BOOL(monochromatic);

            // DynamicBlur
            ENTRY_NUMBER(blurriness,0,2,0.01,"");
        };
    };
};

class CfgStorm_EffectPresets {
    class GVAR(Exposure_base) {
        scope = 0;
        effect = "exposure";

        // how many times darker a bright day gets at intensity 1. Less at dusk, and nothing at night
        darken = 1;
    };
    class GVAR(Exposure_Dark): GVAR(Exposure_base) {
        scope = 2;
        darken = 4;
    };
    // dense smoke in front of the sun
    class GVAR(Exposure_Smoke): GVAR(Exposure_Dark) {
        darken = 2.2;
    };

    class GVAR(base) {
        scope = 0;
        effect = "post";

        // post_<type>_<layer>. Presets with the same slot blend into each other, so a second effect of the same type at the
        // same time needs another layer
        slot = "";

        // effect type for ppEffectCreate
        type = "";
        // order of the effects on the screen. The next free number is used if an effect of the same type has this one already
        priority = 0;
        // lowest strength while a storm holds its intensity. It doesn't apply on the way from and to 0
        minimum = 0;

        // names of the entries with the values for ppEffectAdjust, in the order of the command
        parameters[] = {};
        // The same values without any visible effect. "same": the value of the preset, it has no effect on its own
        neutral[] = {};
    };


    // --- Colour corrections
    class GVAR(CC_base): GVAR(base) {
        slot = "post_ColorCorrections_0";
        type = "ColorCorrections";
        // not the usual 1500: another mod that creates its effect later with the same number would get the one of STORM
        priority = 1530;
        // weaker values looked wrong
        minimum = 0.5;

        parameters[] = {"brightness", "contrast", "offset", "blending_rgba", "colorization_rgba", "desaturation_rgb0"};
        neutral[] = {1, 1, 0, {"same", "same", "same", 0}, {"same", "same", "same", 1}, {"same", "same", "same", 0}};

        brightness = 1;
        contrast = 1;
        offset = 0;
        // colour, and how much of it is mixed in: 0 original picture, 1 only the colour
        blending_rgba[] = {0, 0, 0, 0};
        // colour, and saturation: 1 original picture, 0 black and white multiplied by the colour
        colorization_rgba[] = {1, 1, 1, 1};
        // weight of red, green and blue for the black and white picture, the last one isn't used
        desaturation_rgb0[] = {0.299, 0.587, 0.114, 0};
    };

    class GVAR(CC_Alias): GVAR(CC_base) {
        scope = 2;
        brightness = 0.86;
        offset = 0.01;
        blending_rgba[] = {-0.14, 0.17, 0.33, -0.14};
        colorization_rgba[] = {0.86, -0.4, 0.86, 0.86};
        desaturation_rgb0[] = {-0.57, 0.86, -1.2, 0.86};
    };

    class GVAR(CC_01): GVAR(CC_base) {
        scope = 2;
        brightness = 0.98;
        contrast = 0.93;
        offset = 0.08;
        blending_rgba[] = {-0.28, -0.28, -0.81, -0.04};
        colorization_rgba[] = {1.23, 0.44, -0.54, 0.57};
        desaturation_rgb0[] = {0.33, 0.33, 0.33, 0};
    };

    class GVAR(CC_Mars_Storm): GVAR(CC_base) {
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

    class GVAR(CC_Muted_Green_Yellow): GVAR(CC_base) {
        scope = 2;
        brightness = 0.8;
        blending_rgba[] = {0.14, 1.16, 0.26, 0.04};
        colorization_rgba[] = {0.34, 0.89, 1.03, 1.22};
        desaturation_rgb0[] = {-0.63, 1.73, 0.33, 0};
    };

    class GVAR(CC_Muted_Pale_Blue): GVAR(CC_base) {
        scope = 2;
        brightness = 1.07;
        contrast = 0.9;
        blending_rgba[] = {-0.04, 0.14, 0.67, 0.12};
        colorization_rgba[] = {0.3, 0.64, 0.74, 0.99};
        desaturation_rgb0[] = {0.33, 0.33, 0.33, 0};
    };

    class GVAR(CC_Frosted_Blue_Purple): GVAR(CC_base) {
        scope = 2;
        contrast = 0.9;
        blending_rgba[] = {0, 0, 0.3, 0.15};
        colorization_rgba[] = {0.89, 1.28, 1.67, 0.8};
        desaturation_rgb0[] = {0.12, 0.67, 0.94, 0};
    };

    class GVAR(CC_ColdSnow): GVAR(CC_base) {
        scope = 2;
        colorization_rgba[] = {1.31, 0.81, 0.62, 1.22};
    };
    class GVAR(CC_ColdSnow_Bleak): GVAR(CC_ColdSnow) {
        brightness = 0.7;
        contrast = 0.9;
        offset = 0.1;
    };


    // --- Film grain
    class GVAR(FG_base): GVAR(base) {
        slot = "post_FilmGrain_0";
        type = "FilmGrain";
        priority = 2030;

        parameters[] = {"intensity", "sharpness", "grainSize", "intensityX0", "intensityX1", "monochromatic"};
        neutral[] = {0, "same", "same", "same", "same", "same"};

        intensity = 0.005;
        // not 0: it can cause black pixels on AMD graphics cards
        sharpness = 1.25;
        grainSize = 2.01;
        intensityX0 = 0.75;
        intensityX1 = 1;
        // 0: grey, anything else: coloured
        monochromatic = 0;
    };

    class GVAR(FG_Basic): GVAR(FG_base) {
        scope = 2;
        intensity = 0.1;
        sharpness = 0.1;
        grainSize = 2;
        intensityX0 = 0.1;
        intensityX1 = 0.1;
    };

    class GVAR(FG_Storm): GVAR(FG_base) {
        scope = 2;
        intensity = 0.15;
        sharpness = 0.7;
        grainSize = 2.4;
        intensityX0 = 0.2;
        intensityX1 = 0.5;
    };

    class GVAR(FG_Storm_10): GVAR(FG_base) {
        scope = 2;
        intensity = 0.1;
        sharpness = 0.01;
        grainSize = 1;
        intensityX0 = 0.1;
        intensityX1 = 0;
    };

    class GVAR(FG_Storm_02): GVAR(FG_base) {
        scope = 2;
        intensity = 0.78;
        sharpness = 1.5;
        grainSize = 1.46;
        intensityX0 = 0.56;
        intensityX1 = 0.69;
    };


    // --- Blur
    class GVAR(DB_base): GVAR(base) {
        slot = "post_DynamicBlur_0";
        type = "DynamicBlur";
        priority = 430;

        parameters[] = {"blurriness"};
        neutral[] = {0};

        blurriness = 0;
    };

    class GVAR(DB_05): GVAR(DB_base) {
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

    #include "CfgStorm_More.hpp"
};
