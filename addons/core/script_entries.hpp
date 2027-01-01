// Definitions of the entries of effect presets, for CfgStorm_Effects >> <effect> >> entries.
// Include it at the top of the CfgStorm.hpp of an effect addon:
//     #include "\zrn\storm\addons\core\script_entries.hpp"
// Every entry that a preset of the effect has needs a definition, except effect, slot and scope. See "Types and limits of the values"
// in docs\DESIGN.md and storm_core_fnc_checkEntry.
// The texts are in the stringtable of the addon: STR_<prefix>_<addon>_entry_<NAME> and STR_<prefix>_<addon>_entry_<NAME>_desc

#define ENTRY_TEXTS(NAME) \
        displayName = CSTRING(DOUBLES(entry,NAME)); \
        tooltip = CSTRING(TRIPLES(entry,NAME,desc))

// a number from MIN to MAX. UNIT is shown after the value, "" for none
#define ENTRY_NUMBER(NAME,MIN,MAX,STEP,UNIT) \
    class NAME { \
        type = "number"; \
        min = MIN; \
        max = MAX; \
        step = STEP; \
        unit = UNIT; \
        ENTRY_TEXTS(NAME); \
    }

// the same, for a range from tiny to huge: the slider of the editor has fine steps for small numbers and large ones for large numbers
#define ENTRY_NUMBER_LOG(NAME,MIN,MAX,STEP,UNIT) \
    class NAME { \
        type = "number"; \
        min = MIN; \
        max = MAX; \
        step = STEP; \
        unit = UNIT; \
        scale = "log"; \
        ENTRY_TEXTS(NAME); \
    }

// the same, and "" for "not set"
#define ENTRY_NUMBER_EMPTY(NAME,MIN,MAX,STEP,UNIT) \
    class NAME { \
        type = "number"; \
        min = MIN; \
        max = MAX; \
        step = STEP; \
        unit = UNIT; \
        allowEmpty = 1; \
        ENTRY_TEXTS(NAME); \
    }

// 0 or 1
#define ENTRY_BOOL(NAME) \
    class NAME { \
        type = "bool"; \
        ENTRY_TEXTS(NAME); \
    }

// COUNT numbers, each from MIN to MAX
#define ENTRY_ARRAY(NAME,COUNT,MIN,MAX,STEP) \
    class NAME { \
        type = "array"; \
        count = COUNT; \
        min = MIN; \
        max = MAX; \
        step = STEP; \
        ENTRY_TEXTS(NAME); \
    }

// [r, g, b] or with ALPHA = 1 [r, g, b, a], each from 0 to 1
#define ENTRY_COLOR(NAME,ALPHA) \
    class NAME { \
        type = "color"; \
        alpha = ALPHA; \
        ENTRY_TEXTS(NAME); \
    }

// for an effect that can follow a value of the world, with or without a storm: signal, signalMin and signalMax. The wind is the only signal
// so far, so the limits are in m/s. The texts are in the stringtable of core, also for effects of other mods
#define ENTRY_SIGNAL_NUMBER(NAME) \
    class NAME { \
        type = "number"; \
        min = 0; \
        max = 60; \
        step = 0.5; \
        unit = "m/s"; \
        displayName = QUOTE(DOUBLES($STR_storm_core_entry,NAME)); \
        tooltip = QUOTE(TRIPLES($STR_storm_core_entry,NAME,desc)); \
    }
#define ENTRY_SIGNAL \
    class signal { \
        type = "enum"; \
        values[] = {"", "wind"}; \
        displayName = "$STR_storm_core_entry_signal"; \
        tooltip = "$STR_storm_core_entry_signal_desc"; \
    }; \
    ENTRY_SIGNAL_NUMBER(signalMin); \
    ENTRY_SIGNAL_NUMBER(signalMax)

// an entry that can't be changed: in modules, the editor and storm_core_fnc_addEffectPreset. The type is still checked in the autotest
#define ENTRY_FIXED(NAME,TYPE) \
    class NAME { \
        type = TYPE; \
        fixed = 1; \
    }
