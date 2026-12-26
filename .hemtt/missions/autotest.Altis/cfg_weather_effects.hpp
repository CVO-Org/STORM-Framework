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
