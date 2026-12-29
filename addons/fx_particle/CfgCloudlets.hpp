// What a single particle looks like and how it moves. How many there are and where they start is STORM's own business,
// see CfgStorm.hpp.
// https://community.bistudio.com/wiki/Arma_3:_Particle_Effects
//
// setParticleClass can't calculate: one value like "0.5 * speedSize" makes the whole class useless for scripts.

class CfgCloudlets {
    // All vectors are {x, up, y}, not {x, y, up}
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


    // Dust: large, nearly transparent clouds. The torn patch of dust that the game uses for its own dust, the 13th picture
    // in row 12. The round ball of cl_basic looked like an object
    class GVAR(Dust): GVAR(base) {
        particleShape = "\A3\data_f\ParticleEffects\Universal\Universal";
        particleType = "Billboard";
        particleFSNtieth = 16;
        particleFSIndex = 12;
        particleFSFrameCount = 13;
        particleFSLoop = 0;

        lifeTime = 12;
        lifeTimeVar = 3;

        // 2 to 6 m above the ground. Before, about two thirds started below it
        position[] = {0, 2, 0};
        positionVar[] = {10, 2, 10};
        // They start nearly at rest, then the wind takes them along, see rubbing. With 5 m/s in any direction and hardly any
        // rubbing, they flew crisscross and collected around a player who stood still
        moveVelocity[] = {0, 0, 0};
        moveVelocityVar[] = {1, 0.6, 1};
        circleRadius = 35;
        circleVelocity[] = {0, 0, 0};

        angle = 1;
        angleVar = 360;
        rotationVelocity = 3;
        rotationVelocityVar = 1;

        weight = 1.28;
        volume = 1;
        rubbing = 0.5;
        bounceOnSurface = 1;

        size[] = {1, 3, 4.5, 5.5, 6.5, 7, 7};
        sizeVar = 0.8;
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
        // only the last of the 13 pictures
        animationSpeed[] = {1000};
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
    // The upper layer, 4 to 15 m above the ground, also right above the player: larger, and faster in the wind.
    // A class of its own, because a higher positionVar of the others would thin out the dust at the ground.
    // No circleRadius: with it, no cloud was above the player. Darker than the fog, or nobody sees them in front of it
    class GVAR(Dust_High): GVAR(Dust) {
        position[] = {0, 7.5, 0};
        positionVar[] = {20, 5.5, 20};
        circleRadius = 0;
        moveVelocityVar[] = {2, 1, 2};
        rubbing = 0.7;
        size[] = {2, 5, 7, 8, 9, 10, 10};
        sizeVar = 1.5;
        color[] = {
            {0.6, 0.48, 0.34, 0.02},
            {0.6, 0.48, 0.34, 0.11},
            {0.6, 0.48, 0.34, 0.18},
            {0.6, 0.48, 0.34, 0.22},
            {0.6, 0.48, 0.34, 0.18},
            {0.6, 0.48, 0.34, 0.11},
            {0.6, 0.48, 0.34, 0}
        };
        colorVar[] = {0, 0, 0, 0.03};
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


    // Branches: 3D twigs that tumble through the air. Density and resistance of the falling leaves of the game: before,
    // they were 1,000 times lighter than air and rose to about 1,400 m
    class GVAR(Branches): GVAR(base) {
        particleShape = "\A3\data_f\ParticleEffects\Hit_Leaves\Sticks_Green";
        particleType = "SpaceObject";

        lifeTime = 27;

        position[] = {0, 3, 0};
        positionVar[] = {25, 3, 25};
        moveVelocity[] = {0, 1, 0};
        moveVelocityVar[] = {3, 2, 3};
        circleRadius = 0;
        circleVelocity[] = {0, 0, 0};

        angleVar = 100;
        rotationVelocity = 1;
        rotationVelocityVar = 2;
        randomDirectionPeriod = 13;
        randomDirectionIntensity = 7;

        weight = 1.5;
        volume = 1;
        rubbing = 0.2;
        bounceOnSurface = 0.05;
        bounceOnSurfaceVar = 0.05;

        size[] = {1};
        sizeVar = 0.3;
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

        size[] = {0.06};
        sizeVar = 0.05;
        color[] = {{1, 1, 1, 1}, {1, 1, 1, 0.9}, {1, 1, 1, 0.75}, {1, 1, 1, 0}};
        animationSpeed[] = {1};
    };
    class GVAR(Snow_25): GVAR(Snow) {
        circleRadius = 25;
    };

    #include "CfgCloudlets_More.hpp"
    #include "CfgCloudlets_Sand.hpp"
    #include "CfgCloudlets_Own.hpp"
    #include "CfgCloudlets_Inside.hpp"
};
