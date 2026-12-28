// Variants of the storms, to compare several ideas in one run and from the same camera. tools\pictures.ps1 storms -Storm <name>
// finds every "class storm_presets_<name>" here. Nothing of it is in the mod: what is chosen has to be moved to the addons.
// Particles can only change in number, their look (CfgCloudlets) can't come from a mission.

class CfgStorm_EffectPresets {
    import storm_fx_post_CC_Mars_Storm from CfgStorm_EffectPresets;
    import storm_fx_post_CC_ColdSnow from CfgStorm_EffectPresets;
    import storm_fx_particle_Dust_35 from CfgStorm_EffectPresets;
    import storm_fx_particle_Snow_Band_Own from CfgStorm_EffectPresets;
    import storm_fx_particle_Snow_Band_Own_2 from CfgStorm_EffectPresets;
    import storm_fx_particle_Snow_Band_Own_3 from CfgStorm_EffectPresets;
    import storm_fx_particle_Snow_Band_Own_4 from CfgStorm_EffectPresets;
    import storm_fx_particle_Sand_Band_Own from CfgStorm_EffectPresets;
    import storm_fx_particle_Sand_Band_Own_2 from CfgStorm_EffectPresets;
    import storm_fx_particle_Sand_Band_Own_3 from CfgStorm_EffectPresets;
    import storm_fx_particle_Sand_Band_Own_4 from CfgStorm_EffectPresets;

    // --- Sandstorm: the colour
    // half way between the original picture and the preset
    class variant_CC_Mars_50: storm_fx_post_CC_Mars_Storm {
        brightness = 0.9;
        contrast = 0.9;
        offset = 0.025;
        blending_rgba[] = {0.5, -0.1, -0.6, 0.1};
        colorization_rgba[] = {-0.4, 1, 2.4, 1.15};
    };
    // a quarter of it
    class variant_CC_Mars_25: storm_fx_post_CC_Mars_Storm {
        brightness = 0.95;
        contrast = 0.95;
        offset = 0.0125;
        blending_rgba[] = {0.5, -0.1, -0.6, 0.05};
        colorization_rgba[] = {-0.4, 1, 2.4, 1.075};
    };

    // --- the minimum of the colours, only a difference below an intensity of 50 %
    class variant_CC_Mars_min25: storm_fx_post_CC_Mars_Storm { minimum = 0.25; };
    class variant_CC_Mars_min0: storm_fx_post_CC_Mars_Storm { minimum = 0; };
    class variant_CC_Snow_min25: storm_fx_post_CC_ColdSnow { minimum = 0.25; };
    class variant_CC_Snow_min0: storm_fx_post_CC_ColdSnow { minimum = 0; };

    // --- SnowStorm: darker
    class variant_CC_Snow_80: storm_fx_post_CC_ColdSnow { brightness = 0.8; };
    class variant_CC_Snow_65: storm_fx_post_CC_ColdSnow { brightness = 0.65; };

