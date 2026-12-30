// What burns at a place, see storm_sfx_fires_fnc_createFire. The interval of a class is used as it is.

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
        emissiveColor[] = {{0, 0, 0, 0}};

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

    // The flames of a burning wreck, wide and high: about 75 at once
    class GVAR(Flames): GVAR(base) {
        interval = 0.02;
        particleFSIndex = 10;
        particleFSFrameCount = 32;
        particleFSLoop = 1;
        animationSpeed[] = {0.6, 1};

        lifeTime = 1.5;
        lifeTimeVar = 0.6;
        positionVar[] = {5, 0.2, 5};
        moveVelocity[] = {0, 2.2, 0};
        moveVelocityVar[] = {0.3, 1.2, 0.3};
        angleVar = 0.1;
        weight = 0.045;
        volume = 0.04;
        rubbing = 0.05;

        size[] = {3.6, 2.6, 0.5};
        sizeVar = 1.2;
        // a negative alpha together with the emissive colour makes it glow
        color[] = {{1, 1, 1, -50}, {1, 1, 1, -50}, {1, 1, 1, -5}};
        emissiveColor[] = {{150, 100, 60, 0}};
    };
    // flat on the ground, and wide: about 70 at once
    class GVAR(Flames_Low): GVAR(Flames) {
        interval = 0.01;
        lifeTime = 0.7;
        lifeTimeVar = 0.2;
        positionVar[] = {4, 0.1, 4};
        moveVelocity[] = {0, 0.8, 0};
        moveVelocityVar[] = {0.2, 0.3, 0.2};
        size[] = {1.1, 0.7, 0.1};
        sizeVar = 0.4;
    };
    // all over the crown of a tree: about 55 at once
    class GVAR(Flames_Tree): GVAR(Flames) {
        interval = 0.015;
        lifeTime = 0.8;
        lifeTimeVar = 0.3;
        positionVar[] = {1.8, 1.5, 1.8};
        moveVelocity[] = {0, 1.2, 0};
        size[] = {1.4, 0.9, 0.1};
        sizeVar = 0.5;
    };

    class GVAR(Flames_Bush): GVAR(Flames_Tree) {
        positionVar[] = {0.8, 0.5, 0.8};
        size[] = {1.1, 0.7, 0.1};
        sizeVar = 0.3;
    };

    // The smoke right above the flames, lit by them. This is the wide glow: about 25 at once
    class GVAR(Glow): GVAR(base) {
        interval = 0.25;
        particleShape = "\A3\data_f\ParticleEffects\Universal\Universal_02";
        particleFSNtieth = 8;
        particleFSIndex = 0;
        particleFSFrameCount = 40;
        particleFSLoop = 1;
        animationSpeed[] = {0.4};

        lifeTime = 6;
        lifeTimeVar = 1.5;
        position[] = {0, 3, 0};
        positionVar[] = {5, 2, 5};
        moveVelocity[] = {0, 1.8, 0};
        moveVelocityVar[] = {0.4, 0.5, 0.4};
        rotationVelocityVar = 0.3;
        weight = 1.2;
        rubbing = 0.05;

        size[] = {6, 14, 22, 30};
        sizeVar = 2;
        color[] = {{1, 0.42, 0.12, 0}, {1, 0.4, 0.1, -0.8}, {0.8, 0.28, 0.06, -0.4}, {0.5, 0.15, 0.03, 0}};
        emissiveColor[] = {{40, 14, 3, 0}, {30, 10, 2, 0}, {10, 3, 0.6, 0}, {1, 0.3, 0.05, 0}};
    };
    class GVAR(Glow_Small): GVAR(Glow) {
        interval = 0.5;
        position[] = {0, 1.5, 0};
        positionVar[] = {1.5, 1, 1.5};
        size[] = {2, 5, 8, 11};
        sizeVar = 1;
    };

    // The dark smoke further up: about 35 at once
    class GVAR(Smoke): GVAR(Glow) {
        interval = 0.4;
        lifeTime = 14;
        lifeTimeVar = 4;
        position[] = {0, 8, 0};
        moveVelocity[] = {0, 2.5, 0};
        size[] = {6, 16, 28, 40};
        color[] = {{0.12, 0.1, 0.09, 0}, {0.12, 0.1, 0.09, 0.4}, {0.18, 0.15, 0.13, 0.25}, {0.25, 0.22, 0.2, 0}};
        emissiveColor[] = {{0, 0, 0, 0}};
    };

    // Sparks that the hot air carries away: about 80 at once
    class GVAR(Sparks): GVAR(base) {
        interval = 0.05;
        particleFSIndex = 13;
        particleFSFrameCount = 2;
        particleFSLoop = 0;
        animationSpeed[] = {1000};

        lifeTime = 4;
        lifeTimeVar = 2;
        position[] = {0, 1, 0};
        positionVar[] = {5, 1, 5};
        moveVelocity[] = {0, 4, 0};
        moveVelocityVar[] = {1.5, 2, 1.5};
        randomDirectionPeriod = 0.4;
        randomDirectionIntensity = 0.8;
        weight = 1.1;
        rubbing = 0.3;

        // only a fifth of the picture is the dot
        size[] = {0.5, 0.45, 0.3, 0};
        sizeVar = 0.15;
        color[] = {{1, 0.5, 0.2, -50}, {1, 0.35, 0.1, -20}, {1, 0.4, 0.15, -50}, {1, 0.2, 0.05, 0}};
        emissiveColor[] = {{300, 90, 30, 0}, {60, 15, 4, 0}, {300, 90, 30, 0}, {10, 2, 0.5, 0}};
    };

    // Embers that stay in the air for long, and go far with the wind: about 200 at once for each fire
    class GVAR(Embers): GVAR(Sparks) {
        interval = 0.12;
        lifeTime = 25;
        lifeTimeVar = 8;
        positionVar[] = {3, 1, 3};
        moveVelocity[] = {0, 2.5, 0};
        moveVelocityVar[] = {1, 1.5, 1};
        randomDirectionPeriod = 0.6;
        randomDirectionIntensity = 0.5;
        // about as heavy as air: they rise with the heat at first, then float
        weight = 1.265;

        size[] = {0.35, 0.35, 0.3, 0.25, 0};
        sizeVar = 0.1;
        // they pulse on their way
        color[] = {{1, 0.5, 0.2, -50}, {1, 0.3, 0.1, -4}, {1, 0.5, 0.2, -50}, {1, 0.3, 0.1, -4}, {1, 0.4, 0.15, -50}, {1, 0.3, 0.1, -4}, {1, 0.4, 0.15, -30}, {1, 0.2, 0.05, 0}};
        emissiveColor[] = {{300, 90, 30, 0}, {20, 5, 1, 0}, {300, 150, 60, 0}, {20, 5, 1, 0}, {300, 90, 30, 0}, {20, 5, 1, 0}, {200, 60, 20, 0}, {10, 2, 0.5, 0}};
    };
};
