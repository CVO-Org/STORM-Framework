    // More storms, all values are first estimates. Included at the end of CfgStorm_Presets.
    // coef of ai_skill follows the fog: 1 from 0.7 on, 0.8 at 0.5, 0.5 at 0.3, 0.2 with clear sight (#139)


    // --- Sand, dust and heat


    // --- Snow and ice
    class GVAR(IceFog): GVAR(base) {
        scope = 2;
        displayName = CSTRING(IceFog);

        class weather: weather   { presets[] = {QEGVAR(fx_weather,IceFog)}; };
        class fog: fog           { presets[] = {QEGVAR(fx_weather,fog_Static_70)}; };
        class post: post         { presets[] = {QEGVAR(fx_post,CC_Frosted_Blue_Purple), QEGVAR(fx_post,FG_Basic)}; };
        class ai_skill: ai_skill { presets[] = {QEGVAR(fx_ai_skill,reducedVisibility)}; coef = 1; };
    };


    // --- Rain, wind and fog


    // --- Special and science fiction