    // --- twice as much dust: 6,000 particles instead of 3,000
    class variant_Dust_double: storm_fx_particle_Dust_35 { interval = 0.005; };
    // --- the streaks alone, second round: many, many large ones, and large ones only close to the ground
    class variant_Snow_many: storm_fx_particle_Snow_Band_Own { interval = 0.01; sources = 6; placeRadius = 16; };
    class variant_Snow_big: storm_fx_particle_Snow_Band_Own { interval = 0.012; sources = 6; placeRadius = 18; cloudlet = "storm_fx_particle_Snow_Band_Own_Big"; };
    class variant_Snow_low: storm_fx_particle_Snow_Band_Own { interval = 0.012; sources = 6; placeRadius = 18; height = 0.2; cloudlet = "storm_fx_particle_Snow_Band_Own_Big"; };
    class variant_Snow_many_2: storm_fx_particle_Snow_Band_Own_2 { interval = 0.01; sources = 6; placeRadius = 16; };
    class variant_Snow_big_2: storm_fx_particle_Snow_Band_Own_2 { interval = 0.012; sources = 6; placeRadius = 18; cloudlet = "storm_fx_particle_Snow_Band_Own_2_Big"; };
    class variant_Snow_low_2: storm_fx_particle_Snow_Band_Own_2 { interval = 0.012; sources = 6; placeRadius = 18; height = 0.2; cloudlet = "storm_fx_particle_Snow_Band_Own_2_Big"; };
    class variant_Snow_many_3: storm_fx_particle_Snow_Band_Own_3 { interval = 0.01; sources = 6; placeRadius = 16; };
    class variant_Snow_big_3: storm_fx_particle_Snow_Band_Own_3 { interval = 0.012; sources = 6; placeRadius = 18; cloudlet = "storm_fx_particle_Snow_Band_Own_3_Big"; };
    class variant_Snow_low_3: storm_fx_particle_Snow_Band_Own_3 { interval = 0.012; sources = 6; placeRadius = 18; height = 0.2; cloudlet = "storm_fx_particle_Snow_Band_Own_3_Big"; };
    class variant_Snow_many_4: storm_fx_particle_Snow_Band_Own_4 { interval = 0.01; sources = 6; placeRadius = 16; };
    class variant_Snow_big_4: storm_fx_particle_Snow_Band_Own_4 { interval = 0.012; sources = 6; placeRadius = 18; cloudlet = "storm_fx_particle_Snow_Band_Own_4_Big"; };
    class variant_Snow_low_4: storm_fx_particle_Snow_Band_Own_4 { interval = 0.012; sources = 6; placeRadius = 18; height = 0.2; cloudlet = "storm_fx_particle_Snow_Band_Own_4_Big"; };
    class variant_Sand_many: storm_fx_particle_Sand_Band_Own { interval = 0.01; sources = 6; placeRadius = 16; };
    class variant_Sand_big: storm_fx_particle_Sand_Band_Own { interval = 0.012; sources = 6; placeRadius = 18; cloudlet = "storm_fx_particle_Sand_Band_Own_Big"; };
    class variant_Sand_low: storm_fx_particle_Sand_Band_Own { interval = 0.012; sources = 6; placeRadius = 18; height = 0.2; cloudlet = "storm_fx_particle_Sand_Band_Own_Big"; };
    class variant_Sand_many_2: storm_fx_particle_Sand_Band_Own_2 { interval = 0.01; sources = 6; placeRadius = 16; };
    class variant_Sand_big_2: storm_fx_particle_Sand_Band_Own_2 { interval = 0.012; sources = 6; placeRadius = 18; cloudlet = "storm_fx_particle_Sand_Band_Own_2_Big"; };
    class variant_Sand_low_2: storm_fx_particle_Sand_Band_Own_2 { interval = 0.012; sources = 6; placeRadius = 18; height = 0.2; cloudlet = "storm_fx_particle_Sand_Band_Own_2_Big"; };
    class variant_Sand_many_3: storm_fx_particle_Sand_Band_Own_3 { interval = 0.01; sources = 6; placeRadius = 16; };
    class variant_Sand_big_3: storm_fx_particle_Sand_Band_Own_3 { interval = 0.012; sources = 6; placeRadius = 18; cloudlet = "storm_fx_particle_Sand_Band_Own_3_Big"; };
    class variant_Sand_low_3: storm_fx_particle_Sand_Band_Own_3 { interval = 0.012; sources = 6; placeRadius = 18; height = 0.2; cloudlet = "storm_fx_particle_Sand_Band_Own_3_Big"; };
    class variant_Sand_many_4: storm_fx_particle_Sand_Band_Own_4 { interval = 0.01; sources = 6; placeRadius = 16; };
    class variant_Sand_big_4: storm_fx_particle_Sand_Band_Own_4 { interval = 0.012; sources = 6; placeRadius = 18; cloudlet = "storm_fx_particle_Sand_Band_Own_4_Big"; };
    class variant_Sand_low_4: storm_fx_particle_Sand_Band_Own_4 { interval = 0.012; sources = 6; placeRadius = 18; height = 0.2; cloudlet = "storm_fx_particle_Sand_Band_Own_4_Big"; };
};

