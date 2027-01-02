    // Everything that falls or flies, as it is seen from the inside of a building. Included at the end of CfgCloudlets.
    // Particles go through roofs and walls. While the player is inside, the sources stand at places outside where the way is free,
    // see storm_core_particle_fnc_findPlaceOutside. So all particles of a source have to start close together, and LIFE is
    // the time in which they reach the ground or leave the surroundings: the way is checked for that long.

    #define INSIDE_CLASS(NAME,LIFE) \
    class GVAR(DOUBLES(NAME,Inside)): GVAR(NAME) { \
        lifeTime = LIFE; \
        lifeTimeVar = 0; \
        position[] = {0, 0, 0}; \
        positionVar[] = {1.5, 1.5, 1.5}; \
        moveVelocityVar[] = {0.3, 0.3, 0.3}; \
        circleRadius = 0; \
        circleVelocity[] = {0, 0, 0}; \
    }

    INSIDE_CLASS(Snow,4);
    INSIDE_CLASS(Ash,5);
    INSIDE_CLASS(Hail,1.4);
    INSIDE_CLASS(Hail_Large,1.8);
    INSIDE_CLASS(Embers,3);
    INSIDE_CLASS(Ash_Glowing,3);
    INSIDE_CLASS(Sparks,3);
    INSIDE_CLASS(Sparks_Soft,3);
    INSIDE_CLASS(Branches,2);
    INSIDE_CLASS(Leaves,2);
    INSIDE_CLASS(Leaves_Dry,2);
    INSIDE_CLASS(Twigs,2);
    INSIDE_CLASS(SandGrains,1.5);

    // these stay where they are, only the place has to be outside
    class GVAR(RainSplash_Inside): GVAR(RainSplash) {
        positionVar[] = {2, 0, 2};
    };
    class GVAR(IceCrystals_Inside): GVAR(IceCrystals) {
        lifeTime = 4;
        lifeTimeVar = 1;
        positionVar[] = {2, 1.5, 2};
    };
