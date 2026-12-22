    // Included at the end of CfgCloudlets: classes with STORM's own textures, for the presets in CfgStorm_Own.hpp.
    // Not tested in game yet. extras\textures has the scripts that made the texture and the model.

    // Sand band: a long, torn streak of sand that the wind carries over the ground, about knee high.
    // data\sand_bands_ca.paa has 4 x 4 bands. For now each class takes the first picture of one row, and the preset
    // uses four sources. Not tested yet: whether a class can take another picture of the row, or a random one.
    class GVAR(Sand_Band_Own): GVAR(base) {
        particleShape = QPATHTOF(data\sand_bands.p3d);
        particleType = "Billboard";
        particleFSNtieth = 4;
        particleFSIndex = 0;
        particleFSFrameCount = 1;
        particleFSLoop = 0;

        lifeTime = 2;
        lifeTimeVar = 0.3;

        // the band is in the middle of the picture, so the middle of the particle is the height of the band.
        // A small area: in the first pictures 25 m around the source spread them too thin to be seen
        position[] = {0, 0.9, 0};
        positionVar[] = {12, 0.4, 12};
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

        // thinner than at first: large bands on top of each other made one brown layer over the ground
        size[] = {2, 2.5, 3};
        sizeVar = 0.3;
        // the texture is grey 200 with alpha up to 0.58, so the game shows about 0.78 times this colour and about
        // half this alpha. With alpha 0.3 and the colour of the haze, the bands couldn't be seen at all. Darker than
        // the ground and the haze, so they stand out
        color[] = {{0.42, 0.33, 0.23, 0}, {0.42, 0.33, 0.23, 0.6}, {0.42, 0.33, 0.23, 0.5}, {0.42, 0.33, 0.23, 0}};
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
    // "Haze" in extras\design\PARTICLES.md, part 3, made much stronger after the first pictures. data\clouds_ca.paa has 4 x 4 clouds, one row per class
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
        // the texture is grey 200 with alpha up to 0.6. With alpha 0.1 the clouds couldn't be seen at all, with 0.75 and
        // a dark colour they looked like smoke against the sky. Lighter, close to the colour of the haze
        color[] = {{0.72, 0.6, 0.46, 0}, {0.72, 0.6, 0.46, 0.45}, {0.72, 0.6, 0.46, 0.4}, {0.72, 0.6, 0.46, 0}};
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
