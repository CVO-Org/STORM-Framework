    // More storms, all values are first estimates. Included at the end of CfgStorm_Presets.
    // coef of ai_skill follows the fog: 1 from 0.7 on, 0.8 at 0.5, 0.5 at 0.3, 0.2 with clear sight (#139)


    // --- Sand, dust and heat


    // --- Snow and ice
    // 15,000 particles, no room for more
    class GVAR(SnowStorm_WhiteOut): GVAR(SnowStorm) {
        displayName = CSTRING(SnowStorm_WhiteOut);

        class particle: particle { presets[] = {QEGVAR(fx_particle,Snow), QEGVAR(fx_particle,SnowBurst_35)}; };
        class post: post         { presets[] = {QEGVAR(fx_post,CC_ColdSnow), QEGVAR(fx_post,FG_Storm_10), QEGVAR(fx_post,DB_20)}; };
        class ai_skill: ai_skill { presets[] = {QEGVAR(fx_ai_skill,reducedVisibility)}; coef = 1; };
        class blink              { presets[] = {QEGVAR(fx_blink,Snow)}; coef = 1; };
    };


    // --- Rain, wind and fog


    // --- Special and science fiction
