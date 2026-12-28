#include "\zrn\storm\addons\core\script_entries.hpp"

class CfgStorm_Effects {
    // clouds, rain or snow, wind, gusts, waves, lightning, temperature and wet ground. The server changes them for everyone
    class weather {
        runOn = "server";
        onApply  = QFUNC(weatherApply);
        onUpdate = QFUNC(weatherUpdate);
        onRemove = QFUNC(weatherRemove);
        slot = "weather";
        getWarnings = QFUNC(weatherGetWarnings);

        class entries {
            ENTRY_NUMBER_EMPTY(overcast,0,1,0.01,"");
            ENTRY_NUMBER_EMPTY(rain,0,1,0.01,"");
            ENTRY_NUMBER_EMPTY(wind,0,60,0.5,"m/s");
            ENTRY_NUMBER_EMPTY(gusts,0,1,0.01,"");
            ENTRY_NUMBER_EMPTY(gustPause,1,120,1,"s");
            ENTRY_NUMBER_EMPTY(waves,0,1,0.01,"");
            ENTRY_NUMBER_EMPTY(lightnings,0,1,0.01,"");
            ENTRY_NUMBER_EMPTY(temperature,-40,40,0.5,"°C");
            ENTRY_NUMBER_EMPTY(temperatureMax,-60,60,0.5,"°C");
            ENTRY_NUMBER_EMPTY(temperatureMin,-60,60,0.5,"°C");
            ENTRY_NUMBER_EMPTY(humidity,0,1,0.05,"");
            ENTRY_FIXED(RainParticles,"class");
        };
    };

    class fog {
        runOn = "server";
        onApply  = QFUNC(fogApply);
        onUpdate = QFUNC(fogUpdate);
        onRemove = QFUNC(fogRemove);
        slot = "fog";

        class entries {
            ENTRY_NUMBER(value,0,1,0.01,"");
            ENTRY_NUMBER(decay,-1,1,0.0001,"");
            ENTRY_NUMBER(base,-500,5000,10,"m");
            ENTRY_BOOL(dynamic);
            ENTRY_NUMBER(curve,0.5,3,0.1,"");
        };
    };
};

class CfgStorm_EffectPresets {
    // All values are those at intensity 1. With less they are between the weather from before the storm and the preset.
    // "" leaves a value as it is.
    class GVAR(base) {
        scope = 0;
        effect = "weather";

        overcast = "";      // 0..1. Rain and snow need at least 0.5, better 0.52
        rain = "";          // 0..1, also the amount of snow. 0 keeps it dry. With "", the engine starts rain on its own above overcast 0.5
        wind = "";          // speed in m/s, the direction stays. 10 is a fresh breeze, 20 a gale, 32 a hurricane
        gusts = "";         // 0..1. With wind and the setting "Advanced", the storm makes its own gusts: at 1 up to 40 % on top of the wind. Otherwise the engine's gusts
        gustPause = "";     // average seconds between two of the storm's own gusts. "" is 12
        waves = "";         // 0..1. Only visible with "Manual Override" in the Eden intel settings
        lightnings = "";    // 0..1. Same, and never with snow
        temperature = "";   // change in degrees Celsius, on top of the temperature of ACE. -15 is 15 degrees colder
        // Limits in degrees Celsius for the temperature with this change: never warmer than Max, never colder than Min. Both with the
        // same number: a fixed temperature. They count fully at any intensity, or weak snow would fall in the heat
        temperatureMax = "";
        temperatureMin = "";
        humidity = "";      // 0..1, how wet the ground is: from about 0.5 footsteps splash. The same at every intensity. With "", the engine makes it wet in the rain and dries it slowly

        // Optional, how a drop or flake looks and moves. Without this class, rain stays rain and snow stays snow. Missing values are those of normal rain
        // https://community.bistudio.com/wiki/Arma_3:_CfgWorlds_Config_Reference#class_RainParticles
        // class RainParticles {};
    };

    class GVAR(ClearSky): GVAR(base) {
        scope = 2;
        overcast = 0;
        rain = 0;
        wind = 0;
        gusts = 0;
        waves = 0;
        lightnings = 0;
        humidity = 0;
    };

