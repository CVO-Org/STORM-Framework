// Fog: how far you can see.
class storm_fx_weather_fog_base;

class mytag_fog_RedDust: storm_fx_weather_fog_base {
    scope = 2;

    value = 0.6;            // density, 0 to 1. From about 0.5 it also hides the sky
    decay = 0;              // 0: the same at every altitude. Above 0 the fog gets thinner with altitude, 0.0157 halves it every 44 m
    base = 0;               // altitude in metres above the sea where the fog has the density of "value". Only matters with a decay
    dynamic = 0;            // 1: "base" is above the ground where most players are, and follows them
    curve = 1;              // 1: the fog grows evenly with the storm. More: less fog while the storm is weak, for example 1.3
};
