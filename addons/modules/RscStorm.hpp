// Dialog of the storm module in Zeus. The frame, the title and the buttons are those of the game
class RscText;
class RscCombo;
class RscEdit;
class RscListBox;
class RscXSliderH;
class RscControlsGroupNoScrollbars;
class ctrlToolbox;

class RscDisplayAttributes {
    class Controls {
        class Background;
        class Title;
        class Content;
        class ButtonOK;
        class ButtonCancel;
    };
};

class GVAR(RscStorm): RscDisplayAttributes {
    onLoad = QUOTE(_this call FUNC(zeusLoad));
    onUnload = QUOTE(_this call FUNC(zeusUnload));

    class Controls: Controls {
        class Background: Background {};
        class Title: Title {};
        class Content: Content {
            class Controls {
                class Storm: RscControlsGroupNoScrollbars {
                    idc = IDC_STORM_GROUP;
                    x = 0;
                    y = 0;
                    w = QUOTE(ZEUS_W(26));
                    h = QUOTE(ZEUS_H(15.3));

                    class controls {
                        class ActionLabel: RscText {
                            idc = -1;
                            text = CSTRING(action);
                            tooltip = CSTRING(action_desc);
                            x = 0;
                            y = 0;
                            w = QUOTE(ZEUS_W(10));
                            h = QUOTE(ZEUS_H(1));
                            colorBackground[] = {0, 0, 0, 0.5};
                        };
                        class Action: ctrlToolbox {
                            idc = IDC_STORM_ACTION;
                            x = QUOTE(ZEUS_W(10.1));
                            y = 0;
                            w = QUOTE(ZEUS_W(15.9));
                            h = QUOTE(ZEUS_H(1));
                            rows = 1;
                            columns = 2;
                            strings[] = {CSTRING(action_start), CSTRING(action_stop)};
                            onToolBoxSelChanged = QUOTE([ctrlParent (_this select 0)] call FUNC(zeusUpdate));
                        };

                        class PresetLabel: ActionLabel {
                            text = CSTRING(preset);
                            tooltip = CSTRING(preset_desc);
                            y = QUOTE(ZEUS_H(1.1));
                        };
                        class Preset: RscCombo {
                            idc = IDC_STORM_PRESET;
                            x = QUOTE(ZEUS_W(10.1));
                            y = QUOTE(ZEUS_H(1.1));
                            w = QUOTE(ZEUS_W(15.9));
                            h = QUOTE(ZEUS_H(1));
                        };

                        // a check mark per modifier of the storm, see storm_modules_fnc_initModifiers
                        class ModifiersLabel: ActionLabel {
                            text = CSTRING(modifiers);
                            tooltip = CSTRING(modifiers_desc);
                            y = QUOTE(ZEUS_H(2.2));
                            h = QUOTE(ZEUS_H(4.3));
                        };
                        class Modifiers: RscListBox {
                            idc = IDC_STORM_MODIFIERS;
                            x = QUOTE(ZEUS_W(10.1));
                            y = QUOTE(ZEUS_H(2.2));
                            w = QUOTE(ZEUS_W(15.9));
                            h = QUOTE(ZEUS_H(4.3));
                            rowHeight = QUOTE(ZEUS_H(1));
                        };

                        class DurationLabel: ActionLabel {
                            text = CSTRING(duration_minutes);
                            tooltip = CSTRING(duration_desc);
                            y = QUOTE(ZEUS_H(6.6));
                        };
                        class Duration: RscXSliderH {
                            idc = IDC_STORM_DURATION;
                            x = QUOTE(ZEUS_W(10.1));
                            y = QUOTE(ZEUS_H(6.6));
                            w = QUOTE(ZEUS_W(13.3));
                            h = QUOTE(ZEUS_H(1));
                            sliderRange[] = {0, 60};
                        };
                        class DurationEdit: RscEdit {
                            idc = IDC_STORM_DURATION_EDIT;
                            x = QUOTE(ZEUS_W(23.5));
                            y = QUOTE(ZEUS_H(6.6));
                            w = QUOTE(ZEUS_W(2.5));
                            h = QUOTE(ZEUS_H(1));
                            colorBackground[] = {0, 0, 0, 0.5};
                        };

                        class IntensityLabel: ActionLabel {
                            text = CSTRING(intensity_percent);
                            tooltip = CSTRING(intensity_desc);
                            y = QUOTE(ZEUS_H(7.7));
                        };
                        class Intensity: Duration {
                            idc = IDC_STORM_INTENSITY;
                            y = QUOTE(ZEUS_H(7.7));
                            sliderRange[] = {0, 100};
                        };
                        class IntensityEdit: DurationEdit {
                            idc = IDC_STORM_INTENSITY_EDIT;
                            y = QUOTE(ZEUS_H(7.7));
                        };

                        class WeatherLabel: ActionLabel {
                            text = CSTRING(effect_Weather);
                            tooltip = CSTRING(effect_desc);
                            y = QUOTE(ZEUS_H(8.8));
                        };
                        class Weather: Preset {
                            idc = IDC_STORM_WEATHER;
                            y = QUOTE(ZEUS_H(8.8));
                        };

                        class WindLabel: ActionLabel {
                            text = CSTRING(effect_Wind);
                            tooltip = CSTRING(effect_desc);
                            y = QUOTE(ZEUS_H(9.9));
                        };
                        class Wind: Preset {
                            idc = IDC_STORM_WIND;
                            y = QUOTE(ZEUS_H(9.9));
                        };

                        class FogLabel: ActionLabel {
                            text = CSTRING(effect_Fog);
                            tooltip = CSTRING(effect_desc);
                            y = QUOTE(ZEUS_H(11.0));
                        };
                        class Fog: Preset {
                            idc = IDC_STORM_FOG;
                            y = QUOTE(ZEUS_H(11.0));
                        };

                        class ViewDistanceLabel: ActionLabel {
                            text = CSTRING(value_ViewDistance);
                            tooltip = CSTRING(viewDistance_desc);
                            y = QUOTE(ZEUS_H(12.1));
                        };
                        class ViewDistance: DurationEdit {
                            idc = IDC_STORM_VIEW_DISTANCE;
                            x = QUOTE(ZEUS_W(10.1));
                            y = QUOTE(ZEUS_H(12.1));
                            w = QUOTE(ZEUS_W(15.9));
                        };

                        class AiSkillLabel: ActionLabel {
                            text = CSTRING(effect_AiSkill);
                            tooltip = CSTRING(effect_desc);
                            y = QUOTE(ZEUS_H(13.2));
                        };
                        class AiSkill: Preset {
                            idc = IDC_STORM_AI_SKILL;
                            y = QUOTE(ZEUS_H(13.2));
                        };

                        class LightningLabel: ActionLabel {
                            text = CSTRING(effect_Lightning);
                            tooltip = CSTRING(effect_Lightning_desc);
                            y = QUOTE(ZEUS_H(14.3));
                        };
                        class Lightning: Preset {
                            idc = IDC_STORM_LIGHTNING;
                            y = QUOTE(ZEUS_H(14.3));
                        };
                    };
                };
            };
        };
        class ButtonOK: ButtonOK {
            // returns true, so the game doesn't close the dialog by itself
            onButtonClick = QUOTE(_this call FUNC(zeusConfirm));
        };
        class ButtonCancel: ButtonCancel {};
    };
};
