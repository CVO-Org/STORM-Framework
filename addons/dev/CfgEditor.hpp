// Spots, weather templates and quick picks for the time of the editor. Other mods can add theirs. See "Dialog" and
// "Extending the editor" of the preset editor in extras\design\DESIGN.md
class CfgStorm_Editor {
    class Spots {
        // worldName
        class Altis {
            class Airport {
                displayName = CSTRING(editor_spot_Altis_Airport);
                // on the ground: x, y and the height above it
                position[] = {14600, 16760, 0};
                direction = 270;
            };
            class SaltFlats {
                displayName = CSTRING(editor_spot_Altis_SaltFlats);
                position[] = {23250, 18700, 0};
                direction = 90;
            };
            class Kavala {
                displayName = CSTRING(editor_spot_Altis_Kavala);
                position[] = {3640, 12930, 0};
                direction = 45;
            };
            class Pyrgos {
                displayName = CSTRING(editor_spot_Altis_Pyrgos);
                position[] = {16780, 12600, 0};
                direction = 0;
            };
        };
    };
    class Weather {
        class Clear {
            displayName = CSTRING(editor_weather_Clear);
            overcast = 0.1;
            rain = 0;
            // like fogParams
            fog[] = {0, 0, 0};
            // m/s east and north
            wind[] = {1, 1};
        };
        class Cloudy: Clear {
            displayName = CSTRING(editor_weather_Cloudy);
            overcast = 0.6;
            wind[] = {3, 2};
        };
        class Rain: Clear {
            displayName = CSTRING(editor_weather_Rain);
            overcast = 0.9;
            rain = 0.6;
            fog[] = {0.1, 0.01, 0};
            wind[] = {5, 4};
        };
        class Foggy: Clear {
            displayName = CSTRING(editor_weather_Foggy);
            overcast = 0.4;
            fog[] = {0.5, 0.02, 0};
            wind[] = {0.5, 0.5};
        };
    };
    class Times {
        class Dawn {
            displayName = CSTRING(editor_time_Dawn);
            // hours, like dayTime
            time = 5.5;
        };
        class Noon: Dawn {
            displayName = CSTRING(editor_time_Noon);
            time = 12;
        };
        class Evening: Dawn {
            displayName = CSTRING(editor_time_Evening);
            time = 18.5;
        };
        class Night: Dawn {
            displayName = CSTRING(editor_time_Night);
            time = 23;
        };
    };
};
