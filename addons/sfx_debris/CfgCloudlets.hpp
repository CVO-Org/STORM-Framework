// Trails and impacts. The interval of a class is used as it is, there is no intensity.
// setParticleClass can't calculate: one value like "0.5 * speedSize" makes the whole class useless for scripts.

class CfgCloudlets {
    // All vectors are {x, up, y}, not {x, y, up}
    class Default;
    class GVAR(base): Default {
        interval = 0.05;

        particleShape = "\A3\data_f\ParticleEffects\Universal\Universal";
        particleType = "Billboard";
        particleFSNtieth = 16;
        particleFSIndex = 12;
        particleFSFrameCount = 13;
        particleFSLoop = 0;

        animationName = "";
        onTimerScript = "";
        beforeDestroyScript = "";
        timerPeriod = 1;

        lifeTime = 2;
        lifeTimeVar = 0.3;

        position[] = {0, 0, 0};
        positionVar[] = {0.1, 0.1, 0.1};
        positionVarConst[] = {0, 0, 0};
        moveVelocity[] = {0, 0, 0};
        moveVelocityVar[] = {0.2, 0.2, 0.2};
        moveVelocityVarConst[] = {0, 0, 0};
        circleRadius = 0;
        circleVelocity[] = {0, 0, 0};

        angle = 0;
        angleVar = 360;
        rotationVelocity = 1;
        rotationVelocityVar = 1;
        randomDirectionPeriod = 0;
        randomDirectionPeriodVar = 0;
        randomDirectionIntensity = 0;
        randomDirectionIntensityVar = 0;

        weight = 1.275;
        volume = 1;
        rubbing = 0.1;

        size[] = {1};
        sizeVar = 0.1;
        sizeCoef = 1;
        color[] = {{1, 1, 1, 1}};
        colorVar[] = {0, 0, 0, 0};
        colorCoef[] = {1, 1, 1, 1};
        animationSpeed[] = {1};
        animationSpeedCoef = 1;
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

    // Trail of a large glowing rock: short flames, about 25 at once
    class GVAR(TrailFire_Large): GVAR(base) {
        interval = 0.02;
        particleFSIndex = 10;
        particleFSFrameCount = 32;
        particleFSLoop = 1;
        lifeTime = 0.5;
        lifeTimeVar = 0.1;
        size[] = {0.7, 0.5, 0.2};
        // a negative alpha makes it glow
        color[] = {{1, 0.6, 0.3, -5}, {1, 0.45, 0.2, -4}, {1, 0.3, 0.1, 0}};
        ignoreWind = "true";
    };

    // of one as large as a football
    class GVAR(TrailFire): GVAR(TrailFire_Large) {
        positionVar[] = {0.04, 0.04, 0.04};
        size[] = {0.32, 0.22, 0.1};
    };

    // and dark smoke behind it, about 60 at once
    class GVAR(TrailSmoke_Large): GVAR(base) {
        interval = 0.04;
        lifeTime = 2.5;
        lifeTimeVar = 0.5;
        size[] = {0.4, 1, 1.8, 2.5};
        color[] = {{0.12, 0.1, 0.09, 0.35}, {0.15, 0.13, 0.12, 0.25}, {0.2, 0.18, 0.17, 0.1}, {0.2, 0.18, 0.17, 0}};
    };

    class GVAR(TrailSmoke): GVAR(TrailSmoke_Large) {
        size[] = {0.2, 0.5, 0.9, 1.3};
    };

    // Impacts: a burst of a fifth of a second
    class GVAR(Dust): GVAR(base) {
        interval = 0.015;
        lifeTime = 2.5;
        lifeTimeVar = 0.8;
        positionVar[] = {0.3, 0.1, 0.3};
        moveVelocity[] = {0, 1.2, 0};
        moveVelocityVar[] = {1.8, 0.8, 1.8};
        rubbing = 0.3;
        size[] = {0.4, 1.4, 2.2, 2.8};
        sizeVar = 0.3;
        color[] = {{0.42, 0.36, 0.28, 0.4}, {0.42, 0.36, 0.28, 0.25}, {0.45, 0.4, 0.32, 0.1}, {0.45, 0.4, 0.32, 0}};
    };

    class GVAR(Dust_Small): GVAR(Dust) {
        size[] = {0.25, 0.8, 1.2, 1.6};
    };

