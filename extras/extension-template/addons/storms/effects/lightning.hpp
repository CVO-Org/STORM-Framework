// Lightning strikes near the players.
class storm_sfx_lightning_base;

class mytag_lightning_Dry: storm_sfx_lightning_base {
    scope = 2;

    intervalMin = 40;       // average seconds between two strikes in the full storm
    intervalMax = 300;      // and in a very weak one
    distanceMin = 80;       // metres from the players
    distanceMax = 800;
    attraction = 50;        // the tallest object within so many metres gets hit. 0: none
    fire = 60;              // seconds that grass or a tree burns after a strike. It harms nobody. 0: no fire

    // Damage. With 0 for both, a strike is harmless
    damage = 0;             // for people, 1 kills
    damageVehicle = 0;      // for vehicles, 1 destroys
    damageRadius = 10;      // metres
};
