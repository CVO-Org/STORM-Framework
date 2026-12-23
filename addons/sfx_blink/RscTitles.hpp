class RscText;

class RscTitles {
    // Two eyelids, one from the top and one from the bottom. A blink closes them, squinting keeps them a bit closed.
    // The game removes the layer after this time, also if a script error stops the blink or the timer. Every blink frame
    // and every run of the timer shows it again while it is needed, so it has to be longer than TICK and MAX_DURATION
    class GVAR(Lids) {
        idd = -1;
        duration = 2;
        fadeIn = 0;
        fadeOut = 0;
        onLoad = QUOTE(uiNamespace setVariable [ARR_2(QQGVAR(display),_this select 0)]; [] call FUNC(drawLids));

        class controls {
            class Top: RscText {
                idc = 1;
                x = "safeZoneXAbs";
                y = "safeZoneY";
                w = "safeZoneWAbs";
                h = 0;
                colorBackground[] = {0, 0, 0, 0};
            };
            class Bottom: Top {
                idc = 2;
                y = "safeZoneY + safeZoneH";
            };
        };
    };
};
