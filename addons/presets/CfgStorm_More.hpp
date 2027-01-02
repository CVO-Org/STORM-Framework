    // More storms, all values are first estimates. Included at the end of CfgStorms.
    // ai_skill_coef follows the fog: 1 from a value of 0.7 on, 0.8 at 0.5, 0.5 at 0.3, 0.2 with clear sight. See "Storms of the mod" in docs\DESIGN.md


    // --- Dust and heat
    // no weather: wind and clouds stay as they are
    class DustHaze: StormBase {
        scope = 2;
        displayName = CSTRING(DustHaze);
        description = CSTRING(DustHaze_desc);
        // haze doesn't drive birds away: they only call less
        avifauna_coef = 0.3;

        fog_viewDistance = 350;
        particles[] = {QEGVAR(presets,Dust_50), QEGVAR(presets,Dust_High), QEGVAR(presets,HeatShimmer)};
        class postProcessing {
            colorCorrections = QEGVAR(presets,CC_01);
            filmGrain = QEGVAR(presets,FG_Basic);
        };
        postProcessing_coef = 0.5;
        ai_skill = QEGVAR(fx_skill,reducedVisibility);
        ai_skill_coef = 0.5;
        blink = QEGVAR(fx_blink,Sand);
        blink_coef = 0.3;
    };

    // the sight is nearly normal, so the AI isn't changed
    class Heatwave: StormBase {
        scope = 2;
        displayName = CSTRING(Heatwave);
        description = CSTRING(Heatwave_desc);
        // in the heat the birds only call less
        avifauna_coef = 0.3;

        weather = QEGVAR(fx_weather,Heatwave);
        wind_speed = 1.5;
        wind_gusts = 0;
        particles[] = {QEGVAR(presets,HeatShimmer)};
        class postProcessing {
            colorCorrections = QEGVAR(presets,CC_Heat);
        };
    };


    // --- Snow and ice
    class GroundBlizzard: StormBase {
        scope = 2;
        displayName = CSTRING(GroundBlizzard);
        description = CSTRING(GroundBlizzard_desc);
        // the snow drifts near the ground: most flocks go to their retreat, none leaves the area
        avifauna_coef = 0.6;

        weather = QEGVAR(fx_weather,GroundBlizzard);
        wind_speed = 12;
        wind_gusts = 1;
        fog_viewDistance = 130;
        particles[] = {QEGVAR(presets,SnowHaze)};
        blowing[] = {QEGVAR(fx_blowing,SnowStreamers)};
        plumes[] = {QEGVAR(fx_blowing,SnowPlumes)};
        sounds[] = {QEGVAR(fx_wind,WindBursts)};
        class postProcessing {
            colorCorrections = QEGVAR(presets,CC_ColdSnow);
            filmGrain = QEGVAR(presets,FG_Storm_10);
        };
        ai_skill = QEGVAR(fx_skill,reducedVisibility);
        blink = QEGVAR(fx_blink,Snow);
    };

    class IceFog: StormBase {
        scope = 2;
        displayName = CSTRING(IceFog);
        description = CSTRING(IceFog_desc);
        // fog doesn't drive birds away
        avifauna = "";

        weather = QEGVAR(fx_weather,IceFog);
        wind_speed = 0;
        wind_gusts = 0;
        fog_viewDistance = 55;
        particles[] = {QEGVAR(presets,FrostMist), QEGVAR(presets,IceCrystals)};
        class postProcessing {
            colorCorrections = QEGVAR(presets,CC_IceFog);
            filmGrain = QEGVAR(presets,FG_Basic);
        };
        ai_skill = QEGVAR(fx_skill,reducedVisibility);
    };


    // --- Rain, wind and fog
    class Thunderstorm: StormBase {
        scope = 2;
        displayName = CSTRING(Thunderstorm);
        description = CSTRING(Thunderstorm_desc);

        weather = QEGVAR(fx_weather,Thunderstorm);
        wind_speed = 8;
        wind_gusts = 0.8;
        fog_viewDistance = 350;
        particles[] = {QEGVAR(presets,Leaves), QEGVAR(presets,Twigs), QEGVAR(presets,RainSplash)};
        sounds[] = {QEGVAR(fx_wind,WindBursts)};
        class postProcessing {
            colorCorrections = QEGVAR(presets,CC_ColdSnow_Bleak);
        };
        ai_skill = QEGVAR(fx_skill,reducedVisibility);
        ai_skill_coef = 0.5;
        lightning[] = {QEGVAR(fx_lightning,Approaching), QEGVAR(fx_lightning,Lethal_Rare)};
        interference = QEGVAR(fx_interference,Light);
        interference_coef = 0.3;
        leafabscission = QEGVAR(fx_leafabscission,Wind);
        debris[] = {QEGVAR(fx_debris,Debris)};
        debris_coef = 0.2;
    };

    class Gale: StormBase {
        scope = 2;
        displayName = CSTRING(Gale);
        description = CSTRING(Gale_desc);

        weather = QEGVAR(fx_weather,Gale);
        wind_speed = 18;
        wind_gusts = 1;
        wind_gustPause = 8;
        particles[] = {QEGVAR(presets,Leaves), QEGVAR(presets,Leaves_Dry), QEGVAR(presets,Twigs)};
        sounds[] = {QEGVAR(fx_wind,WindBursts)};
        ai_skill = QEGVAR(fx_skill,reducedVisibility);
        ai_skill_coef = 0.2;
        leafabscission = QEGVAR(fx_leafabscission,Wind);
        blink = QEGVAR(fx_blink,Wind);
        debris[] = {QEGVAR(fx_debris,Debris)};
        debris_coef = 0.5;
    };

    // clouds against the sun, the wind stays as it is
    class DenseFog: StormBase {
        scope = 2;
        displayName = CSTRING(DenseFog);
        description = CSTRING(DenseFog_desc);
        // fog doesn't drive birds away
        avifauna = "";

        weather = QEGVAR(fx_weather,DenseFog);
        fog_viewDistance = 25;
        class postProcessing {
            colorCorrections = QEGVAR(presets,CC_Muted_Pale_Blue);
        };
        ai_skill = QEGVAR(fx_skill,reducedVisibility);
    };

    class Hailstorm: StormBase {
        scope = 2;
        displayName = CSTRING(Hailstorm);
        description = CSTRING(Hailstorm_desc);

        weather = QEGVAR(fx_weather,Hailstorm);
        wind_speed = 8;
        wind_gusts = 0.8;
        fog_viewDistance = 350;
        particles[] = {QEGVAR(presets,Hail), QEGVAR(presets,Hail_Large)};
        sounds[] = {QEGVAR(presets,AmbienceHail), QEGVAR(fx_wind,WindBursts)};
        class postProcessing {
            colorCorrections = QEGVAR(presets,CC_ColdSnow_Bleak);
        };
        ai_skill = QEGVAR(fx_skill,reducedVisibility);
        ai_skill_coef = 0.5;
        lightning[] = {QEGVAR(fx_lightning,Approaching)};
        lightning_coef = 0.3;
        blink = QEGVAR(fx_blink,Wind);
        leafabscission = QEGVAR(fx_leafabscission,Wind);
        leafabscission_coef = 0.6;

        class modifiers {
            // above 80 % large stones injure everyone who isn't under a roof
            class Severe {
                displayName = CSTRING(modifier_Severe);
                description = CSTRING(modifier_Severe_Hailstorm_desc);
                debris[] = {QEGVAR(fx_debris,Hailstones)};
            };
        };
    };

    class Monsoon: StormBase {
        scope = 2;
        displayName = CSTRING(Monsoon);
        description = CSTRING(Monsoon_desc);
        // heavy rain: most flocks go to their retreat, none leaves the area
        avifauna_coef = 0.6;

        weather = QEGVAR(fx_weather,Monsoon);
        wind_speed = 2;
        wind_gusts = 0.1;
        fog_viewDistance = 130;
        particles[] = {QEGVAR(presets,RainSplash)};
        class postProcessing {
            colorCorrections = QEGVAR(presets,CC_Monsoon);
            blur = QEGVAR(presets,DB_05);
        };
        ai_skill = QEGVAR(fx_skill,reducedVisibility);
        ai_skill_coef = 0.8;
        // the heavy rain brings them down, there is hardly any wind
        leafabscission = QEGVAR(fx_leafabscission,Wind);
        leafabscission_signal = "";
        leafabscission_coef = 0.6;
        lightning[] = {QEGVAR(fx_lightning,Distant)};
        lightning_coef = 0.5;
    };

    class Hurricane: StormBase {
        scope = 2;
        displayName = CSTRING(Hurricane);
        description = CSTRING(Hurricane_desc);

        weather = QEGVAR(fx_weather,Hurricane);
        wind_speed = 30;
        wind_gusts = 1;
        wind_gustPause = 6;
        fog_viewDistance = 55;
        particles[] = {QEGVAR(presets,Branches), QEGVAR(presets,Leaves), QEGVAR(presets,RainSplash)};
        sounds[] = {QEGVAR(fx_wind,WindBursts)};
        class postProcessing {
            colorCorrections = QEGVAR(presets,CC_ColdSnow_Bleak);
            filmGrain = QEGVAR(presets,FG_Storm);
            blur = QEGVAR(presets,DB_20);
        };
        ai_skill = QEGVAR(fx_skill,reducedVisibility);
        lightning[] = {QEGVAR(fx_lightning,Approaching), QEGVAR(fx_lightning,NonLethal_Frequent)};
        debris[] = {QEGVAR(fx_debris,Debris)};
        leafabscission = QEGVAR(fx_leafabscission,Wind);
        blink = QEGVAR(fx_blink,Wind);
        interference = QEGVAR(fx_interference,Light);
        interference_coef = 0.3;
    };


    // --- Special and science fiction
    class AshRain: StormBase {
        scope = 2;
        displayName = CSTRING(AshRain);
        description = CSTRING(AshRain_desc);
        // the birds feel what comes: they leave the area at the very beginning, before the sky shows anything
        avifauna = QEGVAR(fx_avifauna,Premonition);

        weather = QEGVAR(fx_weather,AshRain);
        wind_speed = 3;
        wind_gusts = 0.2;
        fog_viewDistance = 55;
        particles[] = {QEGVAR(presets,Ash)};
        class postProcessing {
            colorCorrections = QEGVAR(presets,CC_Ash);
            filmGrain = QEGVAR(presets,FG_Storm);
        };
        ai_skill = QEGVAR(fx_skill,reducedVisibility);
        blink = QEGVAR(fx_blink,Sand);
        debris[] = {QEGVAR(fx_debris,Rocks), QEGVAR(fx_debris,Rocks_Large)};
        lightning[] = {QEGVAR(fx_lightning,Distant)};
        lightning_coef = 0.5;
        interference = QEGVAR(fx_interference,Light);
        interference_coef = 0.3;
    };

    // no clouds and no fog, so the trails can be seen from far away. Best at night
    class MeteorShower: StormBase {
        scope = 2;
        displayName = CSTRING(MeteorShower);
        description = CSTRING(MeteorShower_desc);
        // the birds feel what comes: they leave the area at the very beginning, before the sky shows anything
        avifauna = QEGVAR(fx_avifauna,Premonition);

        weather = QEGVAR(fx_weather,ClearSky);
        wind_speed = 0;
        wind_gusts = 0;
        debris[] = {QEGVAR(fx_debris,Meteors)};

        class modifiers {
            // some come down close to the players
            class Severe {
                displayName = CSTRING(modifier_Severe);
                description = CSTRING(modifier_Severe_MeteorShower_desc);
                debris[] = {QEGVAR(fx_debris,Meteors), QEGVAR(fx_debris,Meteors_Dangerous)};
            };
        };
    };

    // Only a light haze, or it would hide the meteors. About 7,000 particles, and up to 6,000 of the meteors on top
    class Armageddon: StormBase {
        scope = 2;
        displayName = CSTRING(Armageddon);
        description = CSTRING(Armageddon_desc);
        // the birds feel what comes: they leave the area at the very beginning, before the sky shows anything
        avifauna = QEGVAR(fx_avifauna,Premonition);

        weather = QEGVAR(fx_weather,Armageddon);
        wind_speed = 6;
        wind_gusts = 0.5;
        fog_viewDistance = 350;
        particles[] = {QEGVAR(presets,Ash), QEGVAR(presets,Embers)};
        sounds[] = {QEGVAR(fx_wind,WindBursts)};
        sounds_coef = 0.5;
        class postProcessing {
            colorCorrections = QEGVAR(presets,CC_Armageddon);
            filmGrain = QEGVAR(presets,FG_Storm);
        };
        exposure = QEGVAR(presets,Exposure_Dark);
        ai_skill = QEGVAR(fx_skill,reducedVisibility);
        ai_skill_coef = 0.5;
        blink = QEGVAR(fx_blink,Sand);
        blink_coef = 0.25;
        debris[] = {QEGVAR(fx_debris,Armageddon), QEGVAR(fx_debris,Armageddon_Large)};
        lightning[] = {QEGVAR(fx_lightning,Distant), QEGVAR(fx_lightning,NonLethal_Frequent)};
        interference = QEGVAR(fx_interference,Light);
        interference_coef = 0.5;

        class modifiers {
            // nobody is safe
            class Severe {
                displayName = CSTRING(modifier_Severe);
                description = CSTRING(modifier_Severe_Armageddon_desc);
                debris[] = {QEGVAR(fx_debris,Armageddon), QEGVAR(fx_debris,Armageddon_Large), QEGVAR(fx_debris,Armageddon_Dangerous), QEGVAR(fx_debris,Armageddon_Large_Dangerous)};
            };
        };
    };

    class NuclearFallout: StormBase {
        scope = 2;
        displayName = CSTRING(NuclearFallout);
        description = CSTRING(NuclearFallout_desc);

        weather = QEGVAR(fx_weather,NuclearFallout);
        wind_speed = 2;
        wind_gusts = 0.1;
        fog_viewDistance = 130;
        particles[] = {QEGVAR(presets,Ash_Light)};
        class postProcessing {
            colorCorrections = QEGVAR(presets,CC_Fallout);
            filmGrain = QEGVAR(presets,FG_Storm);
        };
        ai_skill = QEGVAR(fx_skill,reducedVisibility);
        ai_skill_coef = 0.8;
        blink = QEGVAR(fx_blink,Sand);
        blink_coef = 0.5;
        interference = QEGVAR(fx_interference,Light);
        interference_coef = 0.5;
    };

    class IonStorm: StormBase {
        scope = 2;
        displayName = CSTRING(IonStorm);
        description = CSTRING(IonStorm_desc);

        weather = QEGVAR(fx_weather,Sandstorm);
        wind_speed = 15;
        wind_gusts = 1;
        fog_viewDistance = 130;
        class postProcessing {
            colorCorrections = QEGVAR(presets,CC_Frosted_Blue_Purple);
            filmGrain = QEGVAR(presets,FG_Storm_02);
        };
        ai_skill = QEGVAR(fx_skill,reducedVisibility);
        ai_skill_coef = 0.8;
        lightning[] = {QEGVAR(fx_lightning,NonLethal_Frequent), QEGVAR(fx_lightning,Lethal), QEGVAR(fx_lightning,Distant)};
        interference = QEGVAR(fx_interference,Heavy);
        leafabscission = QEGVAR(fx_leafabscission,Wind);
        leafabscission_coef = 0.5;
    };

    class WildfireSmoke: StormBase {
        scope = 2;
        displayName = CSTRING(WildfireSmoke);
        description = CSTRING(WildfireSmoke_desc);

        weather = QEGVAR(fx_weather,WildfireSmoke);
        wind_speed = 6;
        wind_gusts = 0.5;
        fog_viewDistance = 55;
        particles[] = {QEGVAR(presets,Smoke_50), QEGVAR(presets,Smoke_100), QEGVAR(presets,Smoke_High), QEGVAR(presets,Ash_Glowing), QEGVAR(presets,Sparks), QEGVAR(presets,Sparks_Soft)};
        class postProcessing {
            colorCorrections = QEGVAR(presets,CC_Wildfire);
            filmGrain = QEGVAR(presets,FG_Basic);
        };
        ai_skill = QEGVAR(fx_skill,reducedVisibility);
        blink = QEGVAR(fx_blink,Sand);
        leafabscission = QEGVAR(fx_leafabscission,Wind);
        leafabscission_coef = 0.5;
        exposure = QEGVAR(presets,Exposure_Smoke);
        fires = QEGVAR(fx_fires,Wildfire);
    };

    // In the middle of the fire: flames all around and a sky full of sparks. Dry lightning started it, and still sets more on fire.
    // Nothing of it can harm anyone
    class Firestorm: StormBase {
        scope = 2;
        displayName = CSTRING(Firestorm);
        description = CSTRING(Firestorm_desc);

        weather = QEGVAR(fx_weather,Firestorm);
        // the hot air of the fires sucks in the wind
        wind_speed = 10;
        wind_gusts = 0.8;
        fog_viewDistance = 350;
        particles[] = {QEGVAR(presets,Smoke_100), QEGVAR(presets,Ash_Glowing), QEGVAR(presets,Sparks), QEGVAR(presets,Sparks_Soft)};
        sounds[] = {QEGVAR(fx_wind,WindBursts)};
        sounds_coef = 0.7;
        class postProcessing {
            colorCorrections = QEGVAR(presets,CC_Firestorm);
            filmGrain = QEGVAR(presets,FG_Basic);
        };
        exposure = QEGVAR(presets,Exposure_Dark);
        ai_skill = QEGVAR(fx_skill,reducedVisibility);
        ai_skill_coef = 0.7;
        blink = QEGVAR(fx_blink,Sand);
        blink_coef = 0.5;
        fires = QEGVAR(fx_fires,Firestorm);
        lightning[] = {QEGVAR(fx_lightning,Distant), QEGVAR(fx_lightning,Dry)};
        leafabscission = QEGVAR(fx_leafabscission,Wind);
        leafabscission_coef = 0.5;
    };
