class Cfg3DEN {
    class Attributes {
        class Default;
        class Title: Default {
            class Controls;
        };
        class Combo: Title {
            class Controls: Controls {
                class Title;
                class Value;
            };
        };

        // List of all storms. The combo box of the game can't show display names of the mission and the mods together
        class GVAR(Preset): Combo {
            attributeLoad = QUOTE([ARR_2(_this controlsGroupCtrl 100,_value)] call FUNC(fillPresets));
            class Controls: Controls {
                class Title: Title {};
                class Value: Value {
                    // without this, the list is empty when several modules are edited at once
                    onLoad = QUOTE([_this select 0] call FUNC(fillPresets));
                };
            };
        };
    };
};
