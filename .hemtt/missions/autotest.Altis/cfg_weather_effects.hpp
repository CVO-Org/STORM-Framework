// Effect presets for the weather suite (tests\fn_weather.sqf), included in CfgStorm_EffectPresets (cfg_presets.hpp)

import storm_fx_weather_Sandstorm from CfgStorm_EffectPresets;
import storm_fx_weather_SnowStorm from CfgStorm_EffectPresets;

class weathertest_fx_Rain: storm_fx_weather_Sandstorm {
    rain = 0.8;
    humidity = "";
    wind = 4;
    class RainParticles {};
};
// the storm's own gusts, often, so a test sees several
class weathertest_fx_Gusts {
    scope = 2;
    effect = "weather";
    wind = 10;
    gusts = 1;
    gustPause = 3;
};
class weathertest_fx_Hurricane {
    scope = 2;
    effect = "weather";
    wind = 30;
    gusts = 1;
    gustPause = 3;
};
class weathertest_fx_OnlyWind {
    scope = 2;
    effect = "weather";
    wind = 12;
};
class weathertest_fx_Flakes: storm_fx_weather_SnowStorm {
    class RainParticles: RainParticles { dropSpeed = 3; };
};
class weathertest_fx_Cold {
    scope = 2;
    effect = "weather";
    temperature = -15;
};
class weathertest_fx_Warm: weathertest_fx_Cold {
    temperature = 10;
};

// fog suite (tests\fn_fog.sqf)
import storm_fx_weather_fog from CfgStorm_EffectPresets;

class fogtest_fx_55: storm_fx_weather_fog {
    viewDistance = 55;
};
// thinner with altitude, like the engine makes it
class fogtest_fx_13: storm_fx_weather_fog {
    viewDistance = 13;
    halfHeight = 44;
};
