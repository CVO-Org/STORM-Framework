// What burns at the place of a strike, see storm_sfx_lightning_fnc_burn. The interval of a class is used as it is.

class CfgCloudlets {
    // All vectors are {x, up, y}, not {x, y, up}
    class Default;
    class GVAR(base): Default {
        interval = 0.05;

        particleShape = "\A3\data_f\ParticleEffects\Universal\Universal";
        particleType = "Billboard";
        particleFSNtieth = 16;

        position[] = {0, 0, 0};
        angleVar = 360;
        rubbing = 0.1;
        volume = 1;
        emissiveColor[] = {{0, 0, 0, 0}, {0, 0, 0, 0}};

        onSurface = "false";
        keepOnSurface = "false";
        surfaceOffset = 0;
        bounceOnSurface = 0;
        bounceOnSurfaceVar = 0;
        destroyOnWaterSurface = 0;
        destroyOnWaterSurfaceOffset = 0;
        destroyAfterCrossing = "false";

        ignoreWind = "false";
        blockAIVisibility = "false"; // the AI sees through it, cheaper
    };

    // flames in the grass, the picture of the campfire of the game: about 20 at once
    class GVAR(Flames): GVAR(base) {
        interval = 0.02;
        particleFSIndex = 10;
        particleFSFrameCount = 32;
        particleFSLoop = 1;

        lifeTime = 0.4;
        lifeTimeVar = 0.15;
        positionVar[] = {0.5, 0.05, 0.5};
        moveVelocity[] = {0, 0.7, 0};
        moveVelocityVar[] = {0.05, 0.2, 0.05};
        angleVar = 1;
        weight = 0.05;
        volume = 0.04;

        size[] = {0.55, 0.2};
        sizeVar = 0.15;
        // a negative alpha makes it glow
        color[] = {{1, 1, 1, -100}, {1, 1, 1, -100}, {0, 0, 0, 0}};
    };

    // smoke that goes with the wind: about 40 at once
    class GVAR(Smoke): GVAR(base) {
        interval = 0.12;
        particleFSIndex = 7;
        particleFSFrameCount = 48;
        particleFSLoop = 1;

        lifeTime = 5;
        lifeTimeVar = 1.5;
        positionVar[] = {0.4, 0.1, 0.4};
        moveVelocity[] = {0, 0.9, 0};
        moveVelocityVar[] = {0.15, 0.3, 0.15};
        weight = 1.2;

        size[] = {0.4, 1.2, 2.2, 3.2};
        sizeVar = 0.3;
        color[] = {{0.15, 0.14, 0.13, 0}, {0.15, 0.14, 0.13, 0.25}, {0.25, 0.24, 0.23, 0.15}, {0.35, 0.34, 0.33, 0}};
    };

    // glowing bits that sink down slowly: about 50 at once
    class GVAR(Embers): GVAR(base) {
        interval = 0.06;
        particleFSIndex = 13;
        particleFSFrameCount = 2;
        particleFSLoop = 0;
        animationSpeed[] = {1000};

        lifeTime = 3;
        lifeTimeVar = 1.5;
        positionVar[] = {0.8, 0.5, 0.8};
        moveVelocity[] = {0, 0.4, 0};
        moveVelocityVar[] = {0.4, 0.4, 0.4};
        randomDirectionPeriod = 0.5;
        randomDirectionIntensity = 0.05;
        weight = 1.35;

        size[] = {0.05, 0.05, 0.04, 0};
        sizeVar = 0.02;
        color[] = {{1, 0.4, 0.1, -6}, {1, 0.3, 0.05, -5}, {1, 0.2, 0.05, -3}, {1, 0.1, 0.05, 0}};
    };
};
