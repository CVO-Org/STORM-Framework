// No need to change anything here
class Extended_PreInit_EventHandlers {
    class ADDON {
        init = QUOTE(call COMPILE_FILE(XEH\XEH_preInit));
    };
};

// the pause menu stops the game: don't let it stop in the middle of a blink
class Extended_DisplayLoad_EventHandlers {
    class RscDisplayInterrupt {
        ADDON = QUOTE([true] call FUNC(endBlink));
    };
    class RscDisplayMPInterrupt {
        ADDON = QUOTE([true] call FUNC(endBlink));
    };
};
