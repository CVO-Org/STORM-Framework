class RscText;
class RscPicture;

class RscTitles {
    class GVAR(Failure) {
        idd = -1;
        // The game removes it after this time, also if a script error stops the failure halfway. Longer than MAX_DURATION
        duration = 6;
        fadeIn = 0;
        fadeOut = 0;
        onLoad = QUOTE(uiNamespace setVariable [ARR_2(QQGVAR(display),_this select 0)]);

        // both are invisible until failureFrame shows them
        class controls {
            class Dark: RscText {
                idc = 1;
                x = "safeZoneXAbs";
                y = "safeZoneY";
                w = "safeZoneWAbs";
                h = "safeZoneH";
                colorBackground[] = {0, 0, 0, 0};
            };
            // Calculated by the game, the same picture as in its own RscNoise. Larger than the screen, so that it can jump around
            class Noise: RscPicture {
                idc = 2;
                text = "#(ai,1024,512,9)perlinNoise(256,256,0,1)";
                x = "safeZoneXAbs";
                y = "safeZoneY";
                w = "2 * safeZoneWAbs";
                h = "2 * safeZoneH";
                colorText[] = {1, 1, 1, 0};
            };
        };
    };
};