    class GVAR(Sparks): GVAR(base) {
        interval = 0.01;
        particleFSIndex = 13;
        particleFSFrameCount = 2;
        lifeTime = 1.2;
        lifeTimeVar = 0.5;
        moveVelocity[] = {0, 4, 0};
        moveVelocityVar[] = {4, 2, 4};
        weight = 5;
        rubbing = 0.05;
        size[] = {0.06, 0.05, 0};
        sizeVar = 0.03;
        color[] = {{1, 0.4, 0.1, -6}, {1, 0.3, 0.1, -5}, {1, 0.2, 0.1, -3}};
        animationSpeed[] = {1000};
    };

    // Trail of a meteor: about 200 m of flames, about 160 at once. Not added to the sky like the other flames, because that turns pink
    // by day. They glow by their emissive colour instead
    class GVAR(TrailFire_Meteor): GVAR(TrailFire_Large) {
        interval = 0.01;
        lifeTime = 1.6;
        lifeTimeVar = 0.3;
        positionVar[] = {0.3, 0.3, 0.3};
        size[] = {4, 2.8, 1};
        color[] = {{1, 0.6, 0.25, 1}, {1, 0.45, 0.15, 0.9}, {1, 0.3, 0.1, 0}};
        emissiveColor[] = {{30, 14, 4, 1}, {25, 9, 2, 1}, {10, 2, 0.5, 0}};
    };

    class GVAR(TrailFire_Meteor_Large): GVAR(TrailFire_Meteor) {
        lifeTime = 2.4;
        lifeTimeVar = 0.5;
        positionVar[] = {0.8, 0.8, 0.8};
        size[] = {8, 5.5, 2};
    };

    // and a line of smoke that stays in the sky for a while, about 300 at once
    class GVAR(TrailSmoke_Meteor): GVAR(TrailSmoke_Large) {
        interval = 0.02;
        lifeTime = 6;
        lifeTimeVar = 1;
        size[] = {1.2, 2.5, 4, 5};
    };

    class GVAR(TrailSmoke_Meteor_Large): GVAR(TrailSmoke_Meteor) {
        interval = 0.025;
        lifeTime = 12;
        lifeTimeVar = 2;
        size[] = {3, 7, 11, 14};
    };

    // Impact of a meteor
    class GVAR(Fireball): GVAR(TrailFire_Large) {
        interval = 0.006;
        particleFSLoop = 0;
        lifeTime = 0.9;
        lifeTimeVar = 0.3;
        positionVar[] = {1, 0.5, 1};
        moveVelocity[] = {0, 5, 0};
        moveVelocityVar[] = {5, 4, 5};
        rubbing = 0.3;
        size[] = {2, 5, 6};
        sizeVar = 0.3;
        color[] = {{1, 0.6, 0.25, 1}, {1, 0.45, 0.15, 0.9}, {1, 0.3, 0.1, 0}};
        emissiveColor[] = {{30, 14, 4, 1}, {25, 9, 2, 1}, {10, 2, 0.5, 0}};
    };

    class GVAR(Fireball_Large): GVAR(Fireball) {
        interval = 0.004;
        lifeTime = 1.8;
        lifeTimeVar = 0.6;
        positionVar[] = {2.5, 1, 2.5};
        moveVelocity[] = {0, 11, 0};
        moveVelocityVar[] = {11, 8, 11};
        size[] = {5, 12, 15};
    };

    class GVAR(Dust_Meteor): GVAR(Dust) {
        interval = 0.005;
        lifeTime = 6;
        lifeTimeVar = 2;
        positionVar[] = {1, 0.3, 1};
        moveVelocity[] = {0, 7, 0};
        moveVelocityVar[] = {6, 5, 6};
        size[] = {1.5, 5, 8, 10};
    };

    class GVAR(Dust_Meteor_Large): GVAR(Dust_Meteor) {
        interval = 0.003;
        lifeTime = 14;
        lifeTimeVar = 4;
        positionVar[] = {2.5, 0.5, 2.5};
        moveVelocity[] = {0, 14, 0};
        moveVelocityVar[] = {13, 10, 13};
        size[] = {4, 12, 20, 26};
    };

    class GVAR(Sparks_Meteor): GVAR(Sparks) {
        interval = 0.002;
        lifeTime = 2.5;
        lifeTimeVar = 1;
        moveVelocity[] = {0, 14, 0};
        moveVelocityVar[] = {12, 8, 12};
        size[] = {0.16, 0.12, 0};
        sizeVar = 0.06;
    };

