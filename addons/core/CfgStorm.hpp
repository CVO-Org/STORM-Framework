// Root classes of the framework. They are empty here: effect addons add their effects and effect presets,
// the presets addon adds the storms. See extras/design/DESIGN.md for all entries.

// One class per effect, only from mods
// class particle {
//     runOn = "client";        // "server", "client" or "all"
//     onApply = "";            // functions of the effect
//     onUpdate = "";           // optional
//     onRemove = "";
//     slot = "";               // optional default for all presets of the effect
//     getWarnings = "";        // optional
// };
class CfgStorm_Effects {};

// Flat list of presets for all effects, from mods and missions
// class storm_fx_particle_base {
//     scope = 0;               // 0: base class, 2: usable
//     effect = "particle";     // class in CfgStorm_Effects
//     slot = "";               // optional, overrides the default of the effect
// };
class CfgStorm_EffectPresets {};

// Flat list of storms, from mods and missions. One sub class per effect, named like the effect
// class storm_presets_base {
//     scope = 0;               // 0: base class, 2: usable
//     displayName = "";
//     class particle { presets[] = {}; coef = 1; };
// };
class CfgStorm_Presets {};
