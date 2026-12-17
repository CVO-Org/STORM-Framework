    // More storms, all values are first estimates. Included at the end of CfgStorm_Presets.
    // coef of ai_skill follows the fog: 1 from 0.7 on, 0.8 at 0.5, 0.5 at 0.3, 0.2 with clear sight (#139)


    // --- Sand, dust and heat


    // --- Snow and ice
    class GVAR(SnowStorm_Thunder): GVAR(SnowStorm) {
        displayName = CSTRING(SnowStorm_Thunder);

        class ai_skill: ai_skill { presets[] = {QEGVAR(fx_ai_skill,reducedVisibility)}; coef = 1; };
        class lightning          { presets[] = {QEGVAR(fx_lightning,NonLethal)}; coef = 1; };
        class blink              { presets[] = {QEGVAR(fx_blink,Snow)}; coef = 1; };
    };


    // --- Rain, wind and fog


    // --- Special and science fiction
