    // More storms, all values are first estimates. Included at the end of CfgStorm_Presets.
    // coef of ai_skill follows the fog: 1 from 0.7 on, 0.8 at 0.5, 0.5 at 0.3, 0.2 with clear sight (#139)


    // --- Sand, dust and heat


    // --- Snow and ice


    // --- Rain, wind and fog
    class GVAR(Hurricane): GVAR(base) {
        scope = 2;
        displayName = CSTRING(Hurricane);

        class weather: weather   { presets[] = {QEGVAR(fx_weather,Hurricane)}; };
        class fog: fog           { presets[] = {QEGVAR(fx_weather,fog_Static_70)}; };
        class particle: particle { presets[] = {QEGVAR(fx_particle,Branches)}; };
        class sound: sound       { presets[] = {QEGVAR(fx_sound,WindLong), QEGVAR(fx_sound,WindBursts)}; };
        class post: post         { presets[] = {QEGVAR(fx_post,CC_ColdSnow_Bleak), QEGVAR(fx_post,FG_Storm), QEGVAR(fx_post,DB_20)}; };
        class ai_skill: ai_skill { presets[] = {QEGVAR(fx_ai_skill,reducedVisibility)}; coef = 1; };
        class lightning          { presets[] = {QEGVAR(fx_lightning,NonLethal)}; coef = 0.3; };
    };


    // --- Special and science fiction
