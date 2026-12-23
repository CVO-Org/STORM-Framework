// The editor scenario, listed under Scenarios. It starts on Altis, other terrains are loaded from it (#141)
class CfgMissions {
    class Missions {
        class GVAR(Scenario) {
            briefingName = CSTRING(scenario);
            // without the leading backslash of QPATHTOF, as in the test of 2026-12-22
            directory = "zrn\storm\addons\editor\missions\StormEditor.Altis";
        };
    };
};
