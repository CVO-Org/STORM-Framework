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


    // --- Blur
    class GVAR(DB_base): GVAR(base) {
        slot = "post_DynamicBlur_0";
        type = "DynamicBlur";
        priority = 430;

        parameters[] = {"blurriness"};
        neutral[] = {0};

        blurriness = 0;
    };
};
