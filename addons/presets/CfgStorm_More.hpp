    // More storms, all values are first estimates. Included at the end of CfgStorm_Presets.
    // coef of ai_skill follows the fog: 1 from 0.7 on, 0.8 at 0.5, 0.5 at 0.3, 0.2 with clear sight (#139)


    // --- Sand, dust and heat


    // --- Snow and ice


    // --- Rain, wind and fog


    // --- Special and science fiction
    class GVAR(AshRain): GVAR(base) {
        scope = 2;
        displayName = CSTRING(AshRain);

        class weather: weather   { presets[] = {QEGVAR(fx_weather,AshRain)}; };
        class fog: fog           { presets[] = {QEGVAR(fx_weather,fog_Static_70)}; };
        class particle: particle { presets[] = {QEGVAR(fx_particle,Ash)}; };
        class sound: sound       { presets[] = {QEGVAR(fx_sound,WindLong)}; coef = 0.3; };
        class post: post         { presets[] = {QEGVAR(fx_post,CC_Ash), QEGVAR(fx_post,FG_Storm)}; };
        class ai_skill: ai_skill { presets[] = {QEGVAR(fx_ai_skill,reducedVisibility)}; coef = 1; };
        class blink              { presets[] = {QEGVAR(fx_blink,Sand)}; coef = 1; };
    };
