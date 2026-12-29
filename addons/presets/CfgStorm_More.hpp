    // More storms, all values are first estimates. Included at the end of CfgStorm_Presets.
    // coef of ai_skill follows the fog: 1 with a dynamic fog and from 0.7 on, 0.8 at 0.5, 0.5 at 0.3, 0.2 with clear sight. See "Storms of the mod" in extras\design\DESIGN.md


    // --- Sand, dust and heat
    class GVAR(Sandstorm_Thunder): GVAR(Sandstorm) {
        displayName = CSTRING(Sandstorm_Thunder);
        description = CSTRING(Sandstorm_Thunder_desc);

        class fog: fog           { presets[] = {QEGVAR(fx_weather,fog_Even_55)}; };
        class ai_skill: ai_skill { presets[] = {QEGVAR(sfx_skill,reducedVisibility)}; coef = 1; };
        class lightning          { presets[] = {QEGVAR(sfx_lightning,Approaching)}; coef = 1; };
        class interference       { presets[] = {QEGVAR(sfx_interference,Light)}; coef = 0.5; };
    };

    // sand that can be seen moving, with less fog and colour in front of it
    class GVAR(Sandstorm_Drift): GVAR(Sandstorm) {
        displayName = CSTRING(Sandstorm_Drift);
        description = CSTRING(Sandstorm_Drift_desc);

        class fog: fog           { presets[] = {QEGVAR(fx_weather,fog_Even_55)}; };
        class particle: particle { presets[] = {QEGVAR(fx_particle,SandBands), QEGVAR(fx_particle,SandGrains), QEGVAR(fx_particle,Dust_Cloud_Own), QEGVAR(fx_particle,Dust_Cloud_Own_2), QEGVAR(fx_particle,Dust_Cloud_Own_3), QEGVAR(fx_particle,Dust_Cloud_Own_4), QEGVAR(fx_particle,SandPuffs), QEGVAR(fx_particle,SandPuffs_Dark), QEGVAR(fx_particle,SandPuffs_High)}; };
        class post: post         { presets[] = {QEGVAR(fx_post,CC_Mars_Storm_50), QEGVAR(fx_post,FG_Storm), QEGVAR(fx_post,DB_20)}; };
        class ai_skill: ai_skill { presets[] = {QEGVAR(sfx_skill,reducedVisibility)}; coef = 1; };
    };

    // no weather: wind and clouds stay as they are
    class GVAR(DustHaze): GVAR(base) {
        scope = 2;
        displayName = CSTRING(DustHaze);
        description = CSTRING(DustHaze_desc);

        class fog: fog           { presets[] = {QEGVAR(fx_weather,fog_Even_350)}; };
        class particle: particle { presets[] = {QEGVAR(fx_particle,Dust_50), QEGVAR(fx_particle,HeatShimmer)}; };
        class post: post         { presets[] = {QEGVAR(fx_post,CC_01), QEGVAR(fx_post,FG_Basic)}; coef = 0.5; };
        class ai_skill: ai_skill { presets[] = {QEGVAR(sfx_skill,reducedVisibility)}; coef = 0.5; };
        class blink              { presets[] = {QEGVAR(sfx_blink,Sand)}; coef = 0.3; };
    };

    // the sight is nearly normal, so the AI isn't changed
    class GVAR(Heatwave): GVAR(base) {
        scope = 2;
        displayName = CSTRING(Heatwave);
        description = CSTRING(Heatwave_desc);

        class weather: weather   { presets[] = {QEGVAR(fx_weather,Heatwave)}; };
        class particle: particle { presets[] = {QEGVAR(fx_particle,HeatShimmer)}; };
        class post: post         { presets[] = {QEGVAR(fx_post,CC_Heat)}; };
    };


    // --- Snow and ice
    // 9,200 particles
    class GVAR(SnowStorm_WhiteOut): GVAR(SnowStorm) {
        displayName = CSTRING(SnowStorm_WhiteOut);
        description = CSTRING(SnowStorm_WhiteOut_desc);

        class particle: particle { presets[] = {QEGVAR(fx_particle,Snow), QEGVAR(fx_particle,SnowBands), QEGVAR(fx_particle,SnowHaze), QEGVAR(fx_particle,SnowBurst_35)}; };
        class post: post         { presets[] = {QEGVAR(fx_post,CC_ColdSnow), QEGVAR(fx_post,FG_Storm_10), QEGVAR(fx_post,DB_20)}; };
        class ai_skill: ai_skill { presets[] = {QEGVAR(sfx_skill,reducedVisibility)}; coef = 1; };
    };

    class GVAR(SnowStorm_Thunder): GVAR(SnowStorm) {
        displayName = CSTRING(SnowStorm_Thunder);
        description = CSTRING(SnowStorm_Thunder_desc);

        class ai_skill: ai_skill { presets[] = {QEGVAR(sfx_skill,reducedVisibility)}; coef = 1; };
        class lightning          { presets[] = {QEGVAR(sfx_lightning,Approaching), QEGVAR(sfx_lightning,NonLethal_Frequent)}; coef = 1; };
        class interference       { presets[] = {QEGVAR(sfx_interference,Light)}; coef = 0.3; };
    };

    class GVAR(GroundBlizzard): GVAR(base) {
        scope = 2;
        displayName = CSTRING(GroundBlizzard);
        description = CSTRING(GroundBlizzard_desc);

        class weather: weather   { presets[] = {QEGVAR(fx_weather,GroundBlizzard)}; };
        class fog: fog           { presets[] = {QEGVAR(fx_weather,fog_Ground_130)}; };
        class particle: particle { presets[] = {QEGVAR(fx_particle,SnowHaze), QEGVAR(fx_particle,SnowBands), QEGVAR(fx_particle,SnowPuffs)}; };
        class sound: sound       { presets[] = {QEGVAR(fx_sound,WindLong), QEGVAR(fx_sound,WindBursts), QEGVAR(fx_sound,Gusts)}; };
        class post: post         { presets[] = {QEGVAR(fx_post,CC_ColdSnow), QEGVAR(fx_post,FG_Storm_10)}; };
        class ai_skill: ai_skill { presets[] = {QEGVAR(sfx_skill,reducedVisibility)}; coef = 1; };
        class blink              { presets[] = {QEGVAR(sfx_blink,Snow)}; coef = 1; };
    };

    class GVAR(IceFog): GVAR(base) {
        scope = 2;
        displayName = CSTRING(IceFog);
        description = CSTRING(IceFog_desc);

        class weather: weather   { presets[] = {QEGVAR(fx_weather,IceFog)}; };
        class fog: fog           { presets[] = {QEGVAR(fx_weather,fog_Ground_55)}; };
        class particle: particle { presets[] = {QEGVAR(fx_particle,FrostMist), QEGVAR(fx_particle,IceCrystals)}; };
        class post: post         { presets[] = {QEGVAR(fx_post,CC_IceFog), QEGVAR(fx_post,FG_Basic)}; };
        class ai_skill: ai_skill { presets[] = {QEGVAR(sfx_skill,reducedVisibility)}; coef = 1; };
    };


    // --- Rain, wind and fog
    class GVAR(Thunderstorm): GVAR(base) {
        scope = 2;
        displayName = CSTRING(Thunderstorm);
        description = CSTRING(Thunderstorm_desc);

        class weather: weather   { presets[] = {QEGVAR(fx_weather,Thunderstorm)}; };
        class fog: fog           { presets[] = {QEGVAR(fx_weather,fog_Even_350)}; };
        class particle: particle { presets[] = {QEGVAR(fx_particle,Leaves), QEGVAR(fx_particle,Twigs), QEGVAR(fx_particle,RainSplash)}; };
        class sound: sound       { presets[] = {QEGVAR(fx_sound,WindBursts)}; };
        class post: post         { presets[] = {QEGVAR(fx_post,CC_ColdSnow_Bleak)}; };
        class ai_skill: ai_skill { presets[] = {QEGVAR(sfx_skill,reducedVisibility)}; coef = 0.5; };
        class lightning          { presets[] = {QEGVAR(sfx_lightning,Approaching), QEGVAR(sfx_lightning,Lethal_Rare)}; coef = 1; };
        class interference       { presets[] = {QEGVAR(sfx_interference,Light)}; coef = 0.3; };
        class leaves             { presets[] = {QEGVAR(sfx_leaves,Storm)}; coef = 1; };
        class debris             { presets[] = {QEGVAR(sfx_debris,Debris)}; coef = 0.2; };
    };

    class GVAR(Gale): GVAR(base) {
        scope = 2;
        displayName = CSTRING(Gale);
        description = CSTRING(Gale_desc);

        class weather: weather   { presets[] = {QEGVAR(fx_weather,Gale)}; };
        class particle: particle { presets[] = {QEGVAR(fx_particle,Leaves), QEGVAR(fx_particle,Leaves_Dry), QEGVAR(fx_particle,Twigs)}; };
        class sound: sound       { presets[] = {QEGVAR(fx_sound,WindLong), QEGVAR(fx_sound,WindBursts), QEGVAR(fx_sound,Gusts)}; };
        class ai_skill: ai_skill { presets[] = {QEGVAR(sfx_skill,reducedVisibility)}; coef = 0.2; };
        class leaves             { presets[] = {QEGVAR(sfx_leaves,Storm)}; coef = 1; };
        class blink              { presets[] = {QEGVAR(sfx_blink,Wind)}; coef = 1; };
        class debris             { presets[] = {QEGVAR(sfx_debris,Debris)}; coef = 0.5; };
    };

    // clouds against the sun, the wind stays as it is
    class GVAR(DenseFog): GVAR(base) {
        scope = 2;
        displayName = CSTRING(DenseFog);
        description = CSTRING(DenseFog_desc);

        class weather: weather   { presets[] = {QEGVAR(fx_weather,DenseFog)}; };
        class fog: fog           { presets[] = {QEGVAR(fx_weather,fog_Even_25)}; };
        class post: post         { presets[] = {QEGVAR(fx_post,CC_Muted_Pale_Blue)}; };
        class ai_skill: ai_skill { presets[] = {QEGVAR(sfx_skill,reducedVisibility)}; coef = 1; };
    };

    class GVAR(Hailstorm): GVAR(base) {
        scope = 2;
        displayName = CSTRING(Hailstorm);
        description = CSTRING(Hailstorm_desc);

        class weather: weather   { presets[] = {QEGVAR(fx_weather,Hailstorm)}; };
        class fog: fog           { presets[] = {QEGVAR(fx_weather,fog_Even_350)}; };
        class particle: particle { presets[] = {QEGVAR(fx_particle,Hail), QEGVAR(fx_particle,Hail_Large)}; };
        class sound: sound       { presets[] = {QEGVAR(fx_sound,AmbienceHail), QEGVAR(fx_sound,WindBursts)}; };
        class post: post         { presets[] = {QEGVAR(fx_post,CC_ColdSnow_Bleak)}; };
        class ai_skill: ai_skill { presets[] = {QEGVAR(sfx_skill,reducedVisibility)}; coef = 0.5; };
        class lightning          { presets[] = {QEGVAR(sfx_lightning,Approaching)}; coef = 0.3; };
        class blink              { presets[] = {QEGVAR(sfx_blink,Wind)}; coef = 1; };
        class leaves             { presets[] = {QEGVAR(sfx_leaves,Storm)}; coef = 0.6; };
    };

    // the same, but above 80 % large stones injure everyone who isn't under a roof
    class GVAR(Hailstorm_Severe): GVAR(Hailstorm) {
        displayName = CSTRING(Hailstorm_Severe);
        description = CSTRING(Hailstorm_Severe_desc);
        class debris             { presets[] = {QEGVAR(sfx_debris,Hailstones)}; coef = 1; };
    };

    class GVAR(Monsoon): GVAR(base) {
        scope = 2;
        displayName = CSTRING(Monsoon);
        description = CSTRING(Monsoon_desc);

        class weather: weather   { presets[] = {QEGVAR(fx_weather,Monsoon)}; };
        class fog: fog           { presets[] = {QEGVAR(fx_weather,fog_Even_130)}; };
        class particle: particle { presets[] = {QEGVAR(fx_particle,RainSplash)}; };
        class post: post         { presets[] = {QEGVAR(fx_post,CC_Monsoon), QEGVAR(fx_post,DB_05)}; };
        class ai_skill: ai_skill { presets[] = {QEGVAR(sfx_skill,reducedVisibility)}; coef = 0.8; };
        class leaves             { presets[] = {QEGVAR(sfx_leaves,Storm)}; coef = 0.6; };
        class lightning          { presets[] = {QEGVAR(sfx_lightning,Distant)}; coef = 0.5; };
    };

    class GVAR(Hurricane): GVAR(base) {
        scope = 2;
        displayName = CSTRING(Hurricane);
        description = CSTRING(Hurricane_desc);

        class weather: weather   { presets[] = {QEGVAR(fx_weather,Hurricane)}; };
        class fog: fog           { presets[] = {QEGVAR(fx_weather,fog_Even_55)}; };
        class particle: particle { presets[] = {QEGVAR(fx_particle,Branches), QEGVAR(fx_particle,Leaves), QEGVAR(fx_particle,RainSplash)}; };
        class sound: sound       { presets[] = {QEGVAR(fx_sound,WindLong), QEGVAR(fx_sound,WindBursts), QEGVAR(fx_sound,Gusts)}; };
        class post: post         { presets[] = {QEGVAR(fx_post,CC_ColdSnow_Bleak), QEGVAR(fx_post,FG_Storm), QEGVAR(fx_post,DB_20)}; };
        class ai_skill: ai_skill { presets[] = {QEGVAR(sfx_skill,reducedVisibility)}; coef = 1; };
        class lightning          { presets[] = {QEGVAR(sfx_lightning,Approaching), QEGVAR(sfx_lightning,NonLethal_Frequent)}; coef = 1; };
        class debris             { presets[] = {QEGVAR(sfx_debris,Debris)}; coef = 1; };
        class leaves             { presets[] = {QEGVAR(sfx_leaves,Storm)}; coef = 1; };
        class blink              { presets[] = {QEGVAR(sfx_blink,Wind)}; coef = 1; };
        class interference       { presets[] = {QEGVAR(sfx_interference,Light)}; coef = 0.3; };
    };


    // --- Special and science fiction
    class GVAR(AshRain): GVAR(base) {
        scope = 2;
        displayName = CSTRING(AshRain);
        description = CSTRING(AshRain_desc);

        class weather: weather   { presets[] = {QEGVAR(fx_weather,AshRain)}; };
        class fog: fog           { presets[] = {QEGVAR(fx_weather,fog_Even_55)}; };
        class particle: particle { presets[] = {QEGVAR(fx_particle,Ash)}; };
        class sound: sound       { presets[] = {QEGVAR(fx_sound,WindLong)}; coef = 0.3; };
        class post: post         { presets[] = {QEGVAR(fx_post,CC_Ash), QEGVAR(fx_post,FG_Storm)}; };
        class ai_skill: ai_skill { presets[] = {QEGVAR(sfx_skill,reducedVisibility)}; coef = 1; };
        class blink              { presets[] = {QEGVAR(sfx_blink,Sand)}; coef = 1; };
        class debris             { presets[] = {QEGVAR(sfx_debris,Rocks), QEGVAR(sfx_debris,Rocks_Large)}; coef = 1; };
        class lightning          { presets[] = {QEGVAR(sfx_lightning,Distant)}; coef = 0.5; };
        class interference       { presets[] = {QEGVAR(sfx_interference,Light)}; coef = 0.3; };
    };

    // no clouds and no fog, so the trails can be seen from far away. Best at night
    class GVAR(MeteorShower): GVAR(base) {
        scope = 2;
        displayName = CSTRING(MeteorShower);
        description = CSTRING(MeteorShower_desc);

        class weather: weather   { presets[] = {QEGVAR(fx_weather,ClearSky)}; };
        class debris             { presets[] = {QEGVAR(sfx_debris,Meteors)}; coef = 1; };
    };

    // the same, and some come down close to the players
    class GVAR(MeteorShower_Severe): GVAR(MeteorShower) {
        displayName = CSTRING(MeteorShower_Severe);
        description = CSTRING(MeteorShower_Severe_desc);
        class debris             { presets[] = {QEGVAR(sfx_debris,Meteors), QEGVAR(sfx_debris,Meteors_Dangerous)}; coef = 1; };
    };

    // Haze only on the ground, or it would hide the meteors. About 7,000 particles, and up to 6,000 of the meteors on top
    class GVAR(Armageddon): GVAR(base) {
        scope = 2;
        displayName = CSTRING(Armageddon);
        description = CSTRING(Armageddon_desc);

        class weather: weather   { presets[] = {QEGVAR(fx_weather,Armageddon)}; };
        class fog: fog           { presets[] = {QEGVAR(fx_weather,fog_Ground_350)}; };
        class particle: particle { presets[] = {QEGVAR(fx_particle,Ash), QEGVAR(fx_particle,Embers)}; };
        class sound: sound       { presets[] = {QEGVAR(fx_sound,WindLong), QEGVAR(fx_sound,WindBursts)}; coef = 0.5; };
        class post: post         { presets[] = {QEGVAR(fx_post,CC_Armageddon), QEGVAR(fx_post,FG_Storm)}; };
        class exposure           { presets[] = {QEGVAR(fx_post,Exposure_Dark)}; coef = 1; };
        class ai_skill: ai_skill { presets[] = {QEGVAR(sfx_skill,reducedVisibility)}; coef = 0.5; };
        class blink              { presets[] = {QEGVAR(sfx_blink,Sand)}; coef = 0.25; };
        class debris             { presets[] = {QEGVAR(sfx_debris,Armageddon), QEGVAR(sfx_debris,Armageddon_Large)}; coef = 1; };
        class lightning          { presets[] = {QEGVAR(sfx_lightning,Distant), QEGVAR(sfx_lightning,NonLethal_Frequent)}; coef = 1; };
        class interference       { presets[] = {QEGVAR(sfx_interference,Light)}; coef = 0.5; };
    };

    // the same, and nobody is safe
    class GVAR(Armageddon_Severe): GVAR(Armageddon) {
        displayName = CSTRING(Armageddon_Severe);
        description = CSTRING(Armageddon_Severe_desc);
        class debris             { presets[] = {QEGVAR(sfx_debris,Armageddon), QEGVAR(sfx_debris,Armageddon_Large), QEGVAR(sfx_debris,Armageddon_Dangerous), QEGVAR(sfx_debris,Armageddon_Large_Dangerous)}; coef = 1; };
    };

    class GVAR(NuclearFallout): GVAR(base) {
        scope = 2;
        displayName = CSTRING(NuclearFallout);
        description = CSTRING(NuclearFallout_desc);

        class weather: weather   { presets[] = {QEGVAR(fx_weather,NuclearFallout)}; };
        class fog: fog           { presets[] = {QEGVAR(fx_weather,fog_Even_130)}; };
        class particle: particle { presets[] = {QEGVAR(fx_particle,Ash_Light)}; };
        class post: post         { presets[] = {QEGVAR(fx_post,CC_Fallout), QEGVAR(fx_post,FG_Storm)}; };
        class ai_skill: ai_skill { presets[] = {QEGVAR(sfx_skill,reducedVisibility)}; coef = 0.8; };
        class blink              { presets[] = {QEGVAR(sfx_blink,Sand)}; coef = 0.5; };
        class interference       { presets[] = {QEGVAR(sfx_interference,Light)}; coef = 0.5; };
    };

    class GVAR(IonStorm): GVAR(base) {
        scope = 2;
        displayName = CSTRING(IonStorm);
        description = CSTRING(IonStorm_desc);

        class weather: weather   { presets[] = {QEGVAR(fx_weather,Sandstorm)}; };
        class fog: fog           { presets[] = {QEGVAR(fx_weather,fog_Even_130)}; };
        class sound: sound       { presets[] = {QEGVAR(fx_sound,WindLong)}; };
        class post: post         { presets[] = {QEGVAR(fx_post,CC_Frosted_Blue_Purple), QEGVAR(fx_post,FG_Storm_02)}; };
        class ai_skill: ai_skill { presets[] = {QEGVAR(sfx_skill,reducedVisibility)}; coef = 0.8; };
        class lightning          { presets[] = {QEGVAR(sfx_lightning,NonLethal_Frequent), QEGVAR(sfx_lightning,Lethal), QEGVAR(sfx_lightning,Distant)}; coef = 1; };
        class interference       { presets[] = {QEGVAR(sfx_interference,Heavy)}; coef = 1; };
        class leaves             { presets[] = {QEGVAR(sfx_leaves,Storm)}; coef = 0.5; };
    };

    class GVAR(WildfireSmoke): GVAR(base) {
        scope = 2;
        displayName = CSTRING(WildfireSmoke);
        description = CSTRING(WildfireSmoke_desc);

        class weather: weather   { presets[] = {QEGVAR(fx_weather,WildfireSmoke)}; };
        class fog: fog           { presets[] = {QEGVAR(fx_weather,fog_Even_55)}; };
        class particle: particle { presets[] = {QEGVAR(fx_particle,Smoke_50), QEGVAR(fx_particle,Smoke_100), QEGVAR(fx_particle,Ash_Glowing), QEGVAR(fx_particle,Sparks), QEGVAR(fx_particle,Sparks_Soft)}; };
        class post: post         { presets[] = {QEGVAR(fx_post,CC_Wildfire), QEGVAR(fx_post,FG_Basic)}; };
        class ai_skill: ai_skill { presets[] = {QEGVAR(sfx_skill,reducedVisibility)}; coef = 1; };
        class blink              { presets[] = {QEGVAR(sfx_blink,Sand)}; coef = 1; };
        class leaves             { presets[] = {QEGVAR(sfx_leaves,Breeze)}; coef = 1; };
        class exposure           { presets[] = {QEGVAR(fx_post,Exposure_Smoke)}; coef = 1; };
        class fires              { presets[] = {QEGVAR(sfx_fires,Wildfire)}; coef = 1; };
    };

    // In the middle of the fire: flames all around and a sky full of sparks. Dry lightning started it, and still sets more on fire.
    // Nothing of it can harm anyone
    class GVAR(Firestorm): GVAR(base) {
        scope = 2;
        displayName = CSTRING(Firestorm);
        description = CSTRING(Firestorm_desc);

        class weather: weather   { presets[] = {QEGVAR(fx_weather,Firestorm)}; };
        class fog: fog           { presets[] = {QEGVAR(fx_weather,fog_Even_350)}; };
        class particle: particle { presets[] = {QEGVAR(fx_particle,Smoke_100), QEGVAR(fx_particle,Ash_Glowing), QEGVAR(fx_particle,Sparks), QEGVAR(fx_particle,Sparks_Soft)}; };
        class sound: sound       { presets[] = {QEGVAR(fx_sound,WindLong), QEGVAR(fx_sound,WindBursts)}; coef = 0.7; };
        class post: post         { presets[] = {QEGVAR(fx_post,CC_Firestorm), QEGVAR(fx_post,FG_Basic)}; };
        class exposure           { presets[] = {QEGVAR(fx_post,Exposure_Dark)}; coef = 1; };
        class ai_skill: ai_skill { presets[] = {QEGVAR(sfx_skill,reducedVisibility)}; coef = 0.7; };
        class blink              { presets[] = {QEGVAR(sfx_blink,Sand)}; coef = 0.5; };
        class fires              { presets[] = {QEGVAR(sfx_fires,Firestorm)}; coef = 1; };
        class lightning          { presets[] = {QEGVAR(sfx_lightning,Distant), QEGVAR(sfx_lightning,Dry)}; coef = 1; };
        class leaves             { presets[] = {QEGVAR(sfx_leaves,Breeze)}; coef = 1; };
    };
