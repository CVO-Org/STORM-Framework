    // Included at the end of CfgCloudlets, for the presets in CfgStorm_More.hpp

    // Ash: grey flakes that sink slower than snow
    class GVAR(Ash): GVAR(Snow) {
        weight = 2.2;
        size[] = {0.08};
        sizeVar = 0.08;
        color[] = {{0.22, 0.2, 0.19, 1}, {0.22, 0.2, 0.19, 0.9}, {0.22, 0.2, 0.19, 0.75}, {0.22, 0.2, 0.19, 0}};
    };


    // Smoke: the dust in dark grey brown
    class GVAR(Smoke_50): GVAR(Dust_50) {
        size[] = {1, 3, 5, 7, 8, 7, 4};
        color[] = {
            {0.2,  0.17, 0.15, 0.01},
            {0.2,  0.17, 0.15, 0.06},
            {0.25, 0.21, 0.18, 0.1},
            {0.25, 0.21, 0.18, 0.12},
            {0.25, 0.21, 0.18, 0.1},
            {0.3,  0.26, 0.23, 0.05},
            {0.3,  0.26, 0.23, 0}
        };
    };
    class GVAR(Smoke_100): GVAR(Smoke_50) {
        circleRadius = 100;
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

        size[] = {2, 4};
        sizeVar = 0.5;
        color[] = {{0.3, 0.3, 0.3, 0}, {0.3, 0.3, 0.3, 0.1}, {0.3, 0.3, 0.3, 0.1}, {0.3, 0.3, 0.3, 0}};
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
