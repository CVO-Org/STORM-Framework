    // Included at the end of CfgCloudlets, for the presets in CfgStorm_More.hpp

    // Ash: grey flakes that sink slower than snow
    class GVAR(Ash): GVAR(Snow) {
        weight = 2.2;
        size[] = {0.08};
        sizeVar = 0.08;
        color[] = {{0.22, 0.2, 0.19, 1}, {0.22, 0.2, 0.19, 0.9}, {0.22, 0.2, 0.19, 0.75}, {0.22, 0.2, 0.19, 0}};
    };


    // Smoke: the dust in dark grey
    class GVAR(Smoke_50): GVAR(Dust_50) {
        size[] = {1, 3, 5, 7, 8, 7, 4};
        color[] = {
            {0.06, 0.05, 0.05, 0.02},
            {0.06, 0.05, 0.05, 0.12},
            {0.08, 0.07, 0.07, 0.2},
            {0.08, 0.07, 0.07, 0.22},
            {0.1,  0.09, 0.08, 0.18},
            {0.12, 0.11, 0.1,  0.08},
            {0.12, 0.11, 0.1,  0}
        };
    };
    class GVAR(Smoke_100): GVAR(Smoke_50) {
        circleRadius = 100;
    };
    // the upper layer, see Dust_High
    class GVAR(Smoke_High): GVAR(Dust_High) {
        positionVar[] = {35, 5.5, 35};
        size[] = {2, 5, 7, 9, 11, 10, 7};
        color[] = {
            {0.06, 0.05, 0.05, 0.02},
            {0.06, 0.05, 0.05, 0.14},
            {0.08, 0.07, 0.07, 0.24},
            {0.08, 0.07, 0.07, 0.25},
            {0.1,  0.09, 0.08, 0.2},
            {0.12, 0.11, 0.1,  0.08},
            {0.12, 0.11, 0.1,  0}
        };
    };


    // Embers: the sparks of a fire in the game, but alive for longer and carried by the wind
    class GVAR(Embers): GVAR(base) {
        particleShape = "\A3\data_f\ParticleEffects\Universal\Universal";
        particleType = "Billboard";
        particleFSNtieth = 16;
        particleFSIndex = 13;
        particleFSFrameCount = 2;
        particleFSLoop = 0;

        lifeTime = 8;
        lifeTimeVar = 2;

        position[] = {0, 2, 0};
        positionVar[] = {30, 4, 30};
        moveVelocity[] = {0, 0.3, 0};
        moveVelocityVar[] = {1, 0.5, 1};
        circleRadius = 10;
        circleVelocity[] = {0, 0, 0};

        angleVar = 360;
        rotationVelocity = 1;
        rotationVelocityVar = 2;
        randomDirectionPeriod = 0.5;
        randomDirectionPeriodVar = 0.3;
        randomDirectionIntensity = 0.5;
        randomDirectionIntensityVar = 0.15;

        weight = 1.25;
        volume = 1;
        rubbing = 0.2;

        size[] = {0.06, 0.06, 0.05, 0};
        sizeVar = 0.03;
        // a negative alpha makes it glow
        color[] = {{1, 0.3, 0.1, -6.5}, {1, 0.3, 0.1, -6}, {1, 0.25, 0.1, -5}, {1, 0.2, 0.1, -4}};
        colorVar[] = {0, 0.1, 0.05, 0};
        animationSpeed[] = {1000};
    };


    // Hail: small, fast and heavy, they jump on the ground
    class GVAR(Hail): GVAR(Snow) {
        lifeTime = 3;
        moveVelocity[] = {0, -12, 0};
        moveVelocityVar[] = {1, 3, 1};
        circleVelocity[] = {0, 0, 0};

        weight = 30;
        volume = 1;
        rubbing = 0.05;
        // share of the speed that is left after the impact. At about 20 m/s, 0.1 is a jump of 20 cm, 0.3 almost 2 m
        bounceOnSurface = 0.07;
        bounceOnSurfaceVar = 0.03;

        size[] = {0.04};
        sizeVar = 0.03;
        color[] = {{1, 1, 1, 1}, {1, 1, 1, 1}, {1, 1, 1, 1}, {1, 1, 1, 0}};
    };


    // Large hailstones: the ball of ice in the sheet of the game, the 16th picture in row 12
    class GVAR(Hail_Large): GVAR(Hail) {
        particleShape = "\A3\data_f\ParticleEffects\Universal\Universal";
        particleFSNtieth = 16;
        particleFSIndex = 12;
        particleFSFrameCount = 16;
        particleFSLoop = 0;
        animationSpeed[] = {1000};

        lifeTime = 4;
        angleVar = 360;
        bounceOnSurface = 0.1;
        bounceOnSurfaceVar = 0.05;
        size[] = {0.08};
        sizeVar = 0.03;
    };


    // Rain that splashes on the ground: the crown of water in the sheet of the game, the 15th picture in row 12. It stands still,
    // because the picture shows the splash already
    class GVAR(RainSplash): GVAR(base) {
        particleShape = "\A3\data_f\ParticleEffects\Universal\Universal";
        particleType = "Billboard";
        particleFSNtieth = 16;
        particleFSIndex = 12;
        particleFSFrameCount = 15;
        particleFSLoop = 0;
        animationSpeed[] = {1000};

        lifeTime = 0.22;
        lifeTimeVar = 0.06;

        // on the ground around the player. Only works with a circleRadius
        onSurface = "true";
        circleRadius = 1;
        circleVelocity[] = {0, 0, 0};
        position[] = {0, 0, 0};
        positionVar[] = {8, 0, 8};
        moveVelocity[] = {0, 0, 0};
        ignoreWind = "true";
        rotationVelocity = 0;

        weight = 1.275;
        volume = 1;
        rubbing = 0;

        size[] = {0.1, 0.2, 0.24};
        sizeVar = 0.05;
        color[] = {{0.8, 0.85, 0.9, 0.7}, {0.8, 0.85, 0.9, 0.5}, {0.8, 0.85, 0.9, 0}};
    };


    // Tiny ice crystals that hang in very cold air and flash when they turn. A negative alpha makes them glow
    class GVAR(IceCrystals): GVAR(base) {
        particleShape = "\A3\data_f\ParticleEffects\Universal\Universal";
        particleType = "Billboard";
        particleFSNtieth = 16;
        particleFSIndex = 13;
        particleFSFrameCount = 2;
        particleFSLoop = 0;
        animationSpeed[] = {1000};

        lifeTime = 5;
        lifeTimeVar = 2;

        position[] = {0, 0.5, 0};
        positionVar[] = {7, 2, 7};
        moveVelocity[] = {0, -0.1, 0};
        moveVelocityVar[] = {0.2, 0.05, 0.2};
        circleRadius = 0;
        circleVelocity[] = {0, 0, 0};
        rotationVelocity = 0;
        randomDirectionPeriod = 1;
        randomDirectionPeriodVar = 0.5;
        randomDirectionIntensity = 0.05;
        randomDirectionIntensityVar = 0.05;

        weight = 1.28;
        volume = 1;
        rubbing = 0.3;

        size[] = {0.04};
        sizeVar = 0.02;
        color[] = {{0.9, 0.95, 1, 0}, {0.9, 0.95, 1, 0}, {0.9, 0.95, 1, -3}, {0.9, 0.95, 1, 0}, {0.9, 0.95, 1, -0.5}, {0.9, 0.95, 1, 0}, {0.9, 0.95, 1, -4}, {0.9, 0.95, 1, 0}};
    };


    // Heat shimmer: only bends the picture behind it
    class GVAR(HeatShimmer): GVAR(base) {
        particleShape = "\A3\data_f\ParticleEffects\Universal\Refract";
        particleType = "Billboard";

        lifeTime = 8;
        lifeTimeVar = 2;

        position[] = {0, 0.8, 0};
        positionVar[] = {60, 0.5, 60};
        moveVelocity[] = {0, 0.2, 0};
        moveVelocityVar[] = {0.1, 0.1, 0.1};
        circleRadius = 10;
        circleVelocity[] = {0, 0, 0};

        angleVar = 360;
        rotationVelocity = 1;
        rotationVelocityVar = 5;

        weight = 1.25;
        volume = 1;
        rubbing = 0.05;

        size[] = {2.5, 5};
        sizeVar = 0.5;
        // only the alpha counts, it is the strength
        color[] = {{0.3, 0.3, 0.3, 0}, {0.3, 0.3, 0.3, 0.25}, {0.3, 0.3, 0.3, 0.25}, {0.3, 0.3, 0.3, 0}};
        animationSpeed[] = {1};
        destroyOnWaterSurface = 1;
    };


    // Leaves and twigs of Gale, close to the ground. The weight of the falling leaves of the game, so they don't fly away.
    // Vectors are {x, up, y}
    class GVAR(Leaves): GVAR(base) {
        particleShape = "\A3\Plants_F\_Leafs\leaf_damage_small_green.p3d";
        particleType = "SpaceObject";

        lifeTime = 7;
        lifeTimeVar = 2;

        position[] = {0, 2, 0};
        positionVar[] = {22, 2.5, 22};
        moveVelocity[] = {0, 1, 0};
        moveVelocityVar[] = {3, 1.5, 3};
        circleRadius = 0;
        circleVelocity[] = {0, 0, 0};

        angleVar = 360;
        rotationVelocity = 1;
        rotationVelocityVar = 2;
        randomDirectionPeriod = 0.6;
        randomDirectionPeriodVar = 0.3;
        randomDirectionIntensity = 0.6;
        randomDirectionIntensityVar = 0.3;

        weight = 1.45;
        volume = 1;
        rubbing = 0.5;
        bounceOnSurface = 0.2;

        size[] = {1.2};
        sizeVar = 0.5;
        color[] = {{1, 1, 1, 1}};
        animationSpeed[] = {1};
    };
    class GVAR(Leaves_Dry): GVAR(Leaves) {
        particleShape = "\A3\data_f\cl_leaf_dry.p3d";
        size[] = {0.12};
        sizeVar = 0.05;
    };
    class GVAR(Twigs): GVAR(Leaves) {
        particleShape = "\A3\data_f\ParticleEffects\Hit_Leaves\Sticks_Green.p3d";
        weight = 1.6;
        rubbing = 0.3;
        size[] = {1};
        sizeVar = 0.4;
    };
