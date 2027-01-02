// The birds: which species there are, how their flocks live, and how many of them a terrain has. All numbers are in this one
// place. A mission can set every value and add classes with a class of the same name in its description.ext, other mods can add
// classes here.
class CfgStorm_Avifauna {
    // Flocks around a group of 4 or more players, on a terrain with the amount 1 and the setting "Amount" at 100 %
    flocks = 6;
    // Metres around a player in which flocks are kept. Players within groupRadius of each other share their flocks
    radius = 400;
    groupRadius = 150;
    // No new flock is closer to a player than this
    distanceMin = 40;
    // A flock that is there already may be this many times further away than a new one
    margin = 1.5;
    // Seconds that the flocks are ahead of a player who moves
    leadTime = 20;
    // Seconds after which a flock that no player is near is forgotten
    memory = 1800;

    // How much the flocks call: the half hour after sunrise, in full rain, and on a terrain without crows with "on every terrain"
    dawnTime = 0.5;
    dawnRate = 1.6;
    rainRate = 0.4;
    everywhereAmount = 0.3;

    class Species {
        class Crow {
            // CfgNonAIVehicles class of one bird
            vehicle = QGVAR(Crow);
            // playSound3D: volume of a call, and metres up to which it is heard
            volume = 2;
            distance = 350;
            // Every flock has its own voice in between
            pitchMin = 0.92;
            pitchMax = 1.08;
            // The second bird of a pair answers this much higher
            pitchAnswer = 0.07;

            class Sounds {
                call[] = {
                    SOUND(crow_call_01), SOUND(crow_call_02), SOUND(crow_call_03), SOUND(crow_call_04), SOUND(crow_call_05),
                    SOUND(crow_call_06), SOUND(crow_call_07), SOUND(crow_call_08), SOUND(crow_call_09), SOUND(crow_call_10)
                };
                caw[] = {SOUND(crow_caw_01), SOUND(crow_caw_02)};
                double[] = {SOUND(crow_double_01)};
                series[] = {SOUND(crow_series_01), SOUND(crow_series_02), SOUND(crow_series_03), SOUND(crow_series_04)};
                takeoff[] = {SOUND(wings_takeoff_01), SOUND(wings_takeoff_02), SOUND(wings_takeoff_03)};
                flap[] = {SOUND(wings_flap_01), SOUND(wings_flap_02)};
            };
        };
    };

    // The kinds of flocks. A terrain says which share of its flocks are pairs, the others are groups
    class Kinds {
        class Group {
            species = "Crow";
            // Share of the flocks of this kind that a lone player gets, a group of 4 or more gets all of them
            loneShare = 0.4;
            // Plants of the terrain a flock can sit in (nearestTerrainObjects), and how tall one has to be, in metres
            plants[] = {"TREE"};
            heightMin = 10;
            // Birds in a plant of heightMin, and in one of heightMax and taller
            heightMax = 25;
            countMin = 4;
            countMax = 12;
            // Share of the height of a plant at which the birds sit
            perch = 0.8;

            // What one hears: calls per minute, and the sounds of the species they are picked from. A name that is there twice
            // is picked twice as often
            class Moods {
                class calm {
                    rate = 3;
                    sounds[] = {"call", "call", "call", "double"};
                };
                class uneasy {
                    rate = 8;
                    sounds[] = {"call", "caw", "double"};
                };
                class alarm {
                    rate = 14;
                    sounds[] = {"series", "series", "caw"};
                };
                class flight {
                    rate = 9;
                    sounds[] = {"caw", "caw", "series"};
                };
            };
        };

        // Two birds that stay at their tree. They also take small trees and large bushes
        class Pair: Group {
            loneShare = 0.6;
            plants[] = {"TREE", "SMALL TREE", "BUSH"};
            heightMin = 4;
            heightMax = 4;
            countMin = 2;
            countMax = 2;

            class Moods: Moods {
                class calm: calm {
                    rate = 1.2;
                    sounds[] = {"call"};
                };
                class uneasy: uneasy {
                    rate = 4;
                };
                class alarm: alarm {
                    rate = 10;
                    sounds[] = {"caw", "caw", "double"};
                };
                class flight: flight {
                    rate = 6;
                    sounds[] = {"caw"};
                };
            };
        };
    };

    // How many crows a terrain has, by its worldName: amount is multiplied with the setting "Amount", pairs is the share of
    // pairs among its flocks. A terrain without a class is estimated from its trees
    class Terrains {
        class Default {
            amount = -1;
            pairs = 0.5;
        };

        class Enoch: Default { amount = 1; };
        class gm_weferlingen_summer: Enoch {};
        class gm_weferlingen_winter: Enoch {};
        class stozec: Enoch {};
        class SPE_Normandy: Enoch {};
        class chernarus: Enoch {};
        class chernarus_summer: Enoch {};
        class chernarus_winter: Enoch {};

        class Altis: Default { amount = 0.6; };
        class Stratis: Altis {};
        class Malden: Altis {};

        class Tanoa: Default { amount = 0.2; };
        class Cam_Lao_Nam: Tanoa {};
        class vn_khe_sanh: Tanoa {};

        class SefrouRamal: Default { amount = 0; };
        class takistan: SefrouRamal {};
        class zargabad: SefrouRamal {};
        class lythium: SefrouRamal {};
        class VR: SefrouRamal {};
    };
};
