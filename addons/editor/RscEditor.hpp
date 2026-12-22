// Dialog of the preset editor. Step 3 of #141: the storm area. Effects, time and place and the library follow
class RscText;
class RscStructuredText;
class RscCombo;
class RscEdit;
class RscXSliderH;
class RscCheckBox;
class RscButtonMenu;

class GVAR(Dialog) {
    idd = IDD_EDITOR;
    movingEnable = 0;
    onLoad = QUOTE(_this call FUNC(onLoad));
    onUnload = QUOTE(_this call FUNC(onUnload));

    class ControlsBackground {
        class Background: RscText {
            idc = -1;
            x = QUOTE(EDITOR_X(0));
            y = QUOTE(EDITOR_Y(0));
            w = QUOTE(EDITOR_W(EDITOR_COLUMNS));
            h = QUOTE(EDITOR_H(EDITOR_ROWS));
            colorBackground[] = {0.08, 0.09, 0.1, 0.92};
        };
        class Title: RscText {
            idc = -1;
            text = CSTRING(title);
            x = QUOTE(EDITOR_X(0));
            y = QUOTE(EDITOR_Y(0));
            w = QUOTE(EDITOR_W(EDITOR_COLUMNS));
            h = QUOTE(EDITOR_H(1.2));
            colorBackground[] = {"(profilenamespace getvariable ['GUI_BCG_RGB_R',0.13])", "(profilenamespace getvariable ['GUI_BCG_RGB_G',0.54])", "(profilenamespace getvariable ['GUI_BCG_RGB_B',0.21])", 1};
        };
    };

    class Controls {
        class BaseLabel: RscText {
            idc = -1;
            text = CSTRING(base);
            tooltip = CSTRING(base_desc);
            x = QUOTE(EDITOR_X(0.5));
            y = QUOTE(EDITOR_Y(1.7));
            w = QUOTE(EDITOR_W(6));
            h = QUOTE(EDITOR_H(1));
        };
        class Base: RscCombo {
            idc = IDC_EDITOR_BASE;
            x = QUOTE(EDITOR_X(6.5));
            y = QUOTE(EDITOR_Y(1.7));
            w = QUOTE(EDITOR_W(11));
            h = QUOTE(EDITOR_H(1));
            onLBSelChanged = QUOTE([ARR_2('base',(_this select 0) lbData (_this select 1))] call FUNC(changed));
        };

        class NameLabel: BaseLabel {
            text = CSTRING(name);
            tooltip = CSTRING(name_desc);
            y = QUOTE(EDITOR_Y(2.9));
        };
        class Name: RscEdit {
            idc = IDC_EDITOR_NAME;
            x = QUOTE(EDITOR_X(6.5));
            y = QUOTE(EDITOR_Y(2.9));
            w = QUOTE(EDITOR_W(11));
            h = QUOTE(EDITOR_H(1));
            colorBackground[] = {0, 0, 0, 0.5};
            onKillFocus = QUOTE([ARR_2('name',ctrlText (_this select 0))] call FUNC(changed));
        };

        class IntensityLabel: BaseLabel {
            text = CSTRING(intensity);
            tooltip = CSTRING(intensity_desc);
            y = QUOTE(EDITOR_Y(4.1));
        };
        class Intensity: RscXSliderH {
            idc = IDC_EDITOR_INTENSITY;
            x = QUOTE(EDITOR_X(6.5));
            y = QUOTE(EDITOR_Y(4.1));
            w = QUOTE(EDITOR_W(8.5));
            h = QUOTE(EDITOR_H(1));
            sliderRange[] = {0, 1};
            sliderStep = 0.05;
            lineSize = 0.05;
            onSliderPosChanged = QUOTE([ARR_2('intensity',(round ((_this select 1) * 20)) / 20)] call FUNC(changed));
        };
        class IntensityText: RscText {
            idc = IDC_EDITOR_INTENSITY_TEXT;
            style = 1;
            x = QUOTE(EDITOR_X(15.2));
            y = QUOTE(EDITOR_Y(4.1));
            w = QUOTE(EDITOR_W(2.3));
            h = QUOTE(EDITOR_H(1));
        };

        class DurationLabel: BaseLabel {
            text = CSTRING(duration);
            tooltip = CSTRING(duration_desc);
            y = QUOTE(EDITOR_Y(5.3));
        };
        class Duration: Name {
            idc = IDC_EDITOR_DURATION;
            w = QUOTE(EDITOR_W(4));
            y = QUOTE(EDITOR_Y(5.3));
            onKillFocus = QUOTE([ARR_2('duration',ctrlText (_this select 0))] call FUNC(changed));
        };

        class Live: RscCheckBox {
            idc = IDC_EDITOR_LIVE;
            x = QUOTE(EDITOR_X(0.5));
            y = QUOTE(EDITOR_Y(6.6));
            w = QUOTE(EDITOR_W(1));
            h = QUOTE(EDITOR_H(1));
            tooltip = CSTRING(live_desc);
            onCheckedChanged = QUOTE([ARR_2('live',(_this select 1) isEqualTo 1)] call FUNC(changed));
        };
        class LiveLabel: BaseLabel {
            text = CSTRING(live);
            tooltip = CSTRING(live_desc);
            x = QUOTE(EDITOR_X(1.6));
            y = QUOTE(EDITOR_Y(6.6));
            w = QUOTE(EDITOR_W(15.9));
        };

        class Start: RscButtonMenu {
            idc = IDC_EDITOR_START;
            text = CSTRING(start);
            tooltip = CSTRING(start_desc);
            x = QUOTE(EDITOR_X(0.5));
            y = QUOTE(EDITOR_Y(8));
            w = QUOTE(EDITOR_W(5.5));
            h = QUOTE(EDITOR_H(1));
            onButtonClick = QUOTE(['start'] call FUNC(request));
        };
        class Apply: Start {
            idc = IDC_EDITOR_APPLY;
            text = CSTRING(apply);
            tooltip = CSTRING(apply_desc);
            x = QUOTE(EDITOR_X(6.25));
            onButtonClick = QUOTE(['apply'] call FUNC(request));
        };
        class Stop: Start {
            idc = IDC_EDITOR_STOP;
            text = CSTRING(stop);
            tooltip = CSTRING(stop_desc);
            x = QUOTE(EDITOR_X(12));
            onButtonClick = QUOTE(['stop'] call FUNC(request));
        };

        class StatusLabel: BaseLabel {
            text = CSTRING(status);
            y = QUOTE(EDITOR_Y(9.5));
            w = QUOTE(EDITOR_W(17));
        };
        class Status: RscStructuredText {
            idc = IDC_EDITOR_STATUS;
            x = QUOTE(EDITOR_X(0.5));
            y = QUOTE(EDITOR_Y(10.5));
            w = QUOTE(EDITOR_W(17));
            h = QUOTE(EDITOR_H(2.2));
            colorBackground[] = {0, 0, 0, 0.4};
        };
        class Warnings: Status {
            idc = IDC_EDITOR_WARNINGS;
            y = QUOTE(EDITOR_Y(12.9));
            h = QUOTE(EDITOR_H(4.6));
            colorBackground[] = {0.17, 0.14, 0.09, 0.6};
        };

        class Close: Start {
            idc = 2;
            text = CSTRING(close);
            tooltip = CSTRING(close_desc);
            x = QUOTE(EDITOR_X(12));
            y = QUOTE(EDITOR_Y(17.8));
            onButtonClick = "";
        };
    };
};