    // Armageddon: larger and brighter flames, about 130 at once, and dark smoke, about 130. See storm_sfx_debris_fnc_createSources
    // for "_Day": an emissive colour has a limit and looks dull by day. A colour above 1 gets brighter with the daylight
    class GVAR(TrailFire_Armageddon): GVAR(TrailFire_Meteor) {
        interval = 0.015;
        lifeTime = 2;
        positionVar[] = {0.6, 0.6, 0.6};
        size[] = {7, 5, 1.8};
        emissiveColor[] = {{120, 50, 12, 1}, {90, 28, 5, 1}, {20, 4, 0.8, 0}};
    };

    class GVAR(TrailFire_Armageddon_Day): GVAR(TrailFire_Armageddon) {
        color[] = {{120, 42, 8, 1}, {95, 25, 4, 0.9}, {45, 9, 1.2, 0}};
        emissiveColor[] = {{0, 0, 0, 0}};
    };

    class GVAR(TrailFire_Armageddon_Large): GVAR(TrailFire_Meteor_Large) {
        emissiveColor[] = {{120, 50, 12, 1}, {90, 28, 5, 1}, {20, 4, 0.8, 0}};
    };
    class GVAR(TrailFire_Armageddon_Large_Day): GVAR(TrailFire_Armageddon_Large) {
        color[] = {{120, 42, 8, 1}, {95, 25, 4, 0.9}, {45, 9, 1.2, 0}};
        emissiveColor[] = {{0, 0, 0, 0}};
    };

    class GVAR(TrailSmoke_Armageddon): GVAR(TrailSmoke_Meteor) {
        interval = 0.045;
        lifeTime = 6;
        size[] = {8, 12, 15, 18};
        color[] = {{0.07, 0.06, 0.05, 0.45}, {0.09, 0.08, 0.07, 0.35}, {0.12, 0.1, 0.09, 0.15}, {0.12, 0.1, 0.09, 0}};
    };

    class GVAR(Fireball_Armageddon): GVAR(Fireball) {
        interval = 0.005;
        lifeTime = 1.4;
        lifeTimeVar = 0.5;
        positionVar[] = {1.8, 0.8, 1.8};
        moveVelocity[] = {0, 8, 0};
        moveVelocityVar[] = {8, 6, 8};
        size[] = {3.5, 9, 11};
        emissiveColor[] = {{120, 50, 12, 1}, {90, 28, 5, 1}, {20, 4, 0.8, 0}};
    };

    class GVAR(Fireball_Armageddon_Day): GVAR(Fireball_Armageddon) {
        color[] = {{120, 42, 8, 1}, {95, 25, 4, 0.9}, {45, 9, 1.2, 0}};
        emissiveColor[] = {{0, 0, 0, 0}};
    };

    class GVAR(Fireball_Armageddon_Large): GVAR(Fireball_Large) {
        emissiveColor[] = {{120, 50, 12, 1}, {90, 28, 5, 1}, {20, 4, 0.8, 0}};
    };
    class GVAR(Fireball_Armageddon_Large_Day): GVAR(Fireball_Armageddon_Large) {
        color[] = {{120, 42, 8, 1}, {95, 25, 4, 0.9}, {45, 9, 1.2, 0}};
        emissiveColor[] = {{0, 0, 0, 0}};
    };

    // a dark cloud that stays above the impact
    class GVAR(Smoke_Armageddon): GVAR(Dust_Meteor) {
        interval = 0.012;
        lifeTime = 11;
        lifeTimeVar = 3;
        moveVelocity[] = {0, 10, 0};
        moveVelocityVar[] = {8, 7, 8};
        size[] = {3, 9, 14, 18};
        color[] = {{0.1, 0.08, 0.07, 0.7}, {0.1, 0.09, 0.08, 0.5}, {0.13, 0.12, 0.11, 0.25}, {0.13, 0.12, 0.11, 0}};
    };

    class GVAR(Smoke_Armageddon_Large): GVAR(Smoke_Armageddon) {
        interval = 0.007;
        lifeTime = 18;
        positionVar[] = {2.5, 0.5, 2.5};
        moveVelocity[] = {0, 16, 0};
        moveVelocityVar[] = {14, 11, 14};
        size[] = {5, 15, 25, 34};
    };

