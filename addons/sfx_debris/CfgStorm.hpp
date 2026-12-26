#include "\zrn\storm\addons\core\script_entries.hpp"

// Models and sounds are from the base game: a3\rocks_f, a3\structures_f and a3\sounds_f. Only the hailstone and its sounds are our own
// No model with a roadway LOD: setPhysicsCollisionFlag doesn't turn it off, so it could lift a unit. The autotest checks this
#define ROCK(var1) QUOTE(a3\rocks_f\var1.p3d)
#define THING(var1) QUOTE(a3\structures_f\var1.p3d)
#define HIT_SOUND(var1) QUOTE(a3\sounds_f\weapons\hits\var1.wss)

#define SOUNDS_ROCK {HIT_SOUND(hard_ground_1), HIT_SOUND(hard_ground_4), HIT_SOUND(hard_ground_6), HIT_SOUND(hard_ground_7), HIT_SOUND(concrete_4), HIT_SOUND(concrete_6)}
#define SOUNDS_WOOD {HIT_SOUND(wood_2), HIT_SOUND(wood_3), HIT_SOUND(wood_6), HIT_SOUND(wood_8)}
#define SOUNDS_METAL {HIT_SOUND(metal_plate_1), HIT_SOUND(metal_plate_3), HIT_SOUND(metal_plate_5)}
#define SOUNDS_PLASTIC {HIT_SOUND(plastic_4), HIT_SOUND(plastic_5), HIT_SOUND(plastic_6)}
#define HAIL_SOUND(var1) QPATHTOF(data\var1.ogg)
#define SOUNDS_ICE {HAIL_SOUND(hail_hit_1), HAIL_SOUND(hail_hit_2), HAIL_SOUND(hail_hit_3), HAIL_SOUND(hail_hit_4), HAIL_SOUND(hail_hit_5), HAIL_SOUND(hail_hit_6), HAIL_SOUND(hail_hit_7), HAIL_SOUND(hail_hit_8)}

class CfgStorm_Effects {
    // objects that fall from the sky or fly with the wind. The server decides time and place, so everyone sees the same impact.
    // No slot: a storm can have many harmless ones and a few dangerous ones
    class debris {
        runOn = "server";
        onApply  = QFUNC(apply);
        onUpdate = QFUNC(update);
        onRemove = QFUNC(remove);

        class entries {
            // models with their sounds, a list of lists
            class objects {
                type = "array";
                elementType = "any";
                fixed = 1;
            };
            // CfgCloudlets classes
            class trail {
                type = "array";
                elementType = "string";
                fixed = 1;
            };
            class dust: trail {};

            ENTRY_NUMBER(intervalMin,1,3600,1,"s");
            ENTRY_NUMBER(intervalMax,1,3600,1,"s");
            ENTRY_NUMBER(intensityStart,0,0.95,0.05,"");
            ENTRY_NUMBER(number,1,20,1,"");
            ENTRY_NUMBER(distanceMin,0,1500,5,"m");
            ENTRY_NUMBER(distanceMax,0,1500,5,"m");
            class direction {
                type = "enum";
                values[] = {"ABOVE", "WIND"};
                ENTRY_TEXTS(direction);
            };
            ENTRY_NUMBER(height,1,500,1,"m");
            ENTRY_NUMBER(flightDistance,1,500,5,"m");
            ENTRY_NUMBER(speed,1,200,1,"m/s");
            ENTRY_NUMBER(spin,0,1080,10,"°/s");
            ENTRY_ARRAY(size,2,0,5,0.05);
            ENTRY_NUMBER(glow,0,2,0.05,"");
            ENTRY_NUMBER(lifeTime,1,120,1,"s");
            ENTRY_NUMBER(burnTime,0,120,1,"s");
            ENTRY_NUMBER(mark,0,3600,10,"s");
            ENTRY_BOOL(crater);
            ENTRY_NUMBER(damage,0,10,0.01,"");
            ENTRY_NUMBER(damageVehicle,0,10,0.05,"");
            ENTRY_NUMBER(damageRadius,0,50,0.5,"m");
        };
    };
};

class CfgStorm_EffectPresets {
    class GVAR(base) {
        scope = 0;
        effect = "debris";

        // {model, {sounds of the impact}}. Every object is one of these
        objects[] = {};

        // average seconds between two showers at intensity 1 and near 0, for every group of players. At least 1.
        // The number of showers is proportional to the intensity in between
        intervalMin = 8;
        intervalMax = 60;

        // Nothing falls below this intensity of the storm. The values above and below count from here to full intensity
        intensityStart = 0;

        // most objects in one shower at intensity 1. Near 0 it is always one
        number = 2;

        // metres from a player. No object comes closer to any player than distanceMin, also not on its way
        distanceMin = 15;
        distanceMax = 150;

