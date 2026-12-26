// Weather: clouds, rain or snow, wind and temperature. All values are those of the full storm.
// "" leaves a value as it is in the mission.
class storm_fx_weather_base;

class mytag_weather_RedDust: storm_fx_weather_base {
    scope = 2;

    overcast = 0.6;         // clouds, 0 to 1. They change slowly. Rain and snow need at least 0.5
    rain = 0;               // 0 to 1, 0 keeps it dry
    wind = 12;              // metres per second: 10 is a fresh breeze, 20 a gale, 32 a hurricane
    gusts = 0.8;            // 0 to 1, how strong the gusts are
    gustPause = 12;         // average seconds between two gusts
    waves = 0.8;            // 0 to 1
    lightnings = 0;         // lightning far away in the clouds, 0 to 1. For strikes near the players see lightning.hpp
    temperature = 5;        // change in degrees Celsius, for ACE. -15 is 15 degrees colder
    humidity = 0;           // how wet the ground is, 0 to 1. From about 0.5 footsteps splash. "" for a storm with rain
};

// For snow, start from the snowstorm of STORM. It brings the snowflakes:
// class storm_fx_weather_SnowStorm;
// class mytag_weather_Snow: storm_fx_weather_SnowStorm {
//     wind = 15;
// };
