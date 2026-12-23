// What a single leaf looks like and how it falls. Where it starts is set by the crown of the tree, see CfgStorm_Trees.hpp,
// how many there are by the effect preset.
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
        animationSpeed[] = {1};
        onTimerScript = "";
        beforeDestroyScript = "";
        timerPeriod = 1;

        // always replaced by the size of the crown
        position[] = {0, 0, 0};
        positionVar[] = {0, 0, 0};
        positionVarConst[] = {0, 0, 0};
        circleRadius = 0;
        circleVelocity[] = {0, 0, 0};

        lifeTime = 15;
        lifeTimeVar = 5;
        moveVelocity[] = {0, -0.5, 0};
        moveVelocityVar[] = {1, 0.5, 1};
        moveVelocityVarConst[] = {0, 0, 0};

        angle = 0;
        angleVar = 360;
        rotationVelocity = 0;
        rotationVelocityVar = 3;
        randomDirectionPeriod = 1;
        randomDirectionPeriodVar = 0.5;
        randomDirectionIntensity = 0.5;
        randomDirectionIntensityVar = 0.3;

        // like the leaves of the gist in #40: a bit heavier than air, so they sail with the wind
        weight = 1.383;
        volume = 1;
        rubbing = 0.5;

        size[] = {1};
        sizeVar = 0.2;
        sizeCoef = 1;
        color[] = {{1, 1, 1, 1}};
        colorVar[] = {0, 0, 0, 0};
        colorCoef[] = {1, 1, 1, 1};
        animationSpeedCoef = 1;
        emissiveColor[] = {{0, 0, 0, 0}};

        onSurface = "false";
        keepOnSurface = "false";
        surfaceOffset = 0;
        bounceOnSurface = 0.1;
        bounceOnSurfaceVar = 0.05;
        destroyOnWaterSurface = 1;
        destroyOnWaterSurfaceOffset = 0;
        destroyAfterCrossing = "false";

        ignoreWind = "false";
        blockAIVisibility = "false"; // the AI sees through it, cheaper

        smokeSizeCoef = 1;
        smokeIntervalCoef = 1;
    };

    // a leaf of the game
    class GVAR(Leaf): GVAR(base) {
        particleShape = "\A3\Plants_F\_Leafs\leaf_damage_big_green.p3d";
        particleType = "SpaceObject";
    };

    // smaller leaves, for bushes
    class GVAR(Leaf_Small): GVAR(base) {
        particleShape = "\A3\Plants_F\_Leafs\leaf_damage_small_green.p3d";
        particleType = "SpaceObject";
        lifeTime = 10;
    };

    // conifers: tiny twigs instead of leaves
    class GVAR(Needle): GVAR(base) {
        particleShape = "\A3\data_f\ParticleEffects\Hit_Leaves\Sticks_Green";
        particleType = "SpaceObject";
        size[] = {0.4};
        weight = 2;
        rubbing = 0.3;
        lifeTime = 10;
    };

    // twigs and branches ripped off in a storm: heavier, they tumble and fall faster
    class GVAR(Branch): GVAR(base) {
        particleShape = "\A3\data_f\ParticleEffects\Hit_Leaves\Sticks_Green";
        particleType = "SpaceObject";
        size[] = {1.5};
        sizeVar = 0.5;
        weight = 3;
        rubbing = 0.2;
        rotationVelocity = 1;
        rotationVelocityVar = 2;
        lifeTime = 20;
    };
};
