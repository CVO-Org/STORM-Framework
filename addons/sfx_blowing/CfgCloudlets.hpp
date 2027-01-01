// What a single streak looks like and how it moves. How many there are and where they start: see CfgStorm.hpp.
// The models in data have STORM's own textures. extras\textures has the scripts that made both.

class CfgCloudlets {
    // All vectors are {x, up, y}, not {x, y, up}
    class EGVAR(fx_particle,base);

    // Sand streak: a long, thin, torn streak of sand that the wind carries just above the ground.
    // The source stands still for a moment (burstTime in CfgStorm.hpp), so the wind draws a line of streaks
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
