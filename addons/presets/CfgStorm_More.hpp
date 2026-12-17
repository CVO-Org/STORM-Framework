    // More storms, all values are first estimates. Included at the end of CfgStorm_Presets.
    // coef of ai_skill follows the fog: 1 from 0.7 on, 0.8 at 0.5, 0.5 at 0.3, 0.2 with clear sight (#139)


    // --- Sand, dust and heat


    // --- Snow and ice


    // --- Rain, wind and fog
    class GVAR(Gale): GVAR(base) {
        scope = 2;
        displayName = CSTRING(Gale);

        class weather: weather   { presets[] = {QEGVAR(fx_weather,Gale)}; };
        class particle: particle { presets[] = {QEGVAR(fx_particle,Branches)}; };
        class sound: sound       { presets[] = {QEGVAR(fx_sound,WindLong), QEGVAR(fx_sound,WindBursts)}; };
        class ai_skill: ai_skill { presets[] = {QEGVAR(fx_ai_skill,reducedVisibility)}; coef = 0.2; };
    };


    // --- Special and science fiction
