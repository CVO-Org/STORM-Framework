    // Included at the end of CfgCloudlets: classes with STORM's own textures, for the presets in CfgStorm_Own.hpp.
    // extras\textures has the scripts that made the textures and the models.
    // Each sheet has 4 x 4 pictures. For now each class takes the first picture of one row, and a preset uses four
    // classes. A night class must keep the particleShape and particleFSNtieth of its day class: setParticleClass
    // doesn't change particleFSNtieth on a source that already exists.

    // Sand streak: a long, thin, torn streak of sand that the wind carries over the ground, about knee high.
    // The source stands still for a moment (holdTime in CfgStorm_Own.hpp), so the wind draws a line of streaks
    class GVAR(Sand_Band_Own): GVAR(base) {
        particleShape = QPATHTOF(data\sand_bands.p3d);
        particleType = "Billboard";
        particleFSNtieth = 4;
        particleFSIndex = 0;
        particleFSFrameCount = 1;
        particleFSLoop = 0;

        lifeTime = 4.5;
        lifeTimeVar = 0.8;

        position[] = {0, 0, 0};
        positionVar[] = {0.3, 0.08, 0.3};
        moveVelocity[] = {0, 0, 0};
        moveVelocityVar[] = {0.5, 0, 0.5};
        circleRadius = 0;
        circleVelocity[] = {0, 0, 0};

        // no turning: the streak stays level
        angle = 0;
        angleVar = 0;
        rotationVelocity = 0;
        rotationVelocityVar = 0;

        // as heavy as the air, and carried by the wind faster than the clouds
        weight = 1.275;
        volume = 1;
        rubbing = 5;

        size[] = {1.5, 2.5, 3.2, 4, 4.5};
        sizeVar = 0.5;
        // the texture is grey 200 with alpha up to 0.75. Bright like dry sand: darker than the ground, it looked like
        // dirty patches. Invisible at the start, so a new streak doesn't pop up
        color[] = {{0.8, 0.68, 0.5, 0}, {0.86, 0.73, 0.53, 1}, {0.86, 0.73, 0.53, 0.9}, {0.86, 0.73, 0.53, 0.5}, {0.8, 0.68, 0.5, 0}};
        colorVar[] = {0.03, 0.03, 0.03, 0.1};
        animationSpeed[] = {1};
    };
    class GVAR(Sand_Band_Own_2): GVAR(Sand_Band_Own) {
        particleFSIndex = 1;
    };
    class GVAR(Sand_Band_Own_3): GVAR(Sand_Band_Own) {
        particleFSIndex = 2;
    };
    class GVAR(Sand_Band_Own_4): GVAR(Sand_Band_Own) {
        particleFSIndex = 3;
    };

    // at night: lamps light up the whole particle, so darker and fainter
    class GVAR(Sand_Band_Own_Night): GVAR(Sand_Band_Own) {
        color[] = {{0.3, 0.25, 0.18, 0}, {0.36, 0.3, 0.21, 0.9}, {0.36, 0.3, 0.21, 0.75}, {0.36, 0.3, 0.21, 0.4}, {0.3, 0.25, 0.18, 0}};
        colorVar[] = {0.02, 0.02, 0.02, 0.05};
    };
    class GVAR(Sand_Band_Own_2_Night): GVAR(Sand_Band_Own_Night) {
        particleFSIndex = 1;
    };
    class GVAR(Sand_Band_Own_3_Night): GVAR(Sand_Band_Own_Night) {
        particleFSIndex = 2;
    };
    class GVAR(Sand_Band_Own_4_Night): GVAR(Sand_Band_Own_Night) {
        particleFSIndex = 3;
    };

    // the same in white, for blown snow
    class GVAR(Snow_Band_Own): GVAR(Sand_Band_Own) {
        color[] = {{0.93, 0.96, 1, 0}, {0.97, 0.99, 1, 1}, {0.97, 0.99, 1, 0.9}, {0.97, 0.99, 1, 0.5}, {0.93, 0.96, 1, 0}};
    };
    class GVAR(Snow_Band_Own_2): GVAR(Sand_Band_Own_2) {
        color[] = {{0.93, 0.96, 1, 0}, {0.97, 0.99, 1, 1}, {0.97, 0.99, 1, 0.9}, {0.97, 0.99, 1, 0.5}, {0.93, 0.96, 1, 0}};
    };
    class GVAR(Snow_Band_Own_3): GVAR(Sand_Band_Own_3) {
        color[] = {{0.93, 0.96, 1, 0}, {0.97, 0.99, 1, 1}, {0.97, 0.99, 1, 0.9}, {0.97, 0.99, 1, 0.5}, {0.93, 0.96, 1, 0}};
    };
    class GVAR(Snow_Band_Own_4): GVAR(Sand_Band_Own_4) {
        color[] = {{0.93, 0.96, 1, 0}, {0.97, 0.99, 1, 1}, {0.97, 0.99, 1, 0.9}, {0.97, 0.99, 1, 0.5}, {0.93, 0.96, 1, 0}};
    };
    class GVAR(Snow_Band_Own_Night): GVAR(Sand_Band_Own_Night) {
        color[] = {{0.34, 0.36, 0.4, 0}, {0.42, 0.45, 0.5, 0.9}, {0.42, 0.45, 0.5, 0.75}, {0.42, 0.45, 0.5, 0.4}, {0.34, 0.36, 0.4, 0}};
    };
    class GVAR(Snow_Band_Own_2_Night): GVAR(Sand_Band_Own_2_Night) {
        color[] = {{0.34, 0.36, 0.4, 0}, {0.42, 0.45, 0.5, 0.9}, {0.42, 0.45, 0.5, 0.75}, {0.42, 0.45, 0.5, 0.4}, {0.34, 0.36, 0.4, 0}};
    };
    class GVAR(Snow_Band_Own_3_Night): GVAR(Sand_Band_Own_3_Night) {
        color[] = {{0.34, 0.36, 0.4, 0}, {0.42, 0.45, 0.5, 0.9}, {0.42, 0.45, 0.5, 0.75}, {0.42, 0.45, 0.5, 0.4}, {0.34, 0.36, 0.4, 0}};
    };
    class GVAR(Snow_Band_Own_4_Night): GVAR(Sand_Band_Own_4_Night) {
        color[] = {{0.34, 0.36, 0.4, 0}, {0.42, 0.45, 0.5, 0.9}, {0.42, 0.45, 0.5, 0.75}, {0.42, 0.45, 0.5, 0.4}, {0.34, 0.36, 0.4, 0}};
    };

    // TRIAL, to be removed: larger ones
    class GVAR(Snow_Band_Own_Big): GVAR(Snow_Band_Own) {
        size[] = {3, 5, 7, 8.5, 10};
        sizeVar = 1;
    };
    class GVAR(Snow_Band_Own_2_Big): GVAR(Snow_Band_Own_2) {
        size[] = {3, 5, 7, 8.5, 10};
        sizeVar = 1;
    };
    class GVAR(Snow_Band_Own_3_Big): GVAR(Snow_Band_Own_3) {
        size[] = {3, 5, 7, 8.5, 10};
        sizeVar = 1;
    };
    class GVAR(Snow_Band_Own_4_Big): GVAR(Snow_Band_Own_4) {
        size[] = {3, 5, 7, 8.5, 10};
        sizeVar = 1;
    };
    class GVAR(Sand_Band_Own_Big): GVAR(Sand_Band_Own) {
        size[] = {3, 5, 7, 8.5, 10};
        sizeVar = 1;
    };
    class GVAR(Sand_Band_Own_2_Big): GVAR(Sand_Band_Own_2) {
        size[] = {3, 5, 7, 8.5, 10};
        sizeVar = 1;
    };
    class GVAR(Sand_Band_Own_3_Big): GVAR(Sand_Band_Own_3) {
        size[] = {3, 5, 7, 8.5, 10};
        sizeVar = 1;
    };
    class GVAR(Sand_Band_Own_4_Big): GVAR(Sand_Band_Own_4) {
        size[] = {3, 5, 7, 8.5, 10};
        sizeVar = 1;
    };

    // only for the close-up picture in tools\pictures\particles: the band class with its shape and picture
    // settings unchanged, but dark, not see-through and standing still, so one picture or the whole sheet is clear
    class GVAR(Sand_Band_Own_Check): GVAR(Sand_Band_Own) {
        lifeTime = 20;
        lifeTimeVar = 0;
        position[] = {0, 0, 0};
        positionVar[] = {0, 0, 0};
        moveVelocityVar[] = {0, 0, 0};
        rubbing = 0;
        size[] = {2};
        sizeVar = 0;
        color[] = {{0.25, 0.2, 0.15, 1}};
        colorVar[] = {0, 0, 0, 0};
    };


    // Soft cloud: a soft, uneven cloud of dust without painted light, as haze around the player. Started from
    // "Haze" in extras\design\PARTICLES.md, part 3
    class GVAR(Dust_Cloud_Own): GVAR(base) {
        particleShape = QPATHTOF(data\clouds.p3d);
        particleType = "Billboard";
        particleFSNtieth = 4;
        particleFSIndex = 0;
        particleFSFrameCount = 1;
        particleFSLoop = 0;

        lifeTime = 6;
        lifeTimeVar = 2;

        position[] = {0, 2.5, 0};
        positionVar[] = {15, 2, 15};
        moveVelocity[] = {0, 0, 0};
        moveVelocityVar[] = {0.5, 0.2, 0.5};
        circleRadius = 0;
        circleVelocity[] = {0, 0, 0};

        // clouds may turn slowly, and every one starts at another angle
        angle = 0;
        angleVar = 360;
        rotationVelocity = 1;
        rotationVelocityVar = 20;

        weight = 1.28;
        volume = 1;
        rubbing = 0.5;

        size[] = {4, 6, 8, 9};
        sizeVar = 1;
        // the texture is grey 200 with alpha up to 0.6. Alpha 0.75 and dark looked like smoke against the sky,
        // alpha 0.45 in the colour of the haze could hardly be seen by day, and 0.55 in a darker colour was still a
        // bit like dark smoke. Alpha 0.55 close to the colour of the haze
        color[] = {{0.64, 0.53, 0.4, 0}, {0.64, 0.53, 0.4, 0.55}, {0.64, 0.53, 0.4, 0.5}, {0.64, 0.53, 0.4, 0}};
        colorVar[] = {0.03, 0.03, 0.03, 0.03};
        animationSpeed[] = {1};
    };
    class GVAR(Dust_Cloud_Own_2): GVAR(Dust_Cloud_Own) {
        particleFSIndex = 1;
    };
    class GVAR(Dust_Cloud_Own_3): GVAR(Dust_Cloud_Own) {
        particleFSIndex = 2;
    };
    class GVAR(Dust_Cloud_Own_4): GVAR(Dust_Cloud_Own) {
        particleFSIndex = 3;
    };

    // at night: the look of the third round, lit by the lamps it was soft dust. Same picture as by day
    class GVAR(Dust_Cloud_Own_Night): GVAR(Dust_Cloud_Own) {
        color[] = {{0.72, 0.6, 0.46, 0}, {0.72, 0.6, 0.46, 0.45}, {0.72, 0.6, 0.46, 0.4}, {0.72, 0.6, 0.46, 0}};
        colorVar[] = {0.03, 0.03, 0.03, 0.02};
    };
    class GVAR(Dust_Cloud_Own_2_Night): GVAR(Dust_Cloud_Own_Night) {
        particleFSIndex = 1;
    };
    class GVAR(Dust_Cloud_Own_3_Night): GVAR(Dust_Cloud_Own_Night) {
        particleFSIndex = 2;
    };
    class GVAR(Dust_Cloud_Own_4_Night): GVAR(Dust_Cloud_Own_Night) {
        particleFSIndex = 3;
    };
