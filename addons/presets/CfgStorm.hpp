// The storms that come with the mod. How to add own ones or own modifiers in a mission: extras\examples\description.ext
class CfgStorms {
    // All values are those at intensity 1. An effect that isn't in a storm stays as it is in the mission.
    // <property>_coef makes an effect weaker or stronger than the rest of the storm, 0 to 1.5
    // All particle presets of a storm together: at most about 15,000 live particles, see "Particle limit" in docs\DESIGN.md
    class StormBase {
        scope = 0;                                  // 0: base class, 2: usable
        displayName = "";                           // name in the lists of the modules
        description = "";                           // one or two sentences, shown as the tooltip there
    };


    // --- Sand and dust: about 4,600 particles
    class Sandstorm: StormBase {
        scope = 2;
        displayName = CSTRING(Sandstorm);
        description = CSTRING(Sandstorm_desc);

        weather = QEGVAR(fx_weather,Sandstorm);
        wind_speed = 15;
        wind_gusts = 1;
        fog_viewDistance = 30;
        particles[] = {QEGVAR(presets,Dust_35), QEGVAR(presets,Dust_High), QEGVAR(presets,SandGrains)};
        blowing[] = {QEGVAR(fx_blowing,SandStreamers)};
        plumes[] = {QEGVAR(fx_blowing,SandPlumes)};
        sounds[] = {QEGVAR(fx_wind,WindBursts)};
        class postProcessing {
            colorCorrections = QEGVAR(presets,CC_Mars_Storm);
            filmGrain = QEGVAR(presets,FG_Storm);
            blur = QEGVAR(presets,DB_20);
        };
        ai_skill = QEGVAR(fx_skill,reducedVisibility);
        blink = QEGVAR(fx_blink,Sand);
        leafabscission = QEGVAR(fx_leafabscission,Wind);
        leafabscission_coef = 0.5;
        debris[] = {QEGVAR(fx_debris,Debris)};
        debris_coef = 0.3;

        class modifiers {
            class LessFog {
                displayName = CSTRING(modifier_LessFog);
                description = CSTRING(modifier_LessFog_desc);
                fog_viewDistance = 100;
            };
            class Red {
                displayName = CSTRING(modifier_Red);
                description = CSTRING(modifier_Red_desc);
                class postProcessing { colorCorrections = QEGVAR(presets,CC_Sand_Red); };
            };
            class Yellow {
                displayName = CSTRING(modifier_Yellow);
                description = CSTRING(modifier_Yellow_desc);
                class postProcessing { colorCorrections = QEGVAR(presets,CC_Sand_Yellow); };
            };
            class Brown {
                displayName = CSTRING(modifier_Brown);
                description = CSTRING(modifier_Brown_desc);
                class postProcessing { colorCorrections = QEGVAR(presets,CC_Sand_Brown); };
            };
            class Green {
                displayName = CSTRING(modifier_Green);
                description = CSTRING(modifier_Green_desc);
                class postProcessing { colorCorrections = QEGVAR(presets,CC_Alias); };
            };
            class Pale {
                displayName = CSTRING(modifier_Pale);
                description = CSTRING(modifier_Pale_desc);
                class postProcessing { colorCorrections = QEGVAR(presets,CC_01); };
            };
            // sand that can be seen moving, with less fog in front of it
            class Drift {
                displayName = CSTRING(modifier_Drift);
                description = CSTRING(modifier_Drift_desc);
                fog_viewDistance = 55;
                particles[] = {QEGVAR(presets,SandGrains), QEGVAR(presets,Dust_Cloud_Own), QEGVAR(presets,Dust_Cloud_Own_2), QEGVAR(presets,Dust_Cloud_Own_3), QEGVAR(presets,Dust_Cloud_Own_4), QEGVAR(presets,Dust_Cloud_Own_High)};
            };
            class Thunder {
                displayName = CSTRING(modifier_Thunder);
                description = CSTRING(modifier_Thunder_desc);
                lightning[] = {QEGVAR(fx_lightning,Approaching)};
                interference = QEGVAR(fx_interference,Light);
                interference_coef = 0.5;
            };
        };
    };


    // --- Snow: about 6,700 particles, the calm one 6,000 and the white-out 8,100
    // what all three have in common
    class SnowBase: StormBase {
        weather = QEGVAR(fx_weather,SnowStorm);
        wind_speed = 7.5;
        wind_gusts = 1;
        fog_viewDistance = 13;
        sounds[] = {QEGVAR(fx_wind,WindBursts)};
        class postProcessing {
            colorCorrections = QEGVAR(presets,CC_ColdSnow);
            filmGrain = QEGVAR(presets,FG_Storm_10);
            blur = QEGVAR(presets,DB_15);
        };
        ai_skill = QEGVAR(fx_skill,reducedVisibility);
        blink = QEGVAR(fx_blink,Snow);
    };

    // the modifier that two of them have in common
    class SnowBase_Bleak: SnowBase {
        class modifiers {
            class Bleak {
                displayName = CSTRING(modifier_Bleak);
                description = CSTRING(modifier_Bleak_desc);
                class postProcessing { colorCorrections = QEGVAR(presets,CC_ColdSnow_Bleak); };
            };
        };
    };

    class Snowstorm: SnowBase_Bleak {
        scope = 2;
        displayName = CSTRING(Snowstorm);
        description = CSTRING(Snowstorm_desc);

        particles[] = {QEGVAR(presets,Snow), QEGVAR(presets,SnowHaze), QEGVAR(presets,SnowHaze_High)};
        blowing[] = {QEGVAR(fx_blowing,SnowStreamers)};

        class modifiers: modifiers {
            class LessFog {
                displayName = CSTRING(modifier_LessFog);
                description = CSTRING(modifier_LessFog_desc);
                fog_viewDistance = 45;
            };
            class Thunder {
                displayName = CSTRING(modifier_Thunder);
                description = CSTRING(modifier_Thunder_desc);
                lightning[] = {QEGVAR(fx_lightning,Approaching), QEGVAR(fx_lightning,NonLethal_Frequent)};
                interference = QEGVAR(fx_interference,Light);
                interference_coef = 0.3;
            };
        };
    };

    class CalmSnowfall: SnowBase_Bleak {
        scope = 2;
        displayName = CSTRING(CalmSnowfall);
        description = CSTRING(CalmSnowfall_desc);
        // calm snow: the birds call less, and only a few flocks go to their retreat
        avifauna_coef = 0.4;

        weather = QEGVAR(fx_weather,SnowStorm_Calm);
        wind_speed = 5;
        wind_gusts = 0.3;
        wind_gustPause = 25;
        particles[] = {QEGVAR(presets,Snow)};
        sounds_coef = 0.3;
        blink_coef = 0.3;
    };

    class Whiteout: SnowBase {
        scope = 2;
        displayName = CSTRING(Whiteout);
        description = CSTRING(Whiteout_desc);

        particles[] = {QEGVAR(presets,Snow), QEGVAR(presets,SnowHaze), QEGVAR(presets,SnowHaze_High), QEGVAR(presets,SnowBurst_35)};
        blowing[] = {QEGVAR(fx_blowing,SnowStreamers)};
        class postProcessing: postProcessing {
            blur = QEGVAR(presets,DB_20);
        };
    };

    #include "CfgStorm_More.hpp"
};
