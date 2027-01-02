#include "\zrn\storm\addons\core\script_entries.hpp"

// Models and sounds are from the base game: a3\structures_f and a3\sounds_f. The rocks, the wreckage, the hailstone and its sounds are our own
// No model with a roadway LOD: setPhysicsCollisionFlag doesn't turn it off, so it could lift a unit. The autotest checks this
#define ROCK(var1) QPATHTOF(data\var1.p3d)
#define WRECK(var1) QPATHTOF(data\var1.p3d)
#define THING(var1) QUOTE(a3\structures_f\var1.p3d)
#define HIT_SOUND(var1) QUOTE(a3\sounds_f\weapons\hits\var1.wss)
#define EXPLOSION(var1) QUOTE(a3\sounds_f\weapons\explosion\var1.wss)

#define SOUNDS_ROCK {HIT_SOUND(hard_ground_1), HIT_SOUND(hard_ground_4), HIT_SOUND(hard_ground_6), HIT_SOUND(hard_ground_7), HIT_SOUND(concrete_4), HIT_SOUND(concrete_6)}
#define SOUNDS_EXPLOSION {EXPLOSION(expl_big_1), EXPLOSION(expl_big_2), EXPLOSION(expl_big_3), EXPLOSION(explosion_satchel1), EXPLOSION(explosion_satchel2), EXPLOSION(explosion_satchel3)}
#define SOUNDS_WOOD {HIT_SOUND(wood_2), HIT_SOUND(wood_3), HIT_SOUND(wood_6), HIT_SOUND(wood_8)}
#define SOUNDS_METAL {HIT_SOUND(metal_plate_1), HIT_SOUND(metal_plate_3), HIT_SOUND(metal_plate_5)}
#define SOUNDS_CRASH {EXPLOSION(explosion_satchel1), EXPLOSION(explosion_satchel2), EXPLOSION(explosion_satchel3)}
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
        property = "debris";
        stackable = 1;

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
            class begin: trail {};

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
            ENTRY_ARRAY(tilt,2,0,85,1);
            ENTRY_NUMBER(spread,0,180,5,"°");
            ENTRY_NUMBER(height,1,1000,1,"m");
            ENTRY_NUMBER(flightDistance,1,500,5,"m");
            ENTRY_NUMBER(speed,1,400,1,"m/s");
            ENTRY_NUMBER(drag,0,1,0.01,"1/s");
            ENTRY_NUMBER(spin,0,1080,10,"°/s");
            ENTRY_ARRAY(size,2,0,20,0.05);
            ENTRY_NUMBER(glow,0,20,0.05,"");
            ENTRY_NUMBER(flash,0,300,5,"");
            ENTRY_NUMBER(shake,0,20,1,"");
            ENTRY_NUMBER(hearingDistance,10,5000,10,"m");
            ENTRY_NUMBER(lifeTime,1,3600,1,"s");
            ENTRY_NUMBER(burnTime,0,120,1,"s");
            ENTRY_NUMBER(mark,0,3600,10,"s");
            ENTRY_BOOL(crater);
            ENTRY_NUMBER(damage,0,10,0.01,"");
            ENTRY_NUMBER(damageVehicle,0,10,0.05,"");
            ENTRY_NUMBER(damageBuilding,0,10,0.05,"");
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
        tilt[] = {0, 25};           // smallest and largest angle from the vertical in degrees, at the start, only for "ABOVE"
        spread = 180;               // 0: all of a storm fly side by side. Up to 180: most degrees from their common
                                    // direction, at 180 each has its own angle and speed too. Only for "ABOVE"
        height = 150;               // metres above the ground at the start
        flightDistance = 60;        // metres to the impact, only for "WIND"
        speed = 45;                 // m/s
        // Only for "ABOVE": how much the air slows it down. 0 for a straight line at the same speed. Otherwise it gets closer to a
        // free fall with 9.81 / drag m/s, so the way bends down
        drag = 0;
        spin = 180;                 // most degrees per second

        // metres of the longest side, smallest and largest. {0, 0} for the size of the model
        size[] = {0, 0};

        // CfgCloudlets classes: during the flight, and for a moment at the impact and at the start in the sky
        trail[] = {};
        begin[] = {};
        dust[] = {QGVAR(Dust)};
        glow = 0;                   // brightness of an orange light, 0 for none
        flash = 0;                  // brightness of a flash at the impact, 0 for none
        shake = 0;                  // how much the ground shakes at the impact. It can be felt for 100 m times this value

        // metres in which the impact can be heard. The sound needs its time to get there
        hearingDistance = 250;

        // seconds on the ground
        lifeTime = 12;
        // seconds on the ground until the trail and the light go out, less in the rain. Not longer than lifeTime
        burnTime = 6;

        // seconds that a burnt spot stays on the ground, or a crater with crater = 1. 0 for none
        mark = 0;
        crater = 0;

        // Damage right at the impact, going down to 0 at damageRadius metres. 1 or more kills a unit or destroys a vehicle.
        // With 0 for all, an impact harms nothing at all
        damage = 0;
        damageVehicle = 0;
        damageBuilding = 0;         // from 1 on it collapses, and its roof doesn't protect anyone inside
        damageRadius = 3;
    };

    // glowing rocks from a volcano, about as large as a football
    class GVAR(Rocks): GVAR(base) {
        scope = 2;

        objects[] = {
            {ROCK(rock_1), SOUNDS_ROCK},
            {ROCK(rock_2), SOUNDS_ROCK},
            {ROCK(rock_3), SOUNDS_ROCK},
            {ROCK(rock_4), SOUNDS_ROCK}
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

        size[] = {0.5, 1};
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

    // Rocks from space: fast and flat, all from about the same direction, with a long trail of fire. They burst with a flash and a bang and leave a crater
    class GVAR(Meteors): GVAR(base) {
        scope = 2;

        objects[] = {
            {ROCK(rock_1), SOUNDS_EXPLOSION},
            {ROCK(rock_2), SOUNDS_EXPLOSION},
            {ROCK(rock_3), SOUNDS_EXPLOSION},
            {ROCK(rock_4), SOUNDS_EXPLOSION}
        };

        intervalMin = 4;
        intervalMax = 60;
        number = 2;
        distanceMin = 60;
        distanceMax = 800;

        // very fast and flat, then the air slows them down: they hit the ground with about 100 m/s, at 35 to 60 degrees
        tilt[] = {70, 78};
        spread = 0;
        height = 500;               // about 8 seconds in the air
        speed = 250;
        drag = 0.15;
        spin = 360;

        size[] = {1, 1.6};
        trail[] = {QGVAR(TrailFire_Meteor), QGVAR(TrailSmoke_Meteor)};
        dust[] = {QGVAR(Fireball), QGVAR(Dust_Meteor), QGVAR(Sparks_Meteor)};
        glow = 10;
        flash = 60;
        shake = 2;
        hearingDistance = 1500;

        lifeTime = 1;               // nothing is left of it but the crater
        burnTime = 0;
        mark = 600;
        crater = 1;
    };

    // Close to the players. In the open, one comes down within 15 m of a player every 2 to 3 minutes at full
    // intensity, and within the deadly 5 m every 7 to 8 minutes
    class GVAR(Meteors_Dangerous): GVAR(Meteors) {
        intervalMin = 15;
        intervalMax = 150;
        number = 1;
        distanceMin = 0;
        distanceMax = 150;

        damage = 1.5;
        damageVehicle = 1.5;
        damageRadius = 15;
    };

    // They break through dark clouds, many at once. Larger flames and dark smoke
    class GVAR(Armageddon): GVAR(Meteors) {
        intervalMin = 2;
        intervalMax = 40;
        number = 4;
        distanceMin = 80;
        distanceMax = 1000;

        tilt[] = {55, 68};
        height = 900;               // about 9 seconds in the air
        speed = 300;
        drag = 0.1;

        size[] = {1.2, 2};
        begin[] = {QGVAR(CloudGlow), QGVAR(CloudTear)};
        trail[] = {QGVAR(TrailFire_Armageddon), QGVAR(TrailSmoke_Armageddon)};
        dust[] = {QGVAR(Fireball_Armageddon), QGVAR(Smoke_Armageddon), QGVAR(Sparks_Meteor)};
        flash = 50;
        shake = 4;
        hearingDistance = 2500;
    };

    class GVAR(Armageddon_Large): GVAR(Armageddon) {
        intervalMin = 25;
        intervalMax = 300;
        number = 1;
        distanceMin = 200;

        size[] = {2.5, 3.5};
        begin[] = {QGVAR(CloudGlow_Large), QGVAR(CloudTear_Large)};
        trail[] = {QGVAR(TrailFire_Armageddon_Large), QGVAR(TrailSmoke_Meteor_Large)};
        dust[] = {QGVAR(Fireball_Armageddon_Large), QGVAR(Smoke_Armageddon_Large), QGVAR(Sparks_Meteor)};
        glow = 20;
        flash = 120;
        shake = 10;
        hearingDistance = 5000;

        lifeTime = 60;
        burnTime = 20;
    };

    // Close to the players, like Meteors_Dangerous but more often
    class GVAR(Armageddon_Dangerous): GVAR(Armageddon) {
        intervalMin = 10;
        intervalMax = 150;
        number = 1;
        distanceMin = 0;
        distanceMax = 150;

        damage = 1.5;
        damageVehicle = 1.5;
        damageRadius = 15;
    };

    // Now and then a building collapses
    class GVAR(Armageddon_Large_Dangerous): GVAR(Armageddon_Large) {
        intervalMin = 60;
        intervalMax = 900;
        distanceMin = 0;
        distanceMax = 400;

        damage = 3;
        damageVehicle = 3;
        damageBuilding = 1.3;
        damageRadius = 40;
    };

    // A single one for the Zeus modules and scripts, see storm_fx_debris_fnc_meteor. No storm uses it
    class GVAR(Meteor_Large): GVAR(Meteors) {
        number = 1;
        distanceMin = 100;

        size[] = {2.2, 2.8};
        trail[] = {QGVAR(TrailFire_Meteor_Large), QGVAR(TrailSmoke_Meteor_Large)};
        dust[] = {QGVAR(Fireball_Large), QGVAR(Dust_Meteor_Large), QGVAR(Sparks_Meteor)};
        glow = 20;
        flash = 200;
        shake = 8;
        hearingDistance = 4000;

        lifeTime = 600;             // it stays in its crater
        burnTime = 40;
    };

    class GVAR(Meteor_Large_Dangerous): GVAR(Meteor_Large) {
        distanceMin = 0;
        damage = 3;                 // deadly within 27 m
        damageVehicle = 3;
        damageBuilding = 1.3;       // collapses within 9 m
        damageRadius = 40;
    };

    // Burning wreckage of a station or a rocket. In a storm single parts come down, for a whole one that breaks up in the sky see
    // storm_fx_debris_fnc_spaceDebris. Other than a meteor, it doesn't burst: it stays there and burns for a while
    class GVAR(SpaceDebris): GVAR(base) {
        scope = 2;

        objects[] = {
            {WRECK(wreck_1), SOUNDS_CRASH},
            {WRECK(wreck_2), SOUNDS_CRASH},
            {WRECK(wreck_3), SOUNDS_CRASH},
            {WRECK(wreck_4), SOUNDS_CRASH},
            {WRECK(wreck_5), SOUNDS_CRASH}
        };

        intervalMin = 20;
        intervalMax = 200;
        number = 2;
        distanceMin = 60;
        distanceMax = 600;

        // fast and flat, then the air slows it down: it hits the ground with about 85 m/s
        tilt[] = {74, 80};
        spread = 0;
        height = 600;               // about 10 seconds in the air
        speed = 230;
        drag = 0.14;
        spin = 270;

        size[] = {1.2, 2.4};
        trail[] = {QGVAR(TrailFire_Wreck), QGVAR(TrailSmoke_Wreck)};
        dust[] = {QGVAR(Fireball), QGVAR(Dust_Meteor), QGVAR(Sparks_Meteor)};
        glow = 4;
        flash = 15;
        shake = 1;
        hearingDistance = 1500;

        lifeTime = 240;             // in a storm about 25 lie there at once, with the large ones 35
        burnTime = 90;
        mark = 600;
    };

    class GVAR(SpaceDebris_Large): GVAR(SpaceDebris) {
        objects[] = {
            {WRECK(wreck_2), SOUNDS_EXPLOSION},
            {WRECK(wreck_4), SOUNDS_EXPLOSION},
            {WRECK(wreck_6), SOUNDS_EXPLOSION},
            {WRECK(wreck_6), SOUNDS_EXPLOSION}
        };

        intervalMin = 90;
        intervalMax = 900;
        number = 1;
        distanceMin = 100;

        drag = 0.1;
        spin = 120;

        size[] = {3.2, 4.8};
        trail[] = {QGVAR(TrailFire_Wreck_Large), QGVAR(TrailSmoke_Wreck_Large)};
        dust[] = {QGVAR(Fireball_Large), QGVAR(Dust_Meteor_Large), QGVAR(Sparks_Meteor)};
        glow = 10;
        flash = 80;
        shake = 6;
        hearingDistance = 4000;

        lifeTime = 900;
        burnTime = 120;
        crater = 1;
        mark = 900;
    };

    class GVAR(SpaceDebris_Dangerous): GVAR(SpaceDebris) {
        distanceMin = 0;
        damage = 1.5;
        damageVehicle = 1.2;
        damageRadius = 8;
    };

    class GVAR(SpaceDebris_Large_Dangerous): GVAR(SpaceDebris_Large) {
        distanceMin = 0;
        damage = 2;                 // deadly within 12 m
        damageVehicle = 2;
        damageBuilding = 1.3;       // collapses within 6 m
        damageRadius = 25;
    };

    // The whole station or rocket before it breaks up, and small parts that never reach the ground. Only for the event
    class GVAR(SpaceDebris_Whole): GVAR(SpaceDebris_Large) {
        scope = 0;
        objects[] = {
            {WRECK(wreck_station), SOUNDS_EXPLOSION},
            {WRECK(wreck_rocket), SOUNDS_EXPLOSION}
        };
        spin = 25;
        size[] = {17, 20};
        trail[] = {QGVAR(TrailFire_Whole), QGVAR(TrailSmoke_Wreck_Large)};
        dust[] = {QGVAR(BreakUp), QGVAR(BreakUp_Sparks), QGVAR(BreakUp_Smoke)};
        glow = 20;
        flash = 300;
        shake = 0;
        hearingDistance = 5000;
        mark = 0;
        crater = 0;
    };
    class GVAR(SpaceDebris_Burning): GVAR(SpaceDebris) {
        scope = 0;
        objects[] = { {WRECK(wreck_1), {}}, {WRECK(wreck_3), {}} };
        size[] = {0.6, 1};
        trail[] = {QGVAR(TrailFire_Burning)};
        dust[] = {};
        glow = 0;
        flash = 0;
        shake = 0;
        mark = 0;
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

    // Hailstones as large as a tennis ball, only when a hailstorm is at its worst. On top of the small ones of core_particle.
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
        hearingDistance = 60;
        lifeTime = 3;           // so many come down that they would push each other out of the limit

        damage = 0.12;
        damageRadius = 0.5;
    };
};
