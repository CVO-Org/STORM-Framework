// Post-processing: colours, film grain and blur of the picture.
// The base decides the type: storm_core_post_CC_base colours, storm_core_post_FG_base film grain, storm_core_post_DB_base blur.
// A storm can have one preset of each type.
class storm_core_post_CC_base;

class mytag_post_RedDust: storm_core_post_CC_base {
    scope = 2;

    brightness = 0.9;                               // 1 is normal
    contrast = 0.95;                                // 1 is normal
    offset = 0.02;                                  // 0 is normal, more makes black grey
    // red, green, blue, and how much of this colour covers the picture: 0 nothing, 1 only the colour
    blending_rgba[] = {0.6, 0.2, 0.1, 0.12};
    // red, green, blue, and how colourful the picture is: 1 is normal, 0 black and white in this colour
    colorization_rgba[] = {1.4, 0.9, 0.7, 0.7};
};

// class storm_core_post_DB_base;
// class mytag_post_Blur: storm_core_post_DB_base {
//     scope = 2;
//     blurriness = 0.1;
// };
