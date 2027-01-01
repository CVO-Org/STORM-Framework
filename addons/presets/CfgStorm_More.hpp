    // More storms, all values are first estimates. Included at the end of CfgStorms.
    // ai_skill_coef follows the fog: 1 from a value of 0.7 on, 0.8 at 0.5, 0.5 at 0.3, 0.2 with clear sight. See "Storms of the mod" in docs\DESIGN.md


    // --- Dust and heat
    // no weather: wind and clouds stay as they are
    class DustHaze: StormBase {
        scope = 2;
        displayName = CSTRING(DustHaze);
        description = CSTRING(DustHaze_desc);

        fog_viewDistance = 350;
        particles[] = {QEGVAR(fx_particle,Dust_50), QEGVAR(fx_particle,Dust_High), QEGVAR(fx_particle,HeatShimmer)};
        class postProcessing {
            colorCorrections = QEGVAR(fx_post,CC_01);
            filmGrain = QEGVAR(fx_post,FG_Basic);
        };
        postProcessing_coef = 0.5;
        ai_skill = QEGVAR(sfx_skill,reducedVisibility);
        ai_skill_coef = 0.5;
        blink = QEGVAR(sfx_blink,Sand);
        blink_coef = 0.3;
    };

    // the sight is nearly normal, so the AI isn't changed
    class Heatwave: StormBase {
        scope = 2;
        displayName = CSTRING(Heatwave);
        description = CSTRING(Heatwave_desc);

        weather = QEGVAR(fx_weather,Heatwave);
        wind_speed = 1.5;
        wind_gusts = 0;
        particles[] = {QEGVAR(fx_particle,HeatShimmer)};
        class postProcessing {
            colorCorrections = QEGVAR(fx_post,CC_Heat);
        };
    };


    // --- Snow and ice
    class GroundBlizzard: StormBase {
        scope = 2;
        displayName = CSTRING(GroundBlizzard);
        description = CSTRING(GroundBlizzard_desc);

        weather = QEGVAR(fx_weather,GroundBlizzard);
        wind_speed = 12;
        wind_gusts = 1;
        fog_viewDistance = 130;
        particles[] = {QEGVAR(fx_particle,SnowHaze)};
        blowing[] = {QEGVAR(sfx_blowing,SnowStreamers)};
        plumes[] = {QEGVAR(sfx_blowing,SnowPlumes)};
        sounds[] = {QEGVAR(fx_sound,WindBursts)};
        class postProcessing {
            colorCorrections = QEGVAR(fx_post,CC_ColdSnow);
            filmGrain = QEGVAR(fx_post,FG_Storm_10);
        };
        ai_skill = QEGVAR(sfx_skill,reducedVisibility);
        blink = QEGVAR(sfx_blink,Snow);
    };

    class IceFog: StormBase {
        scope = 2;
        displayName = CSTRING(IceFog);
        description = CSTRING(IceFog_desc);

        weather = QEGVAR(fx_weather,IceFog);
        wind_speed = 0;
        wind_gusts = 0;
        fog_viewDistance = 55;
        particles[] = {QEGVAR(fx_particle,FrostMist), QEGVAR(fx_particle,IceCrystals)};
        class postProcessing {
            colorCorrections = QEGVAR(fx_post,CC_IceFog);
            filmGrain = QEGVAR(fx_post,FG_Basic);
        };
        ai_skill = QEGVAR(sfx_skill,reducedVisibility);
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
        particles[] = {QEGVAR(fx_particle,Leaves), QEGVAR(fx_particle,Twigs), QEGVAR(fx_particle,RainSplash)};
        sounds[] = {QEGVAR(fx_sound,WindBursts)};
        class postProcessing {
            colorCorrections = QEGVAR(fx_post,CC_ColdSnow_Bleak);
        };
        ai_skill = QEGVAR(sfx_skill,reducedVisibility);
        ai_skill_coef = 0.5;
        lightning[] = {QEGVAR(sfx_lightning,Approaching), QEGVAR(sfx_lightning,Lethal_Rare)};
        interference = QEGVAR(sfx_interference,Light);
        interference_coef = 0.3;
        leaves = QEGVAR(sfx_leaves,Wind);
        debris[] = {QEGVAR(sfx_debris,Debris)};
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
        particles[] = {QEGVAR(fx_particle,Leaves), QEGVAR(fx_particle,Leaves_Dry), QEGVAR(fx_particle,Twigs)};
        sounds[] = {QEGVAR(fx_sound,WindBursts)};
        ai_skill = QEGVAR(sfx_skill,reducedVisibility);
        ai_skill_coef = 0.2;
        leaves = QEGVAR(sfx_leaves,Wind);
        blink = QEGVAR(sfx_blink,Wind);
        debris[] = {QEGVAR(sfx_debris,Debris)};
        debris_coef = 0.5;
    };

    // clouds against the sun, the wind stays as it is
    class DenseFog: StormBase {
        scope = 2;
        displayName = CSTRING(DenseFog);
        description = CSTRING(DenseFog_desc);

        weather = QEGVAR(fx_weather,DenseFog);
        fog_viewDistance = 25;
        class postProcessing {
            colorCorrections = QEGVAR(fx_post,CC_Muted_Pale_Blue);
        };
        ai_skill = QEGVAR(sfx_skill,reducedVisibility);
    };

    class Hailstorm: StormBase {
        scope = 2;
        displayName = CSTRING(Hailstorm);
        description = CSTRING(Hailstorm_desc);

        weather = QEGVAR(fx_weather,Hailstorm);
        wind_speed = 8;
        wind_gusts = 0.8;
        fog_viewDistance = 350;
        particles[] = {QEGVAR(fx_particle,Hail), QEGVAR(fx_particle,Hail_Large)};
        sounds[] = {QEGVAR(fx_sound,AmbienceHail), QEGVAR(fx_sound,WindBursts)};
        class postProcessing {
            colorCorrections = QEGVAR(fx_post,CC_ColdSnow_Bleak);
        };
        ai_skill = QEGVAR(sfx_skill,reducedVisibility);
        ai_skill_coef = 0.5;
        lightning[] = {QEGVAR(sfx_lightning,Approaching)};
        lightning_coef = 0.3;
        blink = QEGVAR(sfx_blink,Wind);
        leaves = QEGVAR(sfx_leaves,Wind);
        leaves_coef = 0.6;

        class modifiers {
            // above 80 % large stones injure everyone who isn't under a roof
            class Severe {
                displayName = CSTRING(modifier_Severe);
                description = CSTRING(modifier_Severe_Hailstorm_desc);
                debris[] = {QEGVAR(sfx_debris,Hailstones)};
            };
        };
    };

    class Monsoon: StormBase {
        scope = 2;
        displayName = CSTRING(Monsoon);
        description = CSTRING(Monsoon_desc);

        weather = QEGVAR(fx_weather,Monsoon);
        wind_speed = 2;
        wind_gusts = 0.1;
        fog_viewDistance = 130;
        particles[] = {QEGVAR(fx_particle,RainSplash)};
        class postProcessing {
            colorCorrections = QEGVAR(fx_post,CC_Monsoon);
            blur = QEGVAR(fx_post,DB_05);
        };
        ai_skill = QEGVAR(sfx_skill,reducedVisibility);
        ai_skill_coef = 0.8;
        // the heavy rain brings them down, there is hardly any wind
        leaves = QEGVAR(sfx_leaves,Wind);
        leaves_signal = "";
        leaves_coef = 0.6;
        lightning[] = {QEGVAR(sfx_lightning,Distant)};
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
        particles[] = {QEGVAR(fx_particle,Branches), QEGVAR(fx_particle,Leaves), QEGVAR(fx_particle,RainSplash)};
        sounds[] = {QEGVAR(fx_sound,WindBursts)};
        class postProcessing {
            colorCorrections = QEGVAR(fx_post,CC_ColdSnow_Bleak);
            filmGrain = QEGVAR(fx_post,FG_Storm);
            blur = QEGVAR(fx_post,DB_20);
        };
        ai_skill = QEGVAR(sfx_skill,reducedVisibility);
        lightning[] = {QEGVAR(sfx_lightning,Approaching), QEGVAR(sfx_lightning,NonLethal_Frequent)};
        debris[] = {QEGVAR(sfx_debris,Debris)};
        leaves = QEGVAR(sfx_leaves,Wind);
        blink = QEGVAR(sfx_blink,Wind);
        interference = QEGVAR(sfx_interference,Light);
        interference_coef = 0.3;
    };


    // --- Special and science fiction
    class AshRain: StormBase {
        scope = 2;
        displayName = CSTRING(AshRain);
        description = CSTRING(AshRain_desc);

        weather = QEGVAR(fx_weather,AshRain);
        wind_speed = 3;
        wind_gusts = 0.2;
        fog_viewDistance = 55;
        particles[] = {QEGVAR(fx_particle,Ash)};
        class postProcessing {
            colorCorrections = QEGVAR(fx_post,CC_Ash);
            filmGrain = QEGVAR(fx_post,FG_Storm);
        };
        ai_skill = QEGVAR(sfx_skill,reducedVisibility);
        blink = QEGVAR(sfx_blink,Sand);
        debris[] = {QEGVAR(sfx_debris,Rocks), QEGVAR(sfx_debris,Rocks_Large)};
        lightning[] = {QEGVAR(sfx_lightning,Distant)};
        lightning_coef = 0.5;
        interference = QEGVAR(sfx_interference,Light);
        interference_coef = 0.3;
    };

    // no clouds and no fog, so the trails can be seen from far away. Best at night
    class MeteorShower: StormBase {
        scope = 2;
        displayName = CSTRING(MeteorShower);
        description = CSTRING(MeteorShower_desc);

        weather = QEGVAR(fx_weather,ClearSky);
        wind_speed = 0;
        wind_gusts = 0;
        debris[] = {QEGVAR(sfx_debris,Meteors)};

        class modifiers {
            // some come down close to the players
            class Severe {
                displayName = CSTRING(modifier_Severe);
                description = CSTRING(modifier_Severe_MeteorShower_desc);
                debris[] = {QEGVAR(sfx_debris,Meteors), QEGVAR(sfx_debris,Meteors_Dangerous)};
            };
        };
    };

    // Only a light haze, or it would hide the meteors. About 7,000 particles, and up to 6,000 of the meteors on top
    class Armageddon: StormBase {
        scope = 2;
        displayName = CSTRING(Armageddon);
        description = CSTRING(Armageddon_desc);

        weather = QEGVAR(fx_weather,Armageddon);
        wind_speed = 6;
        wind_gusts = 0.5;
        fog_viewDistance = 350;
        particles[] = {QEGVAR(fx_particle,Ash), QEGVAR(fx_particle,Embers)};
        sounds[] = {QEGVAR(fx_sound,WindBursts)};
        sounds_coef = 0.5;
        class postProcessing {
            colorCorrections = QEGVAR(fx_post,CC_Armageddon);
            filmGrain = QEGVAR(fx_post,FG_Storm);
        };
        exposure = QEGVAR(fx_post,Exposure_Dark);
        ai_skill = QEGVAR(sfx_skill,reducedVisibility);
        ai_skill_coef = 0.5;
        blink = QEGVAR(sfx_blink,Sand);
        blink_coef = 0.25;
        debris[] = {QEGVAR(sfx_debris,Armageddon), QEGVAR(sfx_debris,Armageddon_Large)};
        lightning[] = {QEGVAR(sfx_lightning,Distant), QEGVAR(sfx_lightning,NonLethal_Frequent)};
        interference = QEGVAR(sfx_interference,Light);
        interference_coef = 0.5;

        class modifiers {
            // nobody is safe
            class Severe {
                displayName = CSTRING(modifier_Severe);
                description = CSTRING(modifier_Severe_Armageddon_desc);
                debris[] = {QEGVAR(sfx_debris,Armageddon), QEGVAR(sfx_debris,Armageddon_Large), QEGVAR(sfx_debris,Armageddon_Dangerous), QEGVAR(sfx_debris,Armageddon_Large_Dangerous)};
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
        particles[] = {QEGVAR(fx_particle,Ash_Light)};
        class postProcessing {
            colorCorrections = QEGVAR(fx_post,CC_Fallout);
            filmGrain = QEGVAR(fx_post,FG_Storm);
        };
        ai_skill = QEGVAR(sfx_skill,reducedVisibility);
        ai_skill_coef = 0.8;
        blink = QEGVAR(sfx_blink,Sand);
        blink_coef = 0.5;
        interference = QEGVAR(sfx_interference,Light);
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
            colorCorrections = QEGVAR(fx_post,CC_Frosted_Blue_Purple);
            filmGrain = QEGVAR(fx_post,FG_Storm_02);
        };
        ai_skill = QEGVAR(sfx_skill,reducedVisibility);
        ai_skill_coef = 0.8;
        lightning[] = {QEGVAR(sfx_lightning,NonLethal_Frequent), QEGVAR(sfx_lightning,Lethal), QEGVAR(sfx_lightning,Distant)};
        interference = QEGVAR(sfx_interference,Heavy);
        leaves = QEGVAR(sfx_leaves,Wind);
        leaves_coef = 0.5;
    };

    class WildfireSmoke: StormBase {
        scope = 2;
        displayName = CSTRING(WildfireSmoke);
        description = CSTRING(WildfireSmoke_desc);

        weather = QEGVAR(fx_weather,WildfireSmoke);
        wind_speed = 6;
        wind_gusts = 0.5;
        fog_viewDistance = 55;
        particles[] = {QEGVAR(fx_particle,Smoke_50), QEGVAR(fx_particle,Smoke_100), QEGVAR(fx_particle,Smoke_High), QEGVAR(fx_particle,Ash_Glowing), QEGVAR(fx_particle,Sparks), QEGVAR(fx_particle,Sparks_Soft)};
        class postProcessing {
            colorCorrections = QEGVAR(fx_post,CC_Wildfire);
            filmGrain = QEGVAR(fx_post,FG_Basic);
        };
        ai_skill = QEGVAR(sfx_skill,reducedVisibility);
        blink = QEGVAR(sfx_blink,Sand);
        leaves = QEGVAR(sfx_leaves,Wind);
        leaves_coef = 0.5;
        exposure = QEGVAR(fx_post,Exposure_Smoke);
        fires = QEGVAR(sfx_fires,Wildfire);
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
        particles[] = {QEGVAR(fx_particle,Smoke_100), QEGVAR(fx_particle,Ash_Glowing), QEGVAR(fx_particle,Sparks), QEGVAR(fx_particle,Sparks_Soft)};
        sounds[] = {QEGVAR(fx_sound,WindBursts)};
        sounds_coef = 0.7;
        class postProcessing {
            colorCorrections = QEGVAR(fx_post,CC_Firestorm);
            filmGrain = QEGVAR(fx_post,FG_Basic);
        };
        exposure = QEGVAR(fx_post,Exposure_Dark);
        ai_skill = QEGVAR(sfx_skill,reducedVisibility);
        ai_skill_coef = 0.7;
        blink = QEGVAR(sfx_blink,Sand);
        blink_coef = 0.5;
        fires = QEGVAR(sfx_fires,Firestorm);
        lightning[] = {QEGVAR(sfx_lightning,Distant), QEGVAR(sfx_lightning,Dry)};
        leaves = QEGVAR(sfx_leaves,Wind);
        leaves_coef = 0.5;
    };
