// Effect presets of the weather scenario, included in CfgStorm_EffectPresets (cfg_storms.hpp)

import storm_fx_weather_SnowStorm from CfgStorm_EffectPresets;

class mptest_weather_Rain: storm_fx_weather_SnowStorm {
    rain = 0.8;
    lightnings = 0.5;
    class RainParticles {};
};
// can't work, for the warning in the log of the server
class mptest_weather_NoClouds: storm_fx_weather_SnowStorm {
    overcast = 0.2;
};
// only wind with the gusts, for the measurement of the traffic (fn_scenarioWindNet.sqf)
class mptest_weather_Wind {
    scope = 2;
    effect = "weather";
    wind = 10;
    gusts = 1;
};
