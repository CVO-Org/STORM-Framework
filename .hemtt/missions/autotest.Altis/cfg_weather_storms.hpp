// Storms for the weather suite (tests\fn_weather.sqf), included in CfgStorms (cfg_presets.hpp)

class weathertest_Sand     { scope = 2; weather = "storm_fx_weather_Sandstorm"; };
class weathertest_Snow     { scope = 2; weather = "storm_fx_weather_SnowStorm"; };
class weathertest_Rain     { scope = 2; weather = "weathertest_fx_Rain"; };
class weathertest_OnlyWind { scope = 2; weather = "weathertest_fx_OnlyWind"; };
class weathertest_Gusts    { scope = 2; weather = "weathertest_fx_Gusts"; };
class weathertest_Hurricane { scope = 2; weather = "weathertest_fx_Hurricane"; };
class weathertest_HalfSnow { scope = 2; weather = "storm_fx_weather_SnowStorm"; weather_coef = 0.5; };
class weathertest_Cold     { scope = 2; weather = "weathertest_fx_Cold"; };
class weathertest_Limit    { scope = 2; weather = "storm_fx_weather_SnowStorm"; };
class weathertest_Warm     { scope = 2; weather = "weathertest_fx_Warm"; };

// editor suite (tests\fn_editor.sqf)
class editortest_Static    { scope = 2; fog_viewDistance = 55; };

// fog suite (tests\fn_fog.sqf)
class fogtest_Static       { scope = 2; fog = "fogtest_fx_55"; };
class fogtest_Dynamic      { scope = 2; fog = "fogtest_fx_13"; };
class fogtest_Both         { scope = 2; weather = "storm_fx_weather_Sandstorm"; fog = "fogtest_fx_55"; };
