    // More storms, all values are first estimates. Included at the end of CfgStorm_Presets.
    // coef of ai_skill follows the fog: 1 from 0.7 on, 0.8 at 0.5, 0.5 at 0.3, 0.2 with clear sight (#139)


    // --- Sand, dust and heat


    // --- Snow and ice


    // --- Rain, wind and fog
    // no weather: wind and clouds stay as they are
    class GVAR(DenseFog): GVAR(base) {
        scope = 2;
        displayName = CSTRING(DenseFog);

        class fog: fog           { presets[] = {QEGVAR(fx_weather,fog_Static_90)}; };
        class post: post         { presets[] = {QEGVAR(fx_post,CC_Muted_Pale_Blue)}; };
        class ai_skill: ai_skill { presets[] = {QEGVAR(fx_ai_skill,reducedVisibility)}; coef = 1; };
    };


    // --- Special and science fiction
