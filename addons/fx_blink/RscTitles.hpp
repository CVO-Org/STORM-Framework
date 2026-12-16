class RscText;

class RscTitles {
    class GVAR(Blink) {
        idd = -1;
        // The game removes it after this time, also if a script error stops the blink halfway. Longer than MAX_DURATION
        duration = 1.5;
        fadeIn = 0;
        fadeOut = 0;
        onLoad = QUOTE(uiNamespace setVariable [ARR_2(QQGVAR(display),_this select 0)]);

        class controls {
            class Dark: RscText {
                idc = 1;
                x = "safeZoneXAbs";
                y = "safeZoneY";
                w = "safeZoneWAbs";
                h = "safeZoneH";
                colorBackground[] = {0, 0, 0, 0};
            };
        };
    };
};