class CfgStorm_Presets {
    import storm_presets_Sandstorm from CfgStorm_Presets;
    import storm_presets_SnowStorm from CfgStorm_Presets;
    import storm_presets_base from CfgStorm_Presets;
    import storm_presets_Sandstorm_Drift from CfgStorm_Presets;
    import storm_presets_GroundBlizzard from CfgStorm_Presets;

    // --- Sandstorm, less of everything that covers the dust
    class storm_presets_Sandstorm_fog70: storm_presets_Sandstorm {
        class fog: fog           { presets[] = {"storm_fx_weather_fog_Static_70"}; };
    };
    class storm_presets_Sandstorm_colour50: storm_presets_Sandstorm {
        class post: post         { presets[] = {"variant_CC_Mars_50", "storm_fx_post_FG_Storm", "storm_fx_post_DB_20"}; };
    };
    class storm_presets_Sandstorm_fog70_colour50: storm_presets_Sandstorm_fog70 {
        class post: post         { presets[] = {"variant_CC_Mars_50", "storm_fx_post_FG_Storm", "storm_fx_post_DB_20"}; };
    };
    class storm_presets_Sandstorm_fog70_colour25: storm_presets_Sandstorm_fog70 {
        class post: post         { presets[] = {"variant_CC_Mars_25", "storm_fx_post_FG_Storm", "storm_fx_post_DB_20"}; };
    };
    class storm_presets_Sandstorm_fog70_colour50_dust: storm_presets_Sandstorm_fog70_colour50 {
        class particle: particle { presets[] = {"storm_fx_particle_Branches", "variant_Dust_double", "storm_fx_particle_Dust_100"}; };
    };

    // --- the minimum of the colours
    class storm_presets_Sandstorm_min25: storm_presets_Sandstorm {
        class post: post         { presets[] = {"variant_CC_Mars_min25", "storm_fx_post_FG_Storm", "storm_fx_post_DB_20"}; };
    };
    class storm_presets_Sandstorm_min0: storm_presets_Sandstorm {
        class post: post         { presets[] = {"variant_CC_Mars_min0", "storm_fx_post_FG_Storm", "storm_fx_post_DB_20"}; };
    };
    class storm_presets_SnowStorm_min25: storm_presets_SnowStorm {
        class post: post         { presets[] = {"variant_CC_Snow_min25", "storm_fx_post_FG_Storm_10", "storm_fx_post_DB_15"}; };
    };
    class storm_presets_SnowStorm_min0: storm_presets_SnowStorm {
        class post: post         { presets[] = {"variant_CC_Snow_min0", "storm_fx_post_FG_Storm_10", "storm_fx_post_DB_15"}; };
    };

    // --- SnowStorm, darker and with more snow in the air
    class storm_presets_SnowStorm_dark80: storm_presets_SnowStorm {
        class post: post         { presets[] = {"variant_CC_Snow_80", "storm_fx_post_FG_Storm_10", "storm_fx_post_DB_15"}; };
    };
    class storm_presets_SnowStorm_dark65: storm_presets_SnowStorm {
        class post: post         { presets[] = {"variant_CC_Snow_65", "storm_fx_post_FG_Storm_10", "storm_fx_post_DB_15"}; };
    };
    // blown up snow on top of it: 15,000 particles, the limit
    class storm_presets_SnowStorm_burst: storm_presets_SnowStorm {
        class particle: particle { presets[] = {"storm_fx_particle_Snow", "storm_fx_particle_SnowBurst_35"}; };
    };
    class storm_presets_SnowStorm_dark80_burst: storm_presets_SnowStorm_dark80 {
        class particle: particle { presets[] = {"storm_fx_particle_Snow", "storm_fx_particle_SnowBurst_35"}; };
    };

