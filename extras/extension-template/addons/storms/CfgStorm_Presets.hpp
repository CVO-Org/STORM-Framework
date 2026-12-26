// Your storms. A storm is a list of effect presets.
class CfgStorm_Presets {
    class mytag_storm_RedDust {
        scope = 2;                              // 2: can be used, 0: only a base for other classes
        displayName = "Red dust storm";         // name in the lists of the Zeus and Eden modules
        description = "Red dust with dry lightning. You see about 100 m.";      // tooltip there, what the storm is like

        // One class per effect:
        // presets[]  own presets from the folder "effects", presets of STORM, or both
        // coef       strength of this effect in the storm, 0 to 1
        // Delete the line of an effect that your storm doesn't need. Weather, fog, AI and blinking take only one preset
        class weather   { presets[] = {"mytag_weather_RedDust"}; coef = 1; };
        class fog       { presets[] = {"mytag_fog_RedDust"}; coef = 1; };
        class particle  { presets[] = {"mytag_particle_RedDust", "storm_fx_particle_Branches"}; coef = 1; };
        class sound     { presets[] = {"mytag_sound_Wind", "storm_fx_sound_WindLong"}; coef = 1; };
        class post      { presets[] = {"mytag_post_RedDust", "storm_fx_post_FG_Storm"}; coef = 1; };
        class ai_skill  { presets[] = {"mytag_ai_skill_RedDust"}; coef = 1; };
        class lightning { presets[] = {"mytag_lightning_Dry"}; coef = 1; };
        class blink     { presets[] = {"mytag_blink_RedDust"}; coef = 1; };
    };

    // A second storm, made from the first one. Only write down what is different
    class mytag_storm_RedDust_Light: mytag_storm_RedDust {
        displayName = "Red dust storm, light";
        description = "Less dust than in the red dust storm, and no lightning.";

        class fog: fog             { coef = 0.5; };
        class post: post           { presets[] = {"mytag_post_RedDust"}; };
        class ai_skill: ai_skill   { coef = 0.5; };
        class lightning: lightning { presets[] = {}; };     // no lightning
    };
};
