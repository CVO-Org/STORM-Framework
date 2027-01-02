// The effect presets that belong to no single effect: particles, looks and sounds for the engines core_particle, core_post and core_sound.
// The base classes with all values are in the CfgStorm.hpp of the engines. Presets for one effect are in its add-on
class CfgStorm_EffectPresets {
    class EGVAR(core_particle,base);
    class EGVAR(core_post,Exposure_base);
    class EGVAR(core_post,CC_base);
    class EGVAR(core_post,FG_base);
    class EGVAR(core_post,DB_base);
    class EGVAR(core_sound,base);

    #include "effects\particle.hpp"
    #include "effects\particle_More.hpp"
    #include "effects\particle_Sand.hpp"
    #include "effects\particle_Own.hpp"
    #include "effects\post.hpp"
    #include "effects\post_More.hpp"
    #include "effects\sound.hpp"
};
