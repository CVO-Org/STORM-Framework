// Root classes of the framework. They are empty here: effect addons add their effects and effect presets,
// the presets addon adds the storms. See docs/DESIGN.md for all entries.

// One class per effect, only from mods
// class particle {
//     runOn = "client";        // "server", "client" or "all"
//     onApply = "";            // functions of the effect
//     onUpdate = "";           // optional
//     onRemove = "";
//     property = "particles";  // its name in a storm. What it looks like there:
//                              // - by default the name of one effect preset:  weather = "";
//     stackable = 1;           // - optional, a list of effect presets:       particles[] = {};
//     types[] = {};            // - optional, a class with one per type:      class postProcessing { blur = ""; };
//     defaultPreset = "";      // optional, for a storm that only changes entries: fog_viewDistance = 30;
//     inEveryStorm = 1;        // optional, a storm that doesn't name the property uses defaultPreset. Not with types[]
//     slot = "";               // optional default for all presets of the effect
//     getWarnings = "";        // optional
// };
class CfgStorm_Effects {};

// Flat list of presets for all effects, from mods and missions
// class storm_core_particle_base {
//     scope = 0;               // 0: base class, 2: usable
//     effect = "particle";     // class in CfgStorm_Effects
//     slot = "";               // optional, overrides the default of the effect
//     signal = "wind";         // optional, if the effect has ENTRY_SIGNAL: the effect follows a value of the world, see storm_core_fnc_getSignal
//     signalMin = 4;           // values of the signal at which the intensity is 0 and 1
//     signalMax = 15;
// };
class CfgStorm_EffectPresets {};

// Flat list of storms, from mods and missions. All values are those at intensity 1. A class of the mission is laid over the storm of a mod
// with the same name
// class Sandstorm {
//     scope = 2;                       // 0: base class, 2: usable
//     displayName = "";
//     description = "";
//     fog_viewDistance = 30;           // <property>_<entry>: changes one entry of the effect preset
//     particles[] = {};
//     particles_coef = 1;              // <property>_coef: how strong the effect is compared with the rest, 0 to 1.5
//     class modifiers {
//         class LessFog {              // the same properties, laid over the storm if it is chosen
//             displayName = "";
//             description = "";
//             fog_viewDistance = 100;
//         };
//     };
// };
class CfgStorms {};
