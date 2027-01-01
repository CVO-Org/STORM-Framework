    // Weather of the storms in addons\presets\CfgStorm_More.hpp. Included at the end of CfgStorm_EffectPresets.

    // --- Rain. It looks like the rain of the terrain, so on a winter terrain it snows
    class GVAR(Thunderstorm): GVAR(base) {
        scope = 2;
        overcast = 1;
        rain = 1;
        waves = 0.7;
        lightnings = 0.5;   // far away. The strikes near the players are those of sfx_lightning
        temperature = -5;
    };

    class GVAR(Monsoon): GVAR(base) {
        scope = 2;
        overcast = 1;
        rain = 1;
        waves = 0.3;
        lightnings = 0;
    };

    class GVAR(Hurricane): GVAR(base) {
        scope = 2;
        overcast = 1;
        rain = 1;
        waves = 1;
        lightnings = 0.2;
    };

    // the hail itself is a particle preset, with some rain in between
    class GVAR(Hailstorm): GVAR(base) {
        scope = 2;
        overcast = 1;
        rain = 0.4;
        waves = 0.5;
        lightnings = 0.2;
        temperature = -8;
    };


    // --- Dry. Without a value for overcast, the clouds stay as they are
    class GVAR(Heatwave): GVAR(ClearSky) {
        temperature = 12;
        temperatureMin = 32;
    };

    class GVAR(Gale): GVAR(base) {
        scope = 2;
        overcast = 0.7;
        rain = 0;
        waves = 1;
        lightnings = 0;
    };

    // no new snow, the wind blows up what lies on the ground already
    class GVAR(GroundBlizzard): GVAR(base) {
        scope = 2;
        rain = 0;
        waves = 0.5;
        lightnings = 0;
        temperature = -10;
        temperatureMax = -3;
        humidity = 0.25;
    };

    class GVAR(IceFog): GVAR(base) {
        scope = 2;
        rain = 0;
        waves = 0;
        lightnings = 0;
        temperature = -20;
        temperatureMax = -10;
        humidity = 0.25;
    };

    // only clouds, so that no sun shines through the fog
    class GVAR(DenseFog): GVAR(base) {
        scope = 2;
        overcast = 0.8;
        rain = 0;
    };

    class GVAR(AshRain): GVAR(base) {
        scope = 2;
        overcast = 1;
        rain = 0;
        waves = 0.2;
        lightnings = 0;
        humidity = 0;       // ash covers wet ground
    };

    class GVAR(Armageddon): GVAR(AshRain) {
        waves = 0.5;
    };

    class GVAR(NuclearFallout): GVAR(AshRain) {
        overcast = 0.8;
    };

    class GVAR(WildfireSmoke): GVAR(base) {
        scope = 2;
        rain = 0;
        waves = 0.3;
        lightnings = 0;
        temperature = 8;
        humidity = 0;
    };
    class GVAR(Firestorm): GVAR(WildfireSmoke) {
        temperature = 15;
    };
