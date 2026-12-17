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

        position[] = {-15, -15, -1};
        positionVar[] = {30, 30, 8};
        moveVelocity[] = {0, 0, 0.3};
        moveVelocityVar[] = {1, 1, 0.5};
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
        moveVelocity[] = {0, 0, -12};
        moveVelocityVar[] = {1, 1, 3};
        circleVelocity[] = {0, 0, 0};

        weight = 30;
        volume = 1;
        rubbing = 0.05;
        bounceOnSurface = 0.3;
        bounceOnSurfaceVar = 0.1;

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

        position[] = {-30, -30, 0.5};
        positionVar[] = {60, 60, 1};
        moveVelocity[] = {0, 0, 0.2};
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
