// The scenarios of the add-on, listed under Scenarios. Both start on Altis, other terrains are loaded from them
class CfgMissions {
    class Missions {
        // The preset editor (#141)
        class GVAR(editor_Scenario) {
            briefingName = CSTRING(editor_scenario);
            // without the leading backslash of QPATHTOF, as in the test of 2026-12-22
            directory = "zrn\storm\addons\dev\missions\StormEditor.Altis";
        };
        // The feedback scenario. "hemtt launch feedback" opens the same folder in the editor
        class GVAR(feedback_Scenario) {
            briefingName = CSTRING(feedback_scenario);
            overviewText = CSTRING(feedback_scenario_desc);
            author = ECSTRING(main,author);
            directory = "zrn\storm\addons\dev\missions\StormFeedback.Altis";
        };
    };
};
