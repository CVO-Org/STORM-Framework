// The base classes of all particles: what belongs to presets and effects derives from them.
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


    // Soft clouds in the air, like haze, mist and dust
    class GVAR(Cloud_base): GVAR(base) {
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
};
