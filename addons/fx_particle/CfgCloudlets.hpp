// What a single particle looks like and how it moves. How many there are and where they start is STORM's own business,
// see CfgStorm.hpp.
// https://community.bistudio.com/wiki/Arma_3:_Particle_Effects
//
// setParticleClass can't calculate: one value like "0.5 * speedSize" makes the whole class useless for scripts.

class CfgCloudlets {
    // All vectors are {x, up, y}, not {x, y, up}. GVAR(Dust) with its children and GVAR(Branches) still have
    // the old order, because the look of the sandstorms would change
    class Default;
    class GVAR(base): Default {
        interval = 1; // always replaced by the interval of the effect preset

        particleFSNtieth = 1;
        particleFSIndex = 0;
        particleFSFrameCount = 1;
        particleFSLoop = 1;

        animationName = "";
        onTimerScript = "";
        beforeDestroyScript = "";
        timerPeriod = 1;

        angle = 0;
        angleVar = 0;
        rotationVelocityVar = 0;
        sizeVar = 0;
        lifeTimeVar = 0;
        colorVar[] = {0, 0, 0, 0};
        positionVar[] = {0, 0, 0};
        positionVarConst[] = {0, 0, 0};
        moveVelocityVar[] = {0, 0, 0};
        moveVelocityVarConst[] = {0, 0, 0};

        randomDirectionPeriod = 0;
        randomDirectionPeriodVar = 0;
        randomDirectionIntensity = 0;
        randomDirectionIntensityVar = 0;

        sizeCoef = 1;
        colorCoef[] = {1, 1, 1, 1};
        animationSpeedCoef = 1;
        emissiveColor[] = {{0, 0, 0, 0}, {0, 0, 0, 0}};

        onSurface = "false"; // with "true" and a circleRadius, the particles start on the ground far below an aircraft
        keepOnSurface = "false";
        surfaceOffset = 0;
        bounceOnSurface = 0;
        bounceOnSurfaceVar = 0;
        destroyOnWaterSurface = 0;
        destroyOnWaterSurfaceOffset = 0;
        destroyAfterCrossing = "false";

        ignoreWind = "false";
        blockAIVisibility = "false"; // the AI sees through it, cheaper

        // the game drops fewer and larger particles far away from the camera. The sources of fast aircraft are far ahead
        smokeSizeCoef = 1;
        smokeIntervalCoef = 1;
    };


    // Dust: large, nearly transparent clouds
    class GVAR(Dust): GVAR(base) {
        particleShape = "\A3\data_f\cl_basic";
        particleType = "Billboard";

        lifeTime = 30;
        lifeTimeVar = 10;

        position[] = {-5, -5, -5};
        positionVar[] = {10, 10, 15};
        moveVelocity[] = {-5, -5, -5};
        moveVelocityVar[] = {10, 10, 10};
        circleRadius = 35;
        circleVelocity[] = {-3, -3, 2};

        angle = 1;
        angleVar = 360;
        rotationVelocity = 3;
        rotationVelocityVar = 1;
        randomDirectionPeriod = 1;

        weight = 1.3;
        volume = 1;
        rubbing = 0.013;
        bounceOnSurface = 1;

        size[] = {0, 1, 3, 5, 7, 5, 2};
        color[] = {
            {0.65, 0.5,  0.5, 0.01},
            {0.65, 0.6,  0.5, 0.05},
            {1,    0.95, 0.8, 0.08},
            {1,    0.95, 0.8, 0.1},
            {1,    0.95, 0.8, 0.08},
            {0.65, 0.6,  0.5, 0.05},
            {0.65, 0.6,  0.5, 0}
        };
        colorVar[] = {0, 0, 0, 0.05};
        animationSpeed[] = {0.08};
    };
    class GVAR(Dust_35): GVAR(Dust) {
        circleRadius = 35;
    };
    class GVAR(Dust_50): GVAR(Dust) {
        circleRadius = 50;
    };
    class GVAR(Dust_100): GVAR(Dust) {
        circleRadius = 100;
    };


    // Blown up snow: the dust in white
    class GVAR(SnowBurst): GVAR(Dust) {
        color[] = {
            {0.5, 0.5,  0.65, 0.01},
            {0.5, 0.6,  0.65, 0.03},
            {0.8, 0.95, 1,    0.07},
            {0.8, 0.95, 1,    0.1},
            {0.8, 0.95, 1,    0.07},
            {0.5, 0.6,  0.65, 0.01},
            {0.5, 0.6,  0.65, 0}
        };
    };
    class GVAR(SnowBurst_35): GVAR(SnowBurst) {
        circleRadius = 35;
    };
    class GVAR(SnowBurst_50): GVAR(SnowBurst) {
        circleRadius = 50;
    };
    class GVAR(SnowBurst_75): GVAR(SnowBurst) {
        circleRadius = 75;
    };


    // Branches: 3D twigs that tumble through the air
    class GVAR(Branches): GVAR(base) {
        particleShape = "\A3\data_f\ParticleEffects\Hit_Leaves\Sticks_Green";
        particleType = "SpaceObject";
        particleFSIndex = 1;

        lifeTime = 27;

        position[] = {-10, -10, 0.5};
        positionVar[] = {20, 20, 5};
        moveVelocity[] = {-15, -15, 10};
        moveVelocityVar[] = {30, 30, 10};
        circleRadius = 75;
        circleVelocity[] = {-2, -2, 1};

        angleVar = 100;
        rotationVelocity = 1;
        rotationVelocityVar = 2;
        randomDirectionPeriod = 13;
        randomDirectionIntensity = 7;

        weight = 0.000001;
        volume = 0.001;
        rubbing = 0.1;
        bounceOnSurfaceVar = 1;

        size[] = {0.2};
        sizeVar = 3;
        color[] = {{0.68, 0.68, 0.68, 1}};
        colorVar[] = {0, 0, 0, 0.1};
        emissiveColor[] = {{0, 0, 0, 0}};
        animationSpeed[] = {1.5, 1};
    };


    // Snow: flakes that fall close to the player
    class GVAR(Snow): GVAR(base) {
        particleShape = "\A3\data_f\cl_basic";
        particleType = "Billboard";

        // The flakes fall for about 4 seconds, then they lie on the ground. With 15 seconds or more, full intensity
        // fills the particle limit of the game, and smoke of grenades and fires disappears too early
        lifeTime = 6;

        position[] = {0, 3, 0};
        positionVar[] = {20, 7, 20};
        moveVelocity[] = {0, 0, 0};
        moveVelocityVar[] = {5, 0, 5};
        circleRadius = 5;
        circleVelocity[] = {0, 0, 0};

        rotationVelocity = 0;

        weight = 3;
        volume = 1;
        rubbing = 1;

        size[] = {0.1};
        sizeVar = 0.1;
        color[] = {{1, 1, 1, 1}, {1, 1, 1, 0.9}, {1, 1, 1, 0.75}, {1, 1, 1, 0}};
        animationSpeed[] = {1};
    };
    class GVAR(Snow_25): GVAR(Snow) {
        circleRadius = 25;
    };

    #include "CfgCloudlets_More.hpp"
    #include "CfgCloudlets_Sand.hpp"
};
