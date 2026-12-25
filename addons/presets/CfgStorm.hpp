// The storms that come with the mod. How to add own ones in a mission: extras\examples\description.ext
class CfgStorm_Presets {
    // One class per effect. A value is reached at intensity 1, coef makes an effect weaker than the rest of the storm.
    // All particle presets of a storm together: at most about 15,000 live particles, see "Particle limit" in extras\design\DESIGN.md
    class GVAR(base) {
        scope = 0;                                  // 0: base class, 2: usable
        displayName = "";                           // name in the lists of the modules

        class weather  { presets[] = {}; coef = 1; };
        class fog      { presets[] = {}; coef = 1; };
        class particle { presets[] = {}; coef = 1; };
        class sound    { presets[] = {}; coef = 1; };
        class post     { presets[] = {}; coef = 1; };
        class ai_skill { presets[] = {}; coef = 1; };
    };


    // --- Sand and dust: about 6,300 particles
    class GVAR(Sandstorm): GVAR(base) {
        scope = 2;
        displayName = CSTRING(Sandstorm);

        class weather: weather   { presets[] = {QEGVAR(fx_weather,Sandstorm)}; };
        class fog: fog           { presets[] = {QEGVAR(fx_weather,fog_Dynamic_40)}; };
        class particle: particle { presets[] = {QEGVAR(fx_particle,Branches_Light), QEGVAR(fx_particle,Dust_35), QEGVAR(fx_particle,Dust_100)}; };
        class sound: sound       { presets[] = {QEGVAR(fx_sound,WindLong), QEGVAR(fx_sound,WindBursts), QEGVAR(fx_sound,Gusts)}; };
        class post: post         { presets[] = {QEGVAR(fx_post,CC_Mars_Storm), QEGVAR(fx_post,FG_Storm), QEGVAR(fx_post,DB_20)}; };
        class ai_skill: ai_skill { presets[] = {QEGVAR(sfx_skill,reducedVisibility)}; coef = 1; };
        class blink              { presets[] = {QEGVAR(sfx_blink,Sand)}; coef = 1; };
        class leaves             { presets[] = {QEGVAR(sfx_leaves,Storm)}; coef = 0.5; };
        class debris             { presets[] = {QEGVAR(sfx_debris,Debris)}; coef = 0.3; };
    };

    class GVAR(Sandstorm_Light): GVAR(Sandstorm) {
        displayName = CSTRING(Sandstorm_Light);
        class post: post         { presets[] = {QEGVAR(fx_post,CC_01), QEGVAR(fx_post,FG_Storm), QEGVAR(fx_post,DB_20)}; };
        class blink: blink       { coef = 0.6; };
        class leaves: leaves     { coef = 0.3; };
        class debris: debris     { coef = 0.15; };
    };

    class GVAR(Duststorm_Green): GVAR(Sandstorm) {
        displayName = CSTRING(Duststorm_Green);
        class post: post         { presets[] = {QEGVAR(fx_post,CC_Alias), QEGVAR(fx_post,FG_Storm), QEGVAR(fx_post,DB_20)}; };
    };


    // --- Snow: about 12,000 particles
    class GVAR(SnowStorm): GVAR(base) {
        scope = 2;
        displayName = CSTRING(SnowStorm);

        class weather: weather   { presets[] = {QEGVAR(fx_weather,SnowStorm)}; };
        class fog: fog           { presets[] = {QEGVAR(fx_weather,fog_Dynamic_40)}; };
        class particle: particle { presets[] = {QEGVAR(fx_particle,Snow)}; };
        class sound: sound       { presets[] = {QEGVAR(fx_sound,WindLong), QEGVAR(fx_sound,WindBursts), QEGVAR(fx_sound,Gusts)}; };
        class post: post         { presets[] = {QEGVAR(fx_post,CC_ColdSnow), QEGVAR(fx_post,FG_Storm_10), QEGVAR(fx_post,DB_15)}; };
        class ai_skill: ai_skill { presets[] = {QEGVAR(sfx_skill,reducedVisibility)}; coef = 1; };
        class blink              { presets[] = {QEGVAR(sfx_blink,Snow)}; coef = 1; };
    };

    class GVAR(SnowStorm_lessFog): GVAR(SnowStorm) {
        displayName = CSTRING(SnowStorm_lessFog);
        class fog: fog           { presets[] = {QEGVAR(fx_weather,fog_Dynamic_20)}; };
    };

    class GVAR(SnowStorm_Bleak): GVAR(SnowStorm) {
        displayName = CSTRING(SnowStorm_Bleak);
        class post: post         { presets[] = {QEGVAR(fx_post,CC_ColdSnow_Bleak), QEGVAR(fx_post,FG_Storm_10), QEGVAR(fx_post,DB_20)}; };
    };

    class GVAR(SnowStorm_Calm): GVAR(SnowStorm) {
        displayName = CSTRING(SnowStorm_Calm);
        class weather: weather   { presets[] = {QEGVAR(fx_weather,SnowStorm_Calm)}; };
        class sound: sound       { coef = 0.3; };
        class blink: blink       { coef = 0.3; };
    };

    class GVAR(SnowStorm_Calm_Bleak): GVAR(SnowStorm_Calm) {
        displayName = CSTRING(SnowStorm_Calm_Bleak);
        class post: post         { presets[] = {QEGVAR(fx_post,CC_ColdSnow_Bleak), QEGVAR(fx_post,FG_Storm), QEGVAR(fx_post,DB_20)}; };
    };

    #include "CfgStorm_More.hpp"
};
