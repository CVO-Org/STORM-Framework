// Models and sounds are all from the base game: a3\rocks_f, a3\structures_f and a3\sounds_f
// No model with a roadway LOD: setPhysicsCollisionFlag doesn't turn it off, so it could lift a unit. The autotest checks this
#define ROCK(var1) QUOTE(a3\rocks_f\var1.p3d)
#define THING(var1) QUOTE(a3\structures_f\var1.p3d)
#define HIT_SOUND(var1) QUOTE(a3\sounds_f\weapons\hits\var1.wss)

#define SOUNDS_ROCK {HIT_SOUND(hard_ground_1), HIT_SOUND(hard_ground_4), HIT_SOUND(hard_ground_6), HIT_SOUND(hard_ground_7), HIT_SOUND(concrete_4), HIT_SOUND(concrete_6)}
#define SOUNDS_WOOD {HIT_SOUND(wood_2), HIT_SOUND(wood_3), HIT_SOUND(wood_6), HIT_SOUND(wood_8)}
#define SOUNDS_METAL {HIT_SOUND(metal_plate_1), HIT_SOUND(metal_plate_3), HIT_SOUND(metal_plate_5)}
#define SOUNDS_PLASTIC {HIT_SOUND(plastic_4), HIT_SOUND(plastic_5), HIT_SOUND(plastic_6)}

class CfgStorm_Effects {
    // objects that fall from the sky or fly with the wind. The server decides time and place, so everyone sees the same impact.
    // No slot: a storm can have many harmless ones and a few dangerous ones
    class debris {
        runOn = "server";
        onApply  = QFUNC(apply);
        onUpdate = QFUNC(update);
        onRemove = QFUNC(remove);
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

        // metres of the longest side, smallest and largest. {} for the size of the model
        size[] = {};

        // CfgCloudlets classes: during the flight, and for a moment at the impact
        trail[] = {};
        dust[] = {QGVAR(Dust)};
        glow = 0;                   // brightness of an orange light, 0 for none

        // seconds on the ground
        lifeTime = 12;

        // Damage right at the impact, going down to 0 at damageRadius metres. 1 or more kills a unit or destroys a vehicle.
        // With 0 for both, an impact harms nothing at all
        damage = 0;
        damageVehicle = 0;
        damageRadius = 3;
    };

    // glowing rocks from a volcano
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

        size[] = {0.3, 0.9};
        trail[] = {QGVAR(TrailFire), QGVAR(TrailSmoke)};
        dust[] = {QGVAR(Dust), QGVAR(Sparks)};
        glow = 0.4;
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
};
