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

class CfgStorms {
    #include "cfg_weather_storms.hpp"

    // mptest_client, mptest_all and mptest_server are the properties of the fake effects
    class mptest_storm_A {
        scope = 2;
        // no birds, which every storm would have: the scenario knows every slot of this storm
        avifauna = "";
        mptest_client[] = {"mptest_fx_OnlyA", "mptest_fx_Both"};
        mptest_all[] = {"mptest_fx_All"};
        mptest_server[] = {"mptest_fx_Server"};
        mptest_server_coef = 0.5;
    };
    class mptest_storm_B: mptest_storm_A {
        mptest_client[] = {"mptest_fx_Both", "mptest_fx_OnlyB"};
    };

    // the real effect, see fn_scenarioSkill.sqf
    class mptest_storm_Skill {
        scope = 2;
        ai_skill = "storm_fx_skill_reducedVisibility";
    };
    class mptest_storm_Lightning {
        scope = 2;
        lightning[] = {"mptest_fx_Lightning"};
    };
    class mptest_storm_Debris {
        scope = 2;
        debris[] = {"mptest_fx_Debris"};
    };
    // only what every storm has: it drives the birds away, see fn_scenarioBirds.sqf
    class mptest_storm_Birds {
        scope = 2;
        mptest_server[] = {"mptest_fx_Server"};
    };
};
