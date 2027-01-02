// What a single streak looks like and how it moves. How many there are and where they start: see CfgStorm.hpp.
// The models in data have STORM's own textures. extras\textures has the scripts that made both.

class CfgCloudlets {
    // All vectors are {x, up, y}, not {x, y, up}
    class EGVAR(core_particle,base);
    class EGVAR(core_particle,Cloud_base);

    // Sand streak: a long, thin, torn streak of sand that flies just above the ground.
    // The source stands still for a moment (burstTime in CfgStorm.hpp), so the streaks that fly off make a band
    class GVAR(SandStreamers): EGVAR(core_particle,base) {
        // a flat 3D object that lies along the wind. As a billboard it turned with the camera, and lay across the view of someone who
        // looked along the wind
        particleShape = QPATHTOF(data\streak_sand_1.p3d);
        particleType = "SpaceObject";
        // storm_fx_blowing_fnc_alignSource takes one of these models for each streak
        GVAR(shapes)[] = {QPATHTOF(data\streak_sand_1.p3d), QPATHTOF(data\streak_sand_2.p3d), QPATHTOF(data\streak_sand_3.p3d), QPATHTOF(data\streak_sand_4.p3d)};
        // colour and see-through come from the material of the model, the game ignores color[] here. The night has models with a darker one
        color[] = {{1, 1, 1, 1}};
        colorVar[] = {0, 0, 0, 0};

        lifeTime = 4.5;
        lifeTimeVar = 0.8;

        position[] = {0, 0, 0};
        positionVar[] = {0.8, 0.02, 0.8};
        // storm_fx_blowing_fnc_alignSource sets the velocity. A random one would push the streaks sideways
        moveVelocity[] = {0, 0, 0};
        moveVelocityVar[] = {0, 0, 0};
        circleRadius = 0;
        circleVelocity[] = {0, 0, 0};

        // no turning: the streak stays level
        angle = 0;
        angleVar = 0;
        rotationVelocity = 0;
        rotationVelocityVar = 0;

        // As heavy as the air, so it floats. And nothing slows it down or takes it along: it keeps the velocity from its start. With
        // rubbing, a streak lies across its way when the wind turns (#275)
        weight = 1.275;
        volume = 1;
        rubbing = 0;

        // metres long. It can't fade in and out, so it grows and shrinks
        size[] = {0, 4, 6, 7, 8, 5, 0};
        sizeVar = 0;                // more than 0, and it would pop up and vanish at that size
        animationSpeed[] = {1};
    };
    class GVAR(SnowStreamers): GVAR(SandStreamers) {
        particleShape = QPATHTOF(data\streak_snow_1.p3d);
        GVAR(shapes)[] = {QPATHTOF(data\streak_snow_1.p3d), QPATHTOF(data\streak_snow_2.p3d), QPATHTOF(data\streak_snow_3.p3d), QPATHTOF(data\streak_snow_4.p3d)};
    };
    class GVAR(SandStreamers_Night): GVAR(SandStreamers) {
        GVAR(shapes)[] = {QPATHTOF(data\streak_sand_night_1.p3d), QPATHTOF(data\streak_sand_night_2.p3d), QPATHTOF(data\streak_sand_night_3.p3d), QPATHTOF(data\streak_sand_night_4.p3d)};
    };
    class GVAR(SnowStreamers_Night): GVAR(SnowStreamers) {
        GVAR(shapes)[] = {QPATHTOF(data\streak_snow_night_1.p3d), QPATHTOF(data\streak_snow_night_2.p3d), QPATHTOF(data\streak_snow_night_3.p3d), QPATHTOF(data\streak_snow_night_4.p3d)};
    };


    // Plume: a source stands still for a moment (burstTime in CfgStorm.hpp), and the wind takes the particles along almost at once. So the
    // cloud is long, and flies past in one piece. The particles start far apart, and are large and faint: close together they make a ball
    // with an edge
    class GVAR(SandPlumes): EGVAR(core_particle,Cloud_base) {
        particleFSFrameCount = 13;
        lifeTime = 4.5;
        lifeTimeVar = 0.8;
        positionVar[] = {4.5, 1.2, 4.5};
        moveVelocityVar[] = {2, 0.5, 2};
        rubbing = 3;
        size[] = {3, 5, 6.5, 7.5, 8};
        sizeVar = 2.5;
        color[] = {{0.5, 0.41, 0.3, 0}, {0.5, 0.41, 0.3, 0.09}, {0.5, 0.41, 0.3, 0.09}, {0.5, 0.41, 0.3, 0.065}, {0.5, 0.41, 0.3, 0}};
        colorVar[] = {0.02, 0.02, 0.02, 0.05};
    };
    class GVAR(SandPlumes_Dark): GVAR(SandPlumes) {
        color[] = {{0.32, 0.25, 0.17, 0}, {0.32, 0.25, 0.17, 0.09}, {0.32, 0.25, 0.17, 0.09}, {0.32, 0.25, 0.17, 0.065}, {0.32, 0.25, 0.17, 0}};
    };
    // above the horizon
    class GVAR(SandPlumes_High): GVAR(SandPlumes) {
        lifeTime = 5.5;
        positionVar[] = {7, 2.5, 7};
        size[] = {5, 8, 11, 12.5, 13.5};
        sizeVar = 4;
        color[] = {{0.52, 0.38, 0.22, 0}, {0.52, 0.38, 0.22, 0.085}, {0.52, 0.38, 0.22, 0.085}, {0.52, 0.38, 0.22, 0.06}, {0.52, 0.38, 0.22, 0}};
    };
    // for all sand plumes
    class GVAR(SandPlumes_Night): GVAR(SandPlumes) {
        particleFSFrameCount = 8;
        size[] = {2, 3.5, 4.5, 5, 5.5};
        sizeVar = 1.5;
        color[] = {{0.2, 0.16, 0.12, 0}, {0.2, 0.16, 0.12, 0.07}, {0.2, 0.16, 0.12, 0.07}, {0.2, 0.16, 0.12, 0.05}, {0.2, 0.16, 0.12, 0}};
        colorVar[] = {0.02, 0.02, 0.02, 0.03};
    };

    class GVAR(SnowPlumes): GVAR(SandPlumes) {
        particleFSFrameCount = 8;
        // As bright as possible, or they are darker than the fog. The game cuts a colour at 1, so with more red than this the blue is lost and
        // the snow looks beige
        color[] = {{0.94, 0.98, 1.04, 0}, {0.94, 0.98, 1.04, 0.045}, {0.94, 0.98, 1.04, 0.045}, {0.94, 0.98, 1.04, 0.03}, {0.94, 0.98, 1.04, 0}};
        colorVar[] = {0.02, 0.02, 0.02, 0.02};
    };
    class GVAR(SnowPlumes_Night): GVAR(SandPlumes_Night) {
        color[] = {{0.28, 0.3, 0.33, 0}, {0.28, 0.3, 0.33, 0.05}, {0.28, 0.3, 0.33, 0.05}, {0.28, 0.3, 0.33, 0.035}, {0.28, 0.3, 0.33, 0}};
    };
};
