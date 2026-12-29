    // Included at the end of CfgCloudlets: sand that can be seen moving, for Sandstorm_Drift.
    // GVAR(Dust) is spread over 35 to 100 m, and in the fog of a storm nothing is visible at that distance. These stay close to
    // the player, so a few hundred of each are enough. All vectors are {x, up, y}.
    // Lamps light up a particle as a whole, but not the fog. So the classes for the night are smaller, darker and fainter.

    class GVAR(Sand_base): GVAR(base) {
        // Picture 8 of this row is soft and has no shape of its own, picture 13 is a torn patch of dust.
        // animationSpeed jumps to the last one of particleFSFrameCount
        particleShape = "\A3\data_f\ParticleEffects\Universal\Universal";
        particleType = "Billboard";
        particleFSNtieth = 16;
        particleFSIndex = 12;
        particleFSFrameCount = 8;
        particleFSLoop = 0;
        animationSpeed[] = {1000};

        position[] = {0, 0, 0};
        moveVelocity[] = {0, 0, 0};
        circleRadius = 0;
        circleVelocity[] = {0, 0, 0};
        angleVar = 360;
        rotationVelocity = 1;
        rotationVelocityVar = 20;

        // they start at rest, then the wind takes them along
        weight = 1.28;
        volume = 1;
        rubbing = 0.5;
        destroyOnWaterSurface = 1;
    };

    // Haze: even and without visible shapes. Gives depth, and a cone of light at lamps
    class GVAR(SandHaze): GVAR(Sand_base) {
        lifeTime = 6;
        lifeTimeVar = 2;
        position[] = {0, 2.5, 0};
        positionVar[] = {30, 2.5, 30};
        moveVelocityVar[] = {1, 0.4, 1};
        size[] = {4, 6, 8, 9};
        sizeVar = 1;
        color[] = {{0.6, 0.5, 0.38, 0}, {0.6, 0.5, 0.38, 0.1}, {0.6, 0.5, 0.38, 0.1}, {0.6, 0.5, 0.38, 0}};
    };

    class GVAR(SandHaze_Night): GVAR(SandHaze) {
        lifeTime = 5;
        lifeTimeVar = 1;
        positionVar[] = {25, 2.5, 25};
        size[] = {2, 3, 4};
        sizeVar = 0.5;
        color[] = {{0.22, 0.18, 0.14, 0}, {0.22, 0.18, 0.14, 0.07}, {0.22, 0.18, 0.14, 0.07}, {0.22, 0.18, 0.14, 0}};
    };

    // Bands: the source stands still for a moment, and the wind draws them out over the ground.
    // Invisible at the start, or every band would have a blob at its beginning
    class GVAR(SandBands): GVAR(Sand_base) {
        particleFSFrameCount = 13;
        lifeTime = 4.5;
        lifeTimeVar = 0.8;
        positionVar[] = {0.3, 0.1, 0.3};
        moveVelocityVar[] = {0.8, 0, 0.8};
        rubbing = 5;
        size[] = {0.5, 0.8, 1.3, 1.8, 2.2, 2.6};
        sizeVar = 0.3;
        color[] = {{0.68, 0.61, 0.52, 0}, {0.68, 0.61, 0.52, 0}, {0.68, 0.61, 0.52, 0.15}, {0.68, 0.61, 0.52, 0.12}, {0.68, 0.61, 0.52, 0.06}, {0.68, 0.61, 0.52, 0}};
    };

    class GVAR(SandBands_Night): GVAR(SandBands) {
        particleFSFrameCount = 8;
        color[] = {{0.22, 0.18, 0.14, 0}, {0.22, 0.18, 0.14, 0}, {0.22, 0.18, 0.14, 0.2}, {0.22, 0.18, 0.14, 0.17}, {0.22, 0.18, 0.14, 0.08}, {0.22, 0.18, 0.14, 0}};
    };

    // Veils of sand close to the ground
    class GVAR(SandLow): GVAR(Sand_base) {
        particleShape = "\A3\data_f\ParticleEffects\Universal\smoke";
        particleFSNtieth = 1;
        particleFSIndex = 0;
        particleFSFrameCount = 1;
        particleFSLoop = 1;
        animationSpeed[] = {1};
        lifeTime = 2.5;
        lifeTimeVar = 0.5;
        position[] = {0, 0.3, 0};
        positionVar[] = {1.5, 0.2, 1.5};
        moveVelocityVar[] = {3, 0, 3};
        rotationVelocity = 0;
        rotationVelocityVar = 6;
        rubbing = 2;
        size[] = {1.5, 2.5, 3.5, 5};
        sizeVar = 1;
        color[] = {{0.75, 0.65, 0.5, 0}, {0.75, 0.65, 0.5, 0.23}, {0.75, 0.65, 0.5, 0.16}, {0.75, 0.65, 0.5, 0}};
        colorVar[] = {0.08, 0.08, 0.08, 0.1};
    };

    // Same picture as by day: setParticleClass doesn't change particleFSNtieth, so a change to a picture of the Universal
    // sheet would show the whole sheet
    class GVAR(SandLow_Night): GVAR(SandLow) {
        size[] = {1.5, 2.5, 3.5, 4};
        sizeVar = 0.5;
        color[] = {{0.2, 0.16, 0.12, 0}, {0.2, 0.16, 0.12, 0.1}, {0.2, 0.16, 0.12, 0.07}, {0.2, 0.16, 0.12, 0}};
        colorVar[] = {0.03, 0.03, 0.03, 0.03};
    };

    // Denser places: a group that flies with the wind. Only all of them together are a cloud
    class GVAR(SandPuffs): GVAR(Sand_base) {
        particleFSFrameCount = 13;
        lifeTime = 5;
        lifeTimeVar = 1;
        positionVar[] = {3, 1, 3};
        moveVelocityVar[] = {0.7, 0.2, 0.7};
        size[] = {1.5, 3, 4.5, 6};
        sizeVar = 1;
        color[] = {{0.5, 0.41, 0.3, 0}, {0.5, 0.41, 0.3, 0.16}, {0.5, 0.41, 0.3, 0.11}, {0.5, 0.41, 0.3, 0}};
    };

    class GVAR(SandPuffs_Dark): GVAR(SandPuffs) {
        color[] = {{0.32, 0.25, 0.17, 0}, {0.32, 0.25, 0.17, 0.16}, {0.32, 0.25, 0.17, 0.11}, {0.32, 0.25, 0.17, 0}};
    };

    // above the horizon
    class GVAR(SandPuffs_High): GVAR(SandPuffs) {
        lifeTime = 7;
        positionVar[] = {5, 2, 5};
        size[] = {4, 7, 10, 12};
        sizeVar = 2;
        color[] = {{0.52, 0.38, 0.22, 0}, {0.52, 0.38, 0.22, 0.15}, {0.52, 0.38, 0.22, 0.11}, {0.52, 0.38, 0.22, 0}};
    };

    // for all denser places, also those close to the ground
    class GVAR(SandPuffs_Night): GVAR(SandPuffs) {
        particleFSFrameCount = 8;
        size[] = {1.5, 2.5, 3.5, 4};
        sizeVar = 0.5;
        color[] = {{0.2, 0.16, 0.12, 0}, {0.2, 0.16, 0.12, 0.1}, {0.2, 0.16, 0.12, 0.07}, {0.2, 0.16, 0.12, 0}};
    };

    // Grains close to the eyes, every one is a particle of its own. Several in one picture look like a swarm of insects
    class GVAR(SandGrains): GVAR(Sand_base) {
        particleFSIndex = 13;
        particleFSFrameCount = 2;
        lifeTime = 1.5;
        lifeTimeVar = 0.5;
        positionVar[] = {8, 2, 8};
        moveVelocityVar[] = {3, 1, 3};
        rotationVelocity = 0;
        rotationVelocityVar = 30;
        rubbing = 3;
        size[] = {0.025};
        sizeVar = 0.015;
        color[] = {{0.45, 0.36, 0.25, 0}, {0.45, 0.36, 0.25, 0.8}, {0.45, 0.36, 0.25, 0.8}, {0.45, 0.36, 0.25, 0}};
        colorVar[] = {0.15, 0.15, 0.15, 0.1};
    };

    // --- Snow blown over the ground, for GroundBlizzard. The same shapes as the sand, white and softer

    class GVAR(SnowHaze): GVAR(SandHaze) {
        color[] = {{0.8, 0.85, 0.9, 0}, {0.8, 0.85, 0.9, 0.08}, {0.8, 0.85, 0.9, 0.08}, {0.8, 0.85, 0.9, 0}};
    };

    class GVAR(SnowHaze_Night): GVAR(SandHaze_Night) {
        color[] = {{0.28, 0.3, 0.32, 0}, {0.28, 0.3, 0.32, 0.06}, {0.28, 0.3, 0.32, 0.06}, {0.28, 0.3, 0.32, 0}};
    };

    // the upper layer, 4 to 15 m above the ground, see Dust_High
    class GVAR(SnowHaze_High): GVAR(SnowHaze) {
        lifeTime = 7;
        position[] = {0, 9.5, 0};
        positionVar[] = {30, 5.5, 30};
        moveVelocityVar[] = {2, 1, 2};
        rubbing = 0.7;
        size[] = {6, 9, 11, 12};
        sizeVar = 2;
        color[] = {{0.8, 0.85, 0.9, 0}, {0.8, 0.85, 0.9, 0.055}, {0.8, 0.85, 0.9, 0.055}, {0.8, 0.85, 0.9, 0}};
    };

    class GVAR(SnowHaze_High_Night): GVAR(SnowHaze_High) {
        size[] = {3, 5, 6};
        sizeVar = 1;
        color[] = {{0.28, 0.3, 0.32, 0}, {0.28, 0.3, 0.32, 0.04}, {0.28, 0.3, 0.32, 0.04}, {0.28, 0.3, 0.32, 0}};
    };

    // Frozen mist for IceFog: slow and close to the ground, without any wind
    class GVAR(FrostMist): GVAR(SnowHaze) {
        lifeTime = 14;
        lifeTimeVar = 4;
        position[] = {0, 0.8, 0};
        positionVar[] = {32, 0.6, 32};
        moveVelocityVar[] = {0.4, 0.05, 0.4};
        rotationVelocityVar = 4;
        rubbing = 0.2;
        size[] = {4, 7, 9, 10};
        color[] = {{0.82, 0.88, 0.95, 0}, {0.82, 0.88, 0.95, 0.1}, {0.82, 0.88, 0.95, 0.1}, {0.82, 0.88, 0.95, 0}};
    };

    class GVAR(FrostMist_Night): GVAR(FrostMist) {
        size[] = {2, 3.5, 5};
        sizeVar = 0.5;
        color[] = {{0.28, 0.3, 0.33, 0}, {0.28, 0.3, 0.33, 0.07}, {0.28, 0.3, 0.33, 0.07}, {0.28, 0.3, 0.33, 0}};
    };

    // soft picture 8: the torn one looked like cotton wool in white
    class GVAR(SnowBands): GVAR(SandBands) {
        particleFSFrameCount = 8;
        size[] = {0.5, 0.8, 1.2, 1.5, 1.8, 2};
        color[] = {{0.82, 0.88, 0.95, 0}, {0.82, 0.88, 0.95, 0}, {0.82, 0.88, 0.95, 0.2}, {0.82, 0.88, 0.95, 0.16}, {0.82, 0.88, 0.95, 0.08}, {0.82, 0.88, 0.95, 0}};
    };

    class GVAR(SnowBands_Night): GVAR(SandBands_Night) {
        color[] = {{0.34, 0.36, 0.4, 0}, {0.34, 0.36, 0.4, 0}, {0.34, 0.36, 0.4, 0.24}, {0.34, 0.36, 0.4, 0.2}, {0.34, 0.36, 0.4, 0.1}, {0.34, 0.36, 0.4, 0}};
    };

    class GVAR(SnowPuffs): GVAR(SandPuffs) {
        particleFSFrameCount = 8;
        color[] = {{0.82, 0.88, 0.95, 0}, {0.82, 0.88, 0.95, 0.05}, {0.82, 0.88, 0.95, 0.04}, {0.82, 0.88, 0.95, 0}};
    };

    class GVAR(SnowPuffs_Night): GVAR(SandPuffs_Night) {
        color[] = {{0.28, 0.3, 0.33, 0}, {0.28, 0.3, 0.33, 0.1}, {0.28, 0.3, 0.33, 0.07}, {0.28, 0.3, 0.33, 0}};
    };
