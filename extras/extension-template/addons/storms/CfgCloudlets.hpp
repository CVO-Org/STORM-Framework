// What one particle looks like and how it moves. effects\particle.hpp uses these classes.
// This one is the dust of STORM in another colour. All values: https://community.bistudio.com/wiki/Arma_3:_Particle_Effects
class CfgCloudlets {
    class storm_fx_particle_Dust_50;

    class mytag_cloudlet_RedDust: storm_fx_particle_Dust_50 {
        // red, green, blue and how solid it is, from the start of its life to the end
        color[] = {
            {0.6,  0.35, 0.25, 0.01},
            {0.6,  0.35, 0.25, 0.05},
            {0.85, 0.5,  0.35, 0.08},
            {0.85, 0.5,  0.35, 0.1},
            {0.85, 0.5,  0.35, 0.08},
            {0.6,  0.35, 0.25, 0.05},
            {0.6,  0.35, 0.25, 0}
        };
    };
};
