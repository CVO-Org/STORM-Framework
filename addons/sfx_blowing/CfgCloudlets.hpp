// What a single streak looks like and how it moves. How many there are and where they start: see CfgStorm.hpp.
// The models in data have STORM's own textures. extras\textures has the scripts that made both.

class CfgCloudlets {
    // All vectors are {x, up, y}, not {x, y, up}
    class EGVAR(fx_particle,base);

    // Sand streak: a long, thin, torn streak of sand that flies just above the ground.
    // The source stands still for a moment (burstTime in CfgStorm.hpp), so the streaks that fly off make a band
    class GVAR(SandStreamers): EGVAR(fx_particle,base) {
        // a flat 3D object that lies along the wind. As a billboard it turned with the camera, and lay across the view of someone who
        // looked along the wind
        particleShape = QPATHTOF(data\streak_sand_1.p3d);
        particleType = "SpaceObject";
        // storm_sfx_blowing_fnc_alignSource takes one of these models for each streak
        GVAR(shapes)[] = {QPATHTOF(data\streak_sand_1.p3d), QPATHTOF(data\streak_sand_2.p3d), QPATHTOF(data\streak_sand_3.p3d), QPATHTOF(data\streak_sand_4.p3d)};
        // colour and see-through come from the material of the model, the game ignores color[] here. The night has models with a darker one
        color[] = {{1, 1, 1, 1}};
        colorVar[] = {0, 0, 0, 0};

        lifeTime = 4.5;
        lifeTimeVar = 0.8;

        position[] = {0, 0, 0};
        positionVar[] = {0.8, 0.02, 0.8};
        // storm_sfx_blowing_fnc_alignSource sets the velocity. A random one would push the streaks sideways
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
};
