// Storms of the weather scenario, included in CfgStorms (cfg_storms.hpp)

class mptest_storm_Snow     { scope = 2; weather = "storm_fx_weather_SnowStorm"; wind_speed = 7.5; wind_gusts = 1; };
class mptest_storm_Rain     { scope = 2; weather = "mptest_weather_Rain"; wind_speed = 7.5; wind_gusts = 1; };
class mptest_storm_NoClouds { scope = 2; weather = "mptest_weather_NoClouds"; };
// only wind with the gusts, for the measurement of the traffic (fn_scenarioWindNet.sqf)
class mptest_storm_Wind     { scope = 2; wind_speed = 10; wind_gusts = 1; };
class mptest_storm_Fog      { scope = 2; fog_viewDistance = 13; fog_halfHeight = 44; };
