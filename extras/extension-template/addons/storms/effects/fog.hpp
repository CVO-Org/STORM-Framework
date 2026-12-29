// Fog: how far you can see.
class storm_fx_weather_fog_base;

class mytag_fog_RedDust: storm_fx_weather_fog_base {
    scope = 2;

    visibility = 75;        // metres that one can see at intensity 1. STORM makes it the same on every terrain
    halfHeight = 0;         // 0: the same at every altitude. Otherwise the fog is half as dense every so many metres further up: 44 for a
                            // deep layer with clear mountains, 18 for fog on the ground
    altitude = "";          // "": the visibility counts where most players are, and follows them. Or metres above sea level, for a valley
};
