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

    // Fright. Every cause has points. A flock adds them up, and so does the place where it happened, in cells of cellSize metres.
    // The value halves every halfLife seconds, times the setting "Quiet time". The fright of a place is the highest of its cell and
    // the eight around it, and the fright of a flock the larger of its own and that of the place where it sits
    halfLife = 300;
    cellSize = 200;
    // Below this a place is calm: a flock that fled comes back, and a new flock can be picked there
    calm = 1;
    // Seconds a flock stays uneasy after it has landed, or after a noise just outside its distance: up to this many times
    // the distance of the cause. Uneasy, it stays and calls more
    uneasyTime = 90;
    uneasyShare = 1.5;
    // Seconds between the call of the sentinel and the take-off
    sentinelTime = 0.6;
    // A flock that takes off can't be disturbed again for this many seconds, so one burst is one flight
    reactionTime = 3;

    // What frightens the birds: up to which distance in metres, and with how many points. The setting "Sensitivity" multiplies
    // both. place = 1: the place remembers it too, so that no flock comes back while a fight goes on
    class Causes {
        class shot {
            distance = 200;
            points = 2;
            // from here on a shot is far away and has fewer points
            farDistance = 100;
            farPoints = 1;
            place = 1;
        };
        class suppressed {
            distance = 50;
            points = 1;
            place = 1;
        };
        class explosion {
            distance = 400;
            points = 4;
            place = 1;
        };
        // a bullet that passes or hits this close to the birds, up to range metres from the muzzle
        class bullet {
            distance = 20;
            points = 4;
            range = 300;
            place = 1;
        };
        class lightning: explosion {};
        class debris: explosion {};
        // a land vehicle or a boat with its engine on, and an aircraft below height metres above the ground
        class vehicle {
            distance = 30;
            points = 1;
            place = 0;
        };
        class aircraft: vehicle {
            distance = 150;
            height = 100;
        };
        // the earthquake of the Zeus module of ZEN: every flock within this distance of a player who feels it, once per quake.
        // The points are for its four strengths, so a weak one only lifts the flocks and a strong one sends them to their retreats
        class earthquake {
            distance = 700;
            strengthPoints[] = {1, 2, 4, 8};
            place = 0;
        };
        // a flock nearby took off: with this chance, and after a delay in seconds. It doesn't spread further
        class contagion {
            distance = 150;
            points = 1;
            place = 0;
            chance = 0.7;
            delayMin = 1;
            delayMax = 4;
        };
    };

    // A flock gets used to what never harmed it. After this many times it doesn't notice the cause any more, and each time
    // before that a little less. "farshot" is a shot beyond farDistance. A cause without an entry always frightens
    class Habits {
        vehicle = 3;
        aircraft = 3;
        farshot = 5;
    };
    // These end it at once: the flock is as easily frightened as on the first day. "bullet" is a shot whose bullet passes close
    alarms[] = {"bullet", "explosion", "lightning", "debris", "earthquake"};

    // Crows that circle over a place or over a unit, see storm_fx_avifauna_fnc_addCircle. Birds of a circle, metres above its
    // centre and seconds it lasts: picked by chance between these where the call names none. The birds come in from
    // arriveDistance away, arriveHeight above the ground. Over an object the circle follows when the object is more than
    // moveDistance from its centre, but not more often than every moveTime seconds
    class Circle {
        countMin = 6;
        countMax = 12;
        heightMin = 25;
        heightMax = 45;
        timeMin = 600;
        timeMax = 1200;
        arriveDistance = 1200;
        arriveHeight = 90;
        moveDistance = 15;
        moveTime = 10;
    };
    // Crows over the fallen (setting "Crows over the fallen"), see storm_fx_avifauna_fnc_updateFallen: this many dead within
    // radius metres of each other, every one dead for quietTime seconds and no noise near them for as long, by day. At most
    // circlesMax such circles at once, none within placeDistance of a place that had one, and the server looks every tick
    // seconds
    class Fallen {
        count = 3;
        radius = 30;
        quietTime = 300;
        circlesMax = 2;
        placeDistance = 150;
        tick = 30;
    };
    // Crows over players who are down (setting "Crows mark players"), see storm_fx_avifauna_fnc_updateMarks: after this many
    // seconds
    class Mark {
        delay = 60;
    };

    // Share of the new flocks that aren't in their plant yet, but fly in from far away. By day only
    arriveShare = 0.3;

    // How much the flocks call: the half hour after sunrise, in full rain, and on a terrain without crows with "on every terrain"
    dawnTime = 0.5;
    dawnRate = 1.6;
    rainRate = 0.4;
    everywhereAmount = 0.3;

    class Species {
        class Crow {
            // CfgNonAIVehicles class of one bird
            vehicle = QGVAR(Crow);
            // The birds of a flock that flies, see storm_fx_avifauna_fnc_showFlight. Metres up to which a player sees them: on
            // a screen of 1080 lines a crow is a dot of about 3 pixels at 400 m and of 1 to 2 at 800 m. Seconds between two
            // birds that take off. Metres that a bird is beside the path of its flock, at least and at most. And how much
            // faster than the flock a bird that is behind catches up
            drawDistance = 800;
            lag = 0.25;
            spreadMin = 1;
            spreadMax = 4;
            chase = 1.6;
            // playSound3D: volume of a call, and metres up to which it is heard
            volume = 2;
            distance = 350;
            // The bird that warns before a flock takes off, and the wings of a large flock: times the volume, and the metres
            // up to which the wings are heard
            volumeSentinel = 1.3;
            volumeWings = 1.2;
            distanceWings = 180;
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

            // What a flock does by its fright. Below level2 it is startled: up, some seconds over the area, and back into its
            // plant. From level2 on it lands nearby, from level3 on it flies to a retreat, and from level4 on it leaves the area
            level2 = 2;
            level3 = 4;
            level4 = 20;
            // 0: counts for the setting "Flocks in the air at most"
            alwaysFlies = 0;
            // seconds in the air when startled
            startleMin = 20;
            startleMax = 60;
            // metres to the plant nearby and to the retreat
            nearbyMin = 100;
            nearbyMax = 400;
            retreatMin = 600;
            retreatMax = 1500;
            // metres it flies before it is gone, and from how far away it comes back
            leaveDistance = 3000;
            arriveDistance = 1500;
            // seconds after which a calm flock moves to another plant nearby, which is its home from then on. By day only, and
            // only while a player is near. 0: it stays in its plant
            moveMin = 420;
            moveMax = 1500;
            // metres per second in still air, and metres above the ground between two plants
            speed = 11;
            flightMin = 25;
            flightMax = 60;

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
            // two birds cost next to nothing: they fly even when the limit of flocks in the air is reached
            alwaysFlies = 1;
            // a pair holds on to its tree: it only goes to a retreat when it is very afraid, and it doesn't move by itself
            level3 = 8;
            moveMin = 0;
            moveMax = 0;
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
