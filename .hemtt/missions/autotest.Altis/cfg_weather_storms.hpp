// Storms for the weather suite (tests\fn_weather.sqf), included in CfgStorm_Presets (cfg_presets.hpp)

class weathertest_Sand     { scope = 2; class weather { presets[] = {"storm_fx_weather_Sandstorm"}; }; };
class weathertest_Snow     { scope = 2; class weather { presets[] = {"storm_fx_weather_SnowStorm"}; }; };
class weathertest_Rain     { scope = 2; class weather { presets[] = {"weathertest_fx_Rain"}; }; };
class weathertest_OnlyWind { scope = 2; class weather { presets[] = {"weathertest_fx_OnlyWind"}; }; };
class weathertest_Gusts    { scope = 2; class weather { presets[] = {"weathertest_fx_Gusts"}; }; };
class weathertest_Hurricane { scope = 2; class weather { presets[] = {"weathertest_fx_Hurricane"}; }; };
class weathertest_HalfSnow { scope = 2; class weather { presets[] = {"storm_fx_weather_SnowStorm"}; coef = 0.5; }; };
class weathertest_Cold     { scope = 2; class weather { presets[] = {"weathertest_fx_Cold"}; }; };
class weathertest_Limit    { scope = 2; class weather { presets[] = {"storm_fx_weather_SnowStorm"}; }; };
class weathertest_Warm     { scope = 2; class weather { presets[] = {"weathertest_fx_Warm"}; }; };

// fog suite (tests\fn_fog.sqf)
class fogtest_Static       { scope = 2; class fog { presets[] = {"storm_fx_weather_fog_Static_70"}; }; };
class fogtest_Dynamic      { scope = 2; class fog { presets[] = {"storm_fx_weather_fog_Dynamic_40"}; }; };
class fogtest_Late         { scope = 2; class fog { presets[] = {"storm_fx_weather_fog_Dynamic_30"}; }; };
class fogtest_Both         { scope = 2; class weather { presets[] = {"storm_fx_weather_Sandstorm"}; }; class fog { presets[] = {"storm_fx_weather_fog_Static_70"}; }; };