    // --- STORM's own particles (addons\fx_particle\CfgCloudlets_Own.hpp). Each look with fog 0.9 and 0.7 in the same
    // scene, the rest of the storm unchanged. No storm of the mod uses them yet: these are only for pictures
    // Sandstorm with the own clouds and streaks on top of its dust: Sandstorm 6,500 + 500 + 730
    class storm_presets_Sandstorm_own: storm_presets_Sandstorm {
        class particle: particle { presets[] = {"storm_fx_particle_Branches", "storm_fx_particle_Dust_35", "storm_fx_particle_Dust_100", "storm_fx_particle_Dust_Cloud_Own", "storm_fx_particle_Dust_Cloud_Own_2", "storm_fx_particle_Dust_Cloud_Own_3", "storm_fx_particle_Dust_Cloud_Own_4", "storm_fx_particle_Sand_Band_Own", "storm_fx_particle_Sand_Band_Own_2", "storm_fx_particle_Sand_Band_Own_3", "storm_fx_particle_Sand_Band_Own_4"}; };
    };
    class storm_presets_Sandstorm_own_fog70: storm_presets_Sandstorm_own {
        class fog: fog           { presets[] = {"storm_fx_weather_fog_Static_70"}; };
    };

    // Sandstorm_Drift with the own streaks instead of SandBands and the own clouds instead of SandHaze and SandLow
    class storm_presets_Drift_own: storm_presets_Sandstorm_Drift {
        class particle: particle { presets[] = {"storm_fx_particle_Sand_Band_Own", "storm_fx_particle_Sand_Band_Own_2", "storm_fx_particle_Sand_Band_Own_3", "storm_fx_particle_Sand_Band_Own_4", "storm_fx_particle_SandGrains", "storm_fx_particle_Dust_Cloud_Own", "storm_fx_particle_Dust_Cloud_Own_2", "storm_fx_particle_Dust_Cloud_Own_3", "storm_fx_particle_Dust_Cloud_Own_4", "storm_fx_particle_SandPuffs", "storm_fx_particle_SandPuffs_Dark", "storm_fx_particle_SandPuffs_High"}; };
    };
    class storm_presets_Drift_own_fog90: storm_presets_Drift_own {
        class fog: fog           { presets[] = {"storm_fx_weather_fog_Static_90"}; };
    };
    // Sandstorm_Drift as it was before the own clouds, with SandHaze and SandLow: to compare
    class storm_presets_Drift_before: storm_presets_Sandstorm_Drift {
        class particle: particle { presets[] = {"storm_fx_particle_SandBands", "storm_fx_particle_SandGrains", "storm_fx_particle_SandHaze", "storm_fx_particle_SandLow", "storm_fx_particle_SandPuffs", "storm_fx_particle_SandPuffs_Dark", "storm_fx_particle_SandPuffs_High"}; };
    };
    class storm_presets_Sandstorm_Drift_fog90: storm_presets_Sandstorm_Drift {
        class fog: fog           { presets[] = {"storm_fx_weather_fog_Static_90"}; };
    };

    // the own particles alone: no weather, fog, colours or other particles
    class storm_presets_ownbands_alone: storm_presets_base {
        scope = 2;
        class particle: particle { presets[] = {"storm_fx_particle_Sand_Band_Own", "storm_fx_particle_Sand_Band_Own_2", "storm_fx_particle_Sand_Band_Own_3", "storm_fx_particle_Sand_Band_Own_4"}; };
    };
    class storm_presets_ownclouds_alone: storm_presets_base {
        scope = 2;
        class particle: particle { presets[] = {"storm_fx_particle_Dust_Cloud_Own", "storm_fx_particle_Dust_Cloud_Own_2", "storm_fx_particle_Dust_Cloud_Own_3", "storm_fx_particle_Dust_Cloud_Own_4"}; };
    };

