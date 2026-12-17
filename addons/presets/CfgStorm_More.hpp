    // More storms, all values are first estimates. Included at the end of CfgStorm_Presets.
    // coef of ai_skill follows the fog: 1 from 0.7 on, 0.8 at 0.5, 0.5 at 0.3, 0.2 with clear sight (#139)


    // --- Sand, dust and heat


    // --- Snow and ice
    class GVAR(GroundBlizzard): GVAR(base) {
        scope = 2;
        displayName = CSTRING(GroundBlizzard);

        class weather: weather   { presets[] = {QEGVAR(fx_weather,GroundBlizzard)}; };
        class fog: fog           { presets[] = {QEGVAR(fx_weather,fog_Static_50)}; };
        class particle: particle { presets[] = {QEGVAR(fx_particle,SnowBurst_35), QEGVAR(fx_particle,SnowBurst_75)}; };
        class sound: sound       { presets[] = {QEGVAR(fx_sound,WindLong), QEGVAR(fx_sound,WindBursts)}; };
        class post: post         { presets[] = {QEGVAR(fx_post,CC_ColdSnow), QEGVAR(fx_post,FG_Storm_10)}; };
        class ai_skill: ai_skill { presets[] = {QEGVAR(fx_ai_skill,reducedVisibility)}; coef = 0.8; };
        class blink              { presets[] = {QEGVAR(fx_blink,Snow)}; coef = 1; };
    };


    // --- Rain, wind and fog


    // --- Special and science fiction
