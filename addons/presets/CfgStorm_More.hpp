    // More storms, all values are first estimates. Included at the end of CfgStorm_Presets.
    // coef of ai_skill follows the fog: 1 from 0.7 on, 0.8 at 0.5, 0.5 at 0.3, 0.2 with clear sight (#139)


    // --- Sand, dust and heat
    // the sight is nearly normal, so the AI isn't changed
    class GVAR(Heatwave): GVAR(base) {
        scope = 2;
        displayName = CSTRING(Heatwave);

        class weather: weather   { presets[] = {QEGVAR(fx_weather,Heatwave)}; };
        class particle: particle { presets[] = {QEGVAR(fx_particle,HeatShimmer)}; };
        class post: post         { presets[] = {QEGVAR(fx_post,CC_01)}; coef = 0.5; };
    };


    // --- Snow and ice


    // --- Rain, wind and fog


    // --- Special and science fiction
