// The feedback scenario, listed under Scenarios. "hemtt launch feedback" opens the same folder in the editor
class CfgMissions {
    class Missions {
        class GVAR(Scenario) {
            briefingName = CSTRING(scenario);
            overviewText = CSTRING(scenario_desc);
            author = ECSTRING(main,author);
            // without the leading backslash of QPATHTOF, as in the editor
            directory = "zrn\storm\addons\feedback\missions\StormFeedback.Altis";
        };
    };
};
