// Particles: dust, sand, snow, leaves around the player. What one particle looks like is in CfgCloudlets.hpp.
class storm_core_particle_base;

class mytag_particle_RedDust: storm_core_particle_base {
    scope = 2;

    cloudlet = "mytag_cloudlet_RedDust";    // class in CfgCloudlets.hpp, or one of any loaded mod
    // Seconds between two particles. Lower means more particles, and fewer frames per second.
    // Particles at the same time: life time / interval. Here 30 / 0.01 = 3,000. Keep a whole storm below about 15,000
    interval = 0.01;

    leadTime = 5;           // particles start where the player will be in 5 seconds
    windTime = 2;           // and so many seconds of wind in front of them
    height = 2;             // metres above the player

    // More values, all optional: nothing below an intensity (intensityStart), only near the ground (altitudeMax), only while
    // it rains (needsRain), other particles at night or in a building. See class storm_core_particle_base in the addon core_particle
};