    // Where a meteor comes out of the clouds: they light up from behind and are torn open. It also hides that its way starts there
    class GVAR(CloudGlow): GVAR(base) {
        interval = 0.025;
        lifeTime = 2.2;
        lifeTimeVar = 0.6;
        positionVar[] = {18, 8, 18};
        moveVelocityVar[] = {3, 1, 3};
        weight = 1.27;
        size[] = {25, 60, 80};
        sizeVar = 0.4;
        color[] = {{1, 0.5, 0.2, 0.35}, {1, 0.4, 0.15, 0.2}, {1, 0.25, 0.1, 0}};
        emissiveColor[] = {{40, 15, 3, 1}, {20, 6, 1, 1}, {3, 0.5, 0, 0}};
    };

    class GVAR(CloudTear): GVAR(CloudGlow) {
        interval = 0.05;
        lifeTime = 7;
        lifeTimeVar = 2;
        positionVar[] = {25, 8, 25};
        moveVelocityVar[] = {6, 2, 6};
        size[] = {30, 60, 85, 100};
        color[] = {{0.15, 0.12, 0.11, 0}, {0.15, 0.12, 0.11, 0.35}, {0.15, 0.13, 0.12, 0.2}, {0.15, 0.13, 0.12, 0}};
        emissiveColor[] = {{0, 0, 0, 0}};
    };

    class GVAR(CloudGlow_Large): GVAR(CloudGlow) {
        interval = 0.015;
        lifeTime = 3.5;
        positionVar[] = {40, 15, 40};
        size[] = {50, 120, 160};
    };

    class GVAR(CloudTear_Large): GVAR(CloudTear) {
        interval = 0.02;
        lifeTime = 14;
        positionVar[] = {50, 15, 50};
        size[] = {60, 120, 170, 200};
    };

    class GVAR(CloudGlow_Day): GVAR(CloudGlow) {
        color[] = {{70, 24, 4, 0.35}, {45, 12, 1.8, 0.2}, {18, 3.5, 0.4, 0}};
        emissiveColor[] = {{0, 0, 0, 0}};
    };
    class GVAR(CloudGlow_Large_Day): GVAR(CloudGlow_Large) {
        color[] = {{70, 24, 4, 0.35}, {45, 12, 1.8, 0.2}, {18, 3.5, 0.4, 0}};
        emissiveColor[] = {{0, 0, 0, 0}};
    };

    // Burning wreckage: a hot white head and an orange tail, about 110 flames at once, and grey smoke, about 160. See above for "_Day"
    class GVAR(TrailFire_Wreck): GVAR(TrailFire_Meteor) {
        interval = 0.015;
        lifeTime = 1.6;
        positionVar[] = {0.4, 0.4, 0.4};
        size[] = {3.5, 2.6, 0.9};
        color[] = {{1, 0.8, 0.5, 1}, {1, 0.5, 0.18, 0.9}, {1, 0.3, 0.1, 0}};
        emissiveColor[] = {{120, 80, 35, 1}, {90, 32, 7, 1}, {20, 4, 0.8, 0}};
    };
    class GVAR(TrailFire_Wreck_Day): GVAR(TrailFire_Wreck) {
        color[] = {{120, 75, 30, 1}, {95, 30, 6, 0.9}, {45, 9, 1.2, 0}};
        emissiveColor[] = {{0, 0, 0, 0}};
    };

    class GVAR(TrailFire_Wreck_Large): GVAR(TrailFire_Wreck) {
        lifeTime = 2.4;
        lifeTimeVar = 0.5;
        positionVar[] = {0.9, 0.9, 0.9};
        size[] = {7, 5, 1.8};
    };
    class GVAR(TrailFire_Wreck_Large_Day): GVAR(TrailFire_Wreck_Large) {
        color[] = {{120, 75, 30, 1}, {95, 30, 6, 0.9}, {45, 9, 1.2, 0}};
        emissiveColor[] = {{0, 0, 0, 0}};
    };

    // around the whole station or rocket, about 450 at once. Much larger than the object itself, which is 3 km away at first
    class GVAR(TrailFire_Whole): GVAR(TrailFire_Wreck_Large) {
        interval = 0.01;
        lifeTime = 4.5;
        positionVar[] = {7, 7, 7};
        size[] = {38, 26, 8};
    };
    class GVAR(TrailFire_Whole_Day): GVAR(TrailFire_Whole) {
        color[] = {{120, 75, 30, 1}, {95, 30, 6, 0.9}, {45, 9, 1.2, 0}};
        emissiveColor[] = {{0, 0, 0, 0}};
    };

