    // More storms, all values are first estimates. Included at the end of CfgStorm_Presets.
    // coef of ai_skill follows the fog: 1 from 0.7 on, 0.8 at 0.5, 0.5 at 0.3, 0.2 with clear sight (#139)


    // --- Sand, dust and heat
    class GVAR(Sandstorm_Thunder): GVAR(Sandstorm) {
        displayName = CSTRING(Sandstorm_Thunder);

        class fog: fog           { presets[] = {QEGVAR(fx_weather,fog_Static_70)}; };
        class ai_skill: ai_skill { presets[] = {QEGVAR(fx_ai_skill,reducedVisibility)}; coef = 1; };
        class lightning          { presets[] = {QEGVAR(fx_lightning,NonLethal)}; coef = 1; };
        class blink              { presets[] = {QEGVAR(fx_blink,Sand)}; coef = 1; };
    };


    // --- Snow and ice


    // --- Rain, wind and fog


    // --- Special and science fiction
