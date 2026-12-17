    // More storms, all values are first estimates. Included at the end of CfgStorm_Presets.
    // coef of ai_skill follows the fog: 1 from 0.7 on, 0.8 at 0.5, 0.5 at 0.3, 0.2 with clear sight (#139)


    // --- Sand, dust and heat


    // --- Snow and ice


    // --- Rain, wind and fog


    // --- Special and science fiction
    class GVAR(NuclearFallout): GVAR(base) {
        scope = 2;
        displayName = CSTRING(NuclearFallout);

        class weather: weather   { presets[] = {QEGVAR(fx_weather,NuclearFallout)}; };
        class fog: fog           { presets[] = {QEGVAR(fx_weather,fog_Static_50)}; };
        class particle: particle { presets[] = {QEGVAR(fx_particle,Ash_Light)}; };
        class post: post         { presets[] = {QEGVAR(fx_post,CC_Fallout), QEGVAR(fx_post,FG_Storm)}; };
        class ai_skill: ai_skill { presets[] = {QEGVAR(fx_ai_skill,reducedVisibility)}; coef = 0.8; };
        class blink              { presets[] = {QEGVAR(fx_blink,Sand)}; coef = 0.5; };
        class interference       { presets[] = {QEGVAR(fx_interference,Light)}; coef = 0.5; };
    };
