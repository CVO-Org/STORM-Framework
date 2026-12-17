    // More storms, all values are first estimates. Included at the end of CfgStorm_Presets.
    // coef of ai_skill follows the fog: 1 from 0.7 on, 0.8 at 0.5, 0.5 at 0.3, 0.2 with clear sight (#139)


    // --- Sand, dust and heat


    // --- Snow and ice


    // --- Rain, wind and fog


    // --- Special and science fiction
    class GVAR(IonStorm): GVAR(base) {
        scope = 2;
        displayName = CSTRING(IonStorm);

        class weather: weather   { presets[] = {QEGVAR(fx_weather,Sandstorm)}; };
        class fog: fog           { presets[] = {QEGVAR(fx_weather,fog_Static_50)}; };
        class sound: sound       { presets[] = {QEGVAR(fx_sound,WindLong)}; };
        class post: post         { presets[] = {QEGVAR(fx_post,CC_Frosted_Blue_Purple), QEGVAR(fx_post,FG_Storm_02)}; };
        class ai_skill: ai_skill { presets[] = {QEGVAR(fx_ai_skill,reducedVisibility)}; coef = 0.8; };
        class lightning          { presets[] = {QEGVAR(fx_lightning,NonLethal_Frequent), QEGVAR(fx_lightning,Lethal)}; coef = 1; };
        class interference       { presets[] = {QEGVAR(fx_interference,Heavy)}; coef = 1; };
    };
