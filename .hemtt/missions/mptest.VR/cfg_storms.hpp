// Storms of the scenario, included in description.ext. Their fake effects are in functions\fn_fakeEffects.sqf

class CfgStorm_EffectPresets {
    #include "cfg_weather_effects.hpp"

    class mptest_fx_base {
        scope = 0;
        effect = "mptest_client";
    };
    class mptest_fx_OnlyA: mptest_fx_base  { scope = 2; };
    class mptest_fx_Both: mptest_fx_base   { scope = 2; };
    class mptest_fx_OnlyB: mptest_fx_base  { scope = 2; };
    class mptest_fx_All: mptest_fx_base    { scope = 2; effect = "mptest_all"; };
    class mptest_fx_Server: mptest_fx_base { scope = 2; effect = "mptest_server"; };

    // a strike with nearly every run of the loop, see fn_scenarioLightning.sqf. The other values come from the base class of the mod
    class mptest_fx_Lightning {
        scope = 2;
        effect = "lightning";
        intervalMin = 1;
        intervalMax = 1;
        distanceMin = 100;
        distanceMax = 300;
        attraction = 0;
    };

    // two objects with nearly every run of the loop, see fn_scenarioDebris.sqf
    class mptest_fx_Debris {
        scope = 2;
        effect = "debris";
        objects[] = {{"a3\rocks_f\Stone_small_F.p3d", {}}};
        intervalMin = 1;
        intervalMax = 1;
        distanceMin = 50;
        distanceMax = 300;
        size[] = {0.3, 0.9};
    };
};

class CfgStorm_Presets {
    #include "cfg_weather_storms.hpp"

    class mptest_storm_base {
        scope = 0;
        class mptest_client { presets[] = {}; coef = 1; };
        class mptest_all    { presets[] = {}; coef = 1; };
        class mptest_server { presets[] = {}; coef = 1; };
    };
    class mptest_storm_A: mptest_storm_base {
        scope = 2;
        class mptest_client: mptest_client { presets[] = {"mptest_fx_OnlyA", "mptest_fx_Both"}; };
        class mptest_all: mptest_all       { presets[] = {"mptest_fx_All"}; };
        class mptest_server: mptest_server { presets[] = {"mptest_fx_Server"}; coef = 0.5; };
    };
    class mptest_storm_B: mptest_storm_A {
        class mptest_client: mptest_client { presets[] = {"mptest_fx_Both", "mptest_fx_OnlyB"}; };
    };

    // the real effect, see fn_scenarioSkill.sqf
    class mptest_storm_Skill {
        scope = 2;
        class ai_skill { presets[] = {"storm_sfx_skill_reducedVisibility"}; coef = 1; };
    };
    class mptest_storm_Lightning {
        scope = 2;
        class lightning { presets[] = {"mptest_fx_Lightning"}; coef = 1; };
    };
    class mptest_storm_Debris {
        scope = 2;
        class debris { presets[] = {"mptest_fx_Debris"}; coef = 1; };
    };
};
