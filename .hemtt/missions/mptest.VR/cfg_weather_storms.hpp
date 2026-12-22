// Storms of the weather scenario, included in CfgStorm_Presets (cfg_storms.hpp)

class mptest_storm_Snow     { scope = 2; class weather { presets[] = {"storm_fx_weather_SnowStorm"}; }; };
class mptest_storm_Rain     { scope = 2; class weather { presets[] = {"mptest_weather_Rain"}; }; };
class mptest_storm_NoClouds { scope = 2; class weather { presets[] = {"mptest_weather_NoClouds"}; }; };
class mptest_storm_Wind     { scope = 2; class weather { presets[] = {"mptest_weather_Wind"}; }; };
class mptest_storm_Fog      { scope = 2; class fog { presets[] = {"storm_fx_weather_fog_Dynamic_40"}; }; };
