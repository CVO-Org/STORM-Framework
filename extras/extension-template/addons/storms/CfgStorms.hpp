// Your storms. A storm has one line per effect, with the effect presets that it uses.
class CfgStorms {
    class mytag_storm_RedDust {
        scope = 2;                              // 2: can be used, 0: only a base for other classes
        displayName = "Red dust storm";         // name in the lists of the Zeus and Eden modules
        description = "Red dust with dry lightning. You see about 75 m.";       // tooltip there, what the storm is like

        // Own effect presets from the folder "effects", or those of STORM.
        // Delete the line of an effect that your storm doesn't need. A name with [] takes a list, the others take one effect preset
        weather = "mytag_weather_RedDust";
        // The wind needs no effect preset of its own, its values are in the storm
        wind_speed = 12;                        // metres per second: 10 is a fresh breeze, 20 a gale, 32 a hurricane
        wind_gusts = 0.8;                       // 0 to 1, how strong the gusts are
        wind_gustPause = 12;                    // average seconds between two gusts
        fog = "mytag_fog_RedDust";
        particles[] = {"mytag_particle_RedDust", "storm_fx_particle_Branches"};
        sounds[] = {"mytag_sound_Wind", "storm_fx_wind_WindLong"};
        class postProcessing {
            colorCorrections = "mytag_post_RedDust";
            filmGrain = "storm_fx_post_FG_Storm";
        };
        ai_skill = "mytag_ai_skill_RedDust";
        lightning[] = {"mytag_lightning_Dry"};
        blink = "mytag_blink_RedDust";

        // <name>_coef makes one effect weaker or stronger than the rest of the storm, 0 to 1.5
        sounds_coef = 1;

        // Modifiers can be switched on together with the storm. Only write down what is different
        class modifiers {
            class Light {
                displayName = "Light";
                description = "Less dust in the air, and no lightning.";

                fog_viewDistance = 200;         // changes one value of the fog: <name>_<value in the effect preset>
                ai_skill_coef = 0.5;
                lightning[] = {};               // no lightning
            };
        };
    };
};