    // --- the streaks after the rework of 28 December 2026, each next to the storm with the bands of the game
    class storm_presets_GroundBlizzard_own: storm_presets_GroundBlizzard {
        class particle: particle { presets[] = {"storm_fx_particle_SnowHaze", "storm_fx_particle_SnowPuffs", "storm_fx_particle_Snow_Band_Own", "storm_fx_particle_Snow_Band_Own_2", "storm_fx_particle_Snow_Band_Own_3", "storm_fx_particle_Snow_Band_Own_4"}; };
    };
    class storm_presets_SnowStorm_own: storm_presets_SnowStorm {
        class particle: particle { presets[] = {"storm_fx_particle_Snow", "storm_fx_particle_SnowHaze", "storm_fx_particle_Snow_Band_Own", "storm_fx_particle_Snow_Band_Own_2", "storm_fx_particle_Snow_Band_Own_3", "storm_fx_particle_Snow_Band_Own_4"}; };
    };
    class storm_presets_Sandstorm_bands: storm_presets_Sandstorm {
        class particle: particle { presets[] = {"storm_fx_particle_Dust_35", "storm_fx_particle_SandBands", "storm_fx_particle_SandGrains"}; };
    };
    class storm_presets_Sandstorm_streaks: storm_presets_Sandstorm {
        class particle: particle { presets[] = {"storm_fx_particle_Dust_35", "storm_fx_particle_SandGrains", "storm_fx_particle_Sand_Band_Own", "storm_fx_particle_Sand_Band_Own_2", "storm_fx_particle_Sand_Band_Own_3", "storm_fx_particle_Sand_Band_Own_4"}; };
    };
    // alone, with the wind of the storm but without its fog, colours and other particles
    class storm_presets_snowstreaks_alone: storm_presets_base {
        scope = 2;
        class weather: weather   { presets[] = {"storm_fx_weather_GroundBlizzard"}; };
        class particle: particle { presets[] = {"storm_fx_particle_Snow_Band_Own", "storm_fx_particle_Snow_Band_Own_2", "storm_fx_particle_Snow_Band_Own_3", "storm_fx_particle_Snow_Band_Own_4"}; };
    };
    class storm_presets_sandstreaks_alone: storm_presets_base {
        scope = 2;
        class weather: weather   { presets[] = {"storm_fx_weather_Sandstorm"}; };
        class particle: particle { presets[] = {"storm_fx_particle_Sand_Band_Own", "storm_fx_particle_Sand_Band_Own_2", "storm_fx_particle_Sand_Band_Own_3", "storm_fx_particle_Sand_Band_Own_4"}; };
    };
    class storm_presets_snow_many: storm_presets_snowstreaks_alone {
        class particle: particle { presets[] = {"variant_Snow_many", "variant_Snow_many_2", "variant_Snow_many_3", "variant_Snow_many_4"}; };
    };
    class storm_presets_snow_big: storm_presets_snowstreaks_alone {
        class particle: particle { presets[] = {"variant_Snow_big", "variant_Snow_big_2", "variant_Snow_big_3", "variant_Snow_big_4"}; };
    };
    class storm_presets_snow_low: storm_presets_snowstreaks_alone {
        class particle: particle { presets[] = {"variant_Snow_low", "variant_Snow_low_2", "variant_Snow_low_3", "variant_Snow_low_4"}; };
    };
    class storm_presets_sand_many: storm_presets_sandstreaks_alone {
        class particle: particle { presets[] = {"variant_Sand_many", "variant_Sand_many_2", "variant_Sand_many_3", "variant_Sand_many_4"}; };
    };
    class storm_presets_sand_big: storm_presets_sandstreaks_alone {
        class particle: particle { presets[] = {"variant_Sand_big", "variant_Sand_big_2", "variant_Sand_big_3", "variant_Sand_big_4"}; };
    };
    class storm_presets_sand_low: storm_presets_sandstreaks_alone {
        class particle: particle { presets[] = {"variant_Sand_low", "variant_Sand_low_2", "variant_Sand_low_3", "variant_Sand_low_4"}; };
    };
};
