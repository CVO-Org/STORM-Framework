// Storms for the weather suite (tests\fn_weather.sqf), included in CfgStorms (cfg_presets.hpp)

class weathertest_Sand     { scope = 2; weather = "storm_fx_weather_Sandstorm"; wind_speed = 15; wind_gusts = 1; };
class weathertest_Snow     { scope = 2; weather = "storm_fx_weather_SnowStorm"; wind_speed = 7.5; wind_gusts = 1; };
class weathertest_Rain     { scope = 2; weather = "weathertest_fx_Rain"; wind_speed = 4; wind_gusts = 1; };
class weathertest_OnlyWaves { scope = 2; weather = "weathertest_fx_OnlyWaves"; };
class weathertest_HalfSnow { scope = 2; weather = "storm_fx_weather_SnowStorm"; weather_coef = 0.5; };
class weathertest_Cold     { scope = 2; weather = "weathertest_fx_Cold"; };
class weathertest_Limit    { scope = 2; weather = "storm_fx_weather_SnowStorm"; };
class weathertest_Warm     { scope = 2; weather = "weathertest_fx_Warm"; };

// wind suite (tests\fn_wind.sqf). The storm's own gusts come often, so a test sees several
class windtest_OnlyWind    { scope = 2; wind_speed = 12; };
class windtest_Gusts       { scope = 2; wind_speed = 10; wind_gusts = 1; wind_gustPause = 3; };
class windtest_Hurricane   { scope = 2; wind_speed = 30; wind_gusts = 1; wind_gustPause = 3; };

// editor suite (tests\fn_editor.sqf)
class editortest_Static    { scope = 2; fog_viewDistance = 55; };

// fog suite (tests\fn_fog.sqf)
class fogtest_Static       { scope = 2; fog = "fogtest_fx_55"; };
class fogtest_Dynamic      { scope = 2; fog = "fogtest_fx_13"; };
class fogtest_Both         { scope = 2; weather = "storm_fx_weather_Sandstorm"; fog = "fogtest_fx_55"; };