    // small parts that burn up in the air
    class GVAR(TrailFire_Burning): GVAR(TrailFire_Wreck) {
        interval = 0.02;
        lifeTime = 1;
        positionVar[] = {0.2, 0.2, 0.2};
        size[] = {2.4, 1.6, 0.5};
    };
    class GVAR(TrailFire_Burning_Day): GVAR(TrailFire_Burning) {
        color[] = {{120, 75, 30, 1}, {95, 30, 6, 0.9}, {45, 9, 1.2, 0}};
        emissiveColor[] = {{0, 0, 0, 0}};
    };

    class GVAR(TrailSmoke_Wreck): GVAR(TrailSmoke_Meteor) {
        interval = 0.05;
        lifeTime = 8;
        size[] = {1.5, 3.5, 5.5, 7};
        color[] = {{0.3, 0.29, 0.28, 0.45}, {0.35, 0.34, 0.33, 0.3}, {0.4, 0.39, 0.38, 0.12}, {0.4, 0.39, 0.38, 0}};
    };
    class GVAR(TrailSmoke_Wreck_Large): GVAR(TrailSmoke_Wreck) {
        lifeTime = 14;
        lifeTimeVar = 2;
        size[] = {4, 8, 12, 15};
    };

    // the break-up in the sky, in all directions
    class GVAR(BreakUp): GVAR(Fireball_Large) {
        interval = 0.002;
        lifeTime = 3;
        lifeTimeVar = 1;
        positionVar[] = {14, 14, 14};
        moveVelocity[] = {0, 0, 0};
        moveVelocityVar[] = {48, 48, 48};
        rubbing = 0.2;
        size[] = {28, 66, 85};
        color[] = {{1, 0.8, 0.5, 1}, {1, 0.5, 0.18, 0.9}, {1, 0.3, 0.1, 0}};
        emissiveColor[] = {{120, 80, 35, 1}, {90, 32, 7, 1}, {20, 4, 0.8, 0}};
    };
    class GVAR(BreakUp_Day): GVAR(BreakUp) {
        color[] = {{120, 75, 30, 1}, {95, 30, 6, 0.9}, {45, 9, 1.2, 0}};
        emissiveColor[] = {{0, 0, 0, 0}};
    };
    class GVAR(BreakUp_Sparks): GVAR(Sparks_Meteor) {
        interval = 0.001;
        lifeTime = 6;
        lifeTimeVar = 2;
        positionVar[] = {8, 8, 8};
        moveVelocity[] = {0, 0, 0};
        moveVelocityVar[] = {95, 75, 95};
        size[] = {4, 3, 0};
        sizeVar = 1.5;
    };
    class GVAR(BreakUp_Smoke): GVAR(TrailSmoke_Wreck_Large) {
        interval = 0.008;
        lifeTime = 18;
        lifeTimeVar = 4;
        positionVar[] = {16, 16, 16};
        moveVelocityVar[] = {24, 18, 24};
        rubbing = 0.2;
        size[] = {28, 60, 85, 100};
    };

    // bits of a hailstone
    class GVAR(Ice): GVAR(Sparks) {
        lifeTime = 0.5;
        lifeTimeVar = 0.2;
        moveVelocity[] = {0, 1.5, 0};
        moveVelocityVar[] = {1.5, 0.8, 1.5};
        size[] = {0.05, 0.04, 0.03};
        color[] = {{0.85, 0.9, 0.95, 0.9}, {0.85, 0.9, 0.95, 0.8}, {0.85, 0.9, 0.95, 0}};
    };

    // on water instead of the other two
    class GVAR(Splash): GVAR(base) {
        interval = 0.01;
        lifeTime = 1.2;
        lifeTimeVar = 0.3;
        positionVar[] = {0.2, 0, 0.2};
        moveVelocity[] = {0, 5, 0};
        moveVelocityVar[] = {1, 2, 1};
        weight = 4;
        size[] = {0.3, 0.9, 1.4};
        color[] = {{0.85, 0.9, 0.95, 0.5}, {0.85, 0.9, 0.95, 0.3}, {0.85, 0.9, 0.95, 0}};
    };
};