    class GVAR(Sandstorm): GVAR(base) {
        scope = 2;
        overcast = 1;
        rain = 0;
        wind = 10;
        gusts = 1;
        waves = 1;
        lightnings = 0;
        humidity = 0;
    };

    class GVAR(SnowStorm): GVAR(base) {
        scope = 2;
        overcast = 1;
        rain = 1;
        wind = 7.5;
        gusts = 1;
        waves = 0.5;
        lightnings = 0;
        temperature = -15;
        temperatureMax = -2;
        // the engine doesn't change it while it snows: after rain, steps would sound wet for the whole storm
        humidity = 0.25;

        class RainParticles {
            rainDropTexture = "a3\data_f\snowflake16_ca.paa";
            texDropCount = 16;                  // has to match the texture
            minRainDensity = 0.001;
            effectRadius = 25;
            windCoef = 0.1;
            dropSpeed = 6;
            rndSpeed = 0.5;
            rndDir = 0.5;
            dropWidth = 0.2;
            dropHeight = 0.2;
            dropColor[] = {0.1, 0.1, 0.1, 0.5};
            lumSunFront = 0.3;
            lumSunBack = 0.3;
            refractCoef = 0.5;
            refractSaturation = 0.3;
            snow = 1;                           // sound of snow, no thunder
            dropColorStrong = 0;
        };
    };

    class GVAR(SnowStorm_Calm): GVAR(SnowStorm) {
        wind = 5;
        gusts = 0.3;
        gustPause = 25;

        class RainParticles: RainParticles {
            dropSpeed = 4;
        };
    };

    // Fog. Less intensity means less density, between the fog from before the storm and the preset
    class GVAR(fog_base) {
        scope = 0;
        effect = "fog";

        // The values are for a terrain with normal fog, like Altis. Where it is thinner, like on Livonia, the storm makes up for it
        value = 0;          // 0..1, density at the base altitude. From about 0.5 it also hides the sky
        decay = 0;          // -1..1, how fast it gets thinner with altitude. 0 is the same everywhere, 0.0157 halves it every 44 m.
                            // Clients in multiplayer only get multiples of 1/127: 0.0078, 0.0157, 0.0236 and so on
        base = 0;           // altitude in m above sea level. Doesn't matter with a decay of 0
        dynamic = 0;        // 1: base is above the ground where most players are, and follows them
        curve = 1;          // 1: the value grows evenly with the intensity. More: less fog at low intensity, and the same at 1
    };

    // Simple fog: the same density everywhere, so all players see the same at any altitude. Not dense enough for a sight of a few metres
    class GVAR(fog_Static_30): GVAR(fog_base) {
        scope = 2;
        value = 0.3;
    };
    class GVAR(fog_Static_50): GVAR(fog_Static_30) {
        value = 0.5;
    };
    class GVAR(fog_Static_70): GVAR(fog_Static_30) {
        value = 0.7;
    };
    class GVAR(fog_Static_90): GVAR(fog_Static_30) {
        value = 0.9;
    };

    // Dense fog that follows the players: much denser on the ground than value says, and thinner with altitude, so mountains and
    // aircraft are above it. Used by the sandstorms and snowstorms
    class GVAR(fog_Dynamic_20): GVAR(fog_base) {
        scope = 2;
        value = 0.2;
        decay = 0.0157;
        base = 180;
        dynamic = 1;
    };
    class GVAR(fog_Dynamic_40): GVAR(fog_Dynamic_20) {
        value = 0.4;
    };
    // for the light sandstorm: at full intensity one sees about twice as far as with fog_Dynamic_40, at 20 % much further
    class GVAR(fog_Dynamic_30): GVAR(fog_Dynamic_40) {
        value = 0.3;
        curve = 1.2;
    };

    // Fog that lies on the ground and follows the players: dense around them, but the sky and high ground stay visible. It halves
    // every 18 m of altitude. Below the players it gets denser by as much, so not for a mission with players in the valley and on the mountain
    class GVAR(fog_Ground_50): GVAR(fog_base) {
        scope = 2;
        value = 0.5;
        decay = 0.0393;
        dynamic = 1;
    };
    class GVAR(fog_Ground_70): GVAR(fog_Ground_50) {
        value = 0.7;
    };
    class GVAR(fog_Ground_30): GVAR(fog_Ground_50) {
        value = 0.3;
    };

    #include "CfgStorm_More.hpp"
};
