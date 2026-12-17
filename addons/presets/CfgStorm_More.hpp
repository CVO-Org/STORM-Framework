    // More storms, all values are first estimates. Included at the end of CfgStorm_Presets.
    // coef of ai_skill follows the fog: 1 from 0.7 on, 0.8 at 0.5, 0.5 at 0.3, 0.2 with clear sight (#139)


    // --- Sand, dust and heat


    // --- Snow and ice


    // --- Rain, wind and fog
    class GVAR(Thunderstorm): GVAR(base) {
        scope = 2;
        displayName = CSTRING(Thunderstorm);

        class weather: weather   { presets[] = {QEGVAR(fx_weather,Thunderstorm)}; };
        class fog: fog           { presets[] = {QEGVAR(fx_weather,fog_Static_30)}; };
        class particle: particle { presets[] = {QEGVAR(fx_particle,Branches)}; };
        class sound: sound       { presets[] = {QEGVAR(fx_sound,WindBursts)}; };
        class post: post         { presets[] = {QEGVAR(fx_post,CC_ColdSnow_Bleak)}; };
        class ai_skill: ai_skill { presets[] = {QEGVAR(fx_ai_skill,reducedVisibility)}; coef = 0.5; };
        class lightning          { presets[] = {QEGVAR(fx_lightning,NonLethal), QEGVAR(fx_lightning,Lethal_Rare)}; coef = 1; };
    };


    // --- Special and science fiction