        // "ABOVE": falls from the sky, "WIND": flies with the wind in a flat arc
        direction = "ABOVE";
        height = 150;               // metres above the ground at the start
        flightDistance = 60;        // metres to the impact, only for "WIND"
        speed = 45;                 // m/s
        spin = 180;                 // most degrees per second

        // metres of the longest side, smallest and largest. {0, 0} for the size of the model
        size[] = {0, 0};

        // CfgCloudlets classes: during the flight, and for a moment at the impact
        trail[] = {};
        dust[] = {QGVAR(Dust)};
        glow = 0;                   // brightness of an orange light, 0 for none

        // seconds on the ground
        lifeTime = 12;
        // seconds on the ground until the trail and the light go out, less in the rain. Not longer than lifeTime
        burnTime = 6;

        // seconds that a burnt spot stays on the ground, or a crater with crater = 1. 0 for none
        mark = 0;
        crater = 0;

        // Damage right at the impact, going down to 0 at damageRadius metres. 1 or more kills a unit or destroys a vehicle.
        // With 0 for both, an impact harms nothing at all
        damage = 0;
        damageVehicle = 0;
        damageRadius = 3;
    };

    // glowing rocks from a volcano, about as large as a football
    class GVAR(Rocks): GVAR(base) {
        scope = 2;

        objects[] = {
            {ROCK(Stone_small_F), SOUNDS_ROCK},
            {ROCK(Stone_medium_F), SOUNDS_ROCK},
            {ROCK(StoneSharp_small), SOUNDS_ROCK},
            {ROCK(StoneSharp_medium), SOUNDS_ROCK}
        };

        intervalMin = 6;
        intervalMax = 60;
        number = 3;
        distanceMin = 20;
        distanceMax = 200;

        // not below SMALL_SIZE, or they can only be seen close by
        size[] = {0.2, 0.35};
        trail[] = {QGVAR(TrailFire), QGVAR(TrailSmoke)};
        dust[] = {QGVAR(Dust_Small), QGVAR(Sparks)};
        glow = 0.2;

        lifeTime = 50;              // up to 20 lie on the ground at once
        burnTime = 40;
        mark = 180;
    };

    // now and then a large one that leaves a crater
    class GVAR(Rocks_Large): GVAR(Rocks) {
        intervalMin = 60;
        intervalMax = 600;
        number = 1;
        distanceMin = 30;

        size[] = {0.6, 0.9};
        trail[] = {QGVAR(TrailFire_Large), QGVAR(TrailSmoke_Large)};
        dust[] = {QGVAR(Dust), QGVAR(Sparks)};
        glow = 0.4;

        mark = 600;
        crater = 1;
    };

    class GVAR(Rocks_Dangerous): GVAR(Rocks) {
        distanceMin = 0;
        damage = 1.5;               // deadly within a metre
        damageVehicle = 0.4;        // breaks parts, but never destroys a vehicle that was intact
    };

    // loose things in a strong wind
    class GVAR(Debris): GVAR(base) {
        scope = 2;

        objects[] = {
            {THING(Civ\Constructions\Pallet_vertical_F), SOUNDS_WOOD},
            {THING(Civ\Market\CratesShabby_F), SOUNDS_WOOD},
            {THING(Furniture\ChairWood_F), SOUNDS_WOOD},
            {THING(Furniture\ChairPlastic_F), SOUNDS_PLASTIC},
            {THING(Civ\Market\Basket_F), SOUNDS_PLASTIC},
            {THING(Items\Vessels\CanisterFuel_F), SOUNDS_METAL},
            {THING(Items\Vessels\Bucket_F), SOUNDS_METAL}
        };

        distanceMax = 120;
        direction = "WIND";
        height = 8;
        speed = 20;
        spin = 360;
    };

    class GVAR(Debris_Dangerous): GVAR(Debris) {
        distanceMin = 0;
        damage = 0.7;               // injures, but doesn't kill anyone who was healthy
        damageVehicle = 0.15;
    };

    // Hailstones as large as a tennis ball, only when a hailstorm is at its worst. On top of the small ones of fx_particle.
    // In the open, one of them hits a player every 7 seconds at full intensity: bruises first, and after two minutes it gets deadly
    class GVAR(Hailstones): GVAR(base) {
        scope = 2;

        objects[] = { {QPATHTOF(data\hailstone.p3d), SOUNDS_ICE} };

        intervalMin = 1;
        intervalMax = 5;
        intensityStart = 0.8;
        number = 4;
        distanceMin = 0;
        distanceMax = 15;

        height = 60;
        speed = 32;
        spin = 720;
        size[] = {0.05, 0.1};
        dust[] = {QGVAR(Ice)};
        lifeTime = 3;           // so many come down that they would push each other out of the limit

        damage = 0.12;
        damageRadius = 0.5;
    };
};
