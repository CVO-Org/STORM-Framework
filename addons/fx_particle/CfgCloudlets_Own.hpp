    // Included at the end of CfgCloudlets: classes with STORM's own textures, for the presets in CfgStorm_Own.hpp.
    // Not tested in game yet. extras\textures has the scripts that made the texture and the model.

    // Sand band: a long, torn streak of sand that the wind carries over the ground, about knee high.
    // data\sand_bands_ca.paa has 4 x 4 bands. The game can't give each particle a random picture, so each class
    // takes the first picture of one row, and the preset uses four sources.
    class GVAR(Sand_Band_Own): GVAR(base) {
        particleShape = QPATHTOF(data\sand_bands.p3d);
        particleType = "Billboard";
        particleFSNtieth = 4;
        particleFSIndex = 0;
        particleFSFrameCount = 1;
        particleFSLoop = 0;

        lifeTime = 2;
        lifeTimeVar = 0.3;

        // the band is in the middle of the picture, so the middle of the particle is the height of the band
        position[] = {0, 0.9, 0};
        positionVar[] = {25, 0.4, 25};
        moveVelocity[] = {0, 0, 0};
        moveVelocityVar[] = {0.5, 0.1, 0.5};
        circleRadius = 0;
        circleVelocity[] = {0, 0, 0};

        // no turning: the band stays level
        angle = 0;
        angleVar = 0;
        rotationVelocity = 0;
        rotationVelocityVar = 0;

        // as heavy as the air, and carried by the wind
        weight = 1.275;
        volume = 1;
        rubbing = 1;

        size[] = {3, 4.5, 5.5, 6};
        sizeVar = 0.5;
        // the texture is grey 200, so the colour in the game is about 0.78 times this
        color[] = {{0.62, 0.52, 0.4, 0}, {0.62, 0.52, 0.4, 0.3}, {0.62, 0.52, 0.4, 0.25}, {0.62, 0.52, 0.4, 0}};
        colorVar[] = {0.03, 0.03, 0.03, 0.05};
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


    // Soft cloud: a soft, uneven cloud of dust without painted light, as haze in the whole area. The same values
    // as "Haze" in extras\design\PARTICLES.md, part 3. data\clouds_ca.paa has 4 x 4 clouds, one row per class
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
        positionVar[] = {30, 2.5, 30};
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
        // the texture is grey 200, so the colour in the game is about 0.78 times this
        color[] = {{0.6, 0.5, 0.38, 0}, {0.6, 0.5, 0.38, 0.1}, {0.6, 0.5, 0.38, 0.1}, {0.6, 0.5, 0.38, 0}};
        colorVar[] = {0.03, 0.03, 0.03, 0.02};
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
