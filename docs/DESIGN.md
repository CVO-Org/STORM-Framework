# STORM Framework - Design

Status: draft, 2026-12-16. Target: milestone `0.6 Closed Beta`.

This document describes how the rebuilt framework works. The flow on the server and the clients, the add-ons and the data are shown as pictures in [DIAGRAMS.md](DIAGRAMS.md).

## Goal

A mission maker or Zeus requests a storm with a preset, a duration and an intensity. The framework moves weather, fog, wind, particles, sound, post-processing and AI skill there together, keeps them in sync for everyone including late joiners, and cleans up completely when the storm ends.

### Scope of 0.6
- All effects of the old beta: weather, fog, wind, particles, sound, post-processing, AI skill.
- Cross-fading between storms.
- Missions can bring their own storms and effect presets.
- Return to the weather from before the storm.
- A module to start, change and stop a storm, for Zeus and the Eden editor.
- Lightning strikes near the players (#3), the first special effect.
- Blinking without eye protection (#2).
- Leaves, debris and interference, which were planned for 0.7.
- The [preset editor](#preset-editor-141).

### Not in 0.6
- Keeping the weather of a storm at its end (#74), and the [preview in Eden](#planned-preview-in-eden-106).
- Compatibility with the old beta. Function names, class names and config paths change without shims.

## Principles

1. **One storm at most, with one state owned by the server.** A request during a storm changes that storm. There are no parallel or local storms, because their effects would collide.
2. **Send changes, not progress.** The server sends start values, target values and times once per request. Every machine calculates the current intensity itself from the synchronised `CBA_missionTime`.
3. **CBA events instead of `remoteExec`.**
4. **Intensity 0 means "as before the storm"**, not "zero".
5. **One loop and one cleanup**, in `core`. Effect addons only implement the effect.
6. **No backward compatibility before 1.0** (Zorn, 2026-12-22). While STORM is in alpha and beta, functions, class names, config paths, attributes and saved formats change without shims, fallbacks or migration. A change replaces the old way in the same PR.

## Addons

| Addon | Content |
|---|---|
| `main` | Macros, version, shared strings |
| `core` | Config loading, public functions, state, events, loop, cleanup |
| `core_placement` | Places around the players for effects: groups, choice, list for every client, showing what is near. Used by leaves, fires, streamers, plumes, lightning and debris, and by the fog for who counts as a player, see [Shared placement](#shared-placement) |
| `core_particle` | Particle sources around the player |
| `core_sound` | Plays sounds: steady layers in 2D, single sounds in 3D around the player and at buildings |
| `core_post` | Post-processing |
| `fx_weather` | Overcast, rain, waves, lightning, temperature, wet ground |
| `fx_wind` | Wind and gusts, the sound of the wind that is always there, and the wind sounds for storms, see [Wind](#wind) |
| `fx_fog` | Fog, set by how far one can see in metres, see [Fog](#fog) |
| `fx_lightning` | Lightning strikes near the players |
| `fx_debris` | Falling rocks, flying debris and large hailstones near the players |
| `fx_leafabscission` | Leaves falling from trees near the players, with or without a storm |
| `fx_avifauna` | Flocks of crows in the plants near the players, with or without a storm. They call, and flee from noise and from storms, see [Birds](#birds) |
| `fx_fires` | Fires around the players, on the ground and in plants |
| `fx_blowing` | Sand and snow that the wind blows over the ground near the players: the [streamers](#streamers) and the [plumes](#plumes) |
| `fx_blink` | Blinking of players without eye protection |
| `fx_interference` | Disturbed compass, radios and electronic devices |
| `fx_skill` | AI sub-skills |
| `presets` | The storms that ship with the mod, and the effect presets that belong to no single effect: particles, looks and the sound of hail |
| `modules` | Storm module for Zeus and Eden |
| `dev` | Tools around the framework: the preset editor for mission makers (see [Preset editor](#preset-editor-141)) and the scenario to watch and rate the storms (see [Feedback scenario](#feedback-scenario)). It is part of the stable version, and it runs no code by itself: nothing happens until someone starts a scenario or calls a function (#246) |

The prefix says what an addon is, see [Names](#names): `core_` is an engine, `fx_` an effect. An effect depends on the engines it uses, never on another effect and never on `presets`. The engines do not know any effect or preset by name, and have only the base classes of their presets. Only `presets` depends on all of them. `tools\check-addons.ps1` checks these rules, also on GitHub for every pull request.

## Request flow

```mermaid
flowchart TD
    A[Script or Zeus] -->|storm_core_fnc_request| B[Server event: storm_core_request]
    B --> C{Valid?}
    C -->|no| X[Log the reason, change nothing]
    C -->|yes| D{Storm active?}
    D -->|no| G[Build new state]
    D -->|yes| F[Current intensities become start values]
    F --> G
    G -->|globalEventJIP, fixed JIP ID| H[Event on every machine: storm_core_update]
    H --> I[Apply effects that run on this machine]
    I --> J[Loop: calculate intensity, update effects]
    J --> K{Target 0 reached?}
    K -->|no| J
    K -->|yes| L[Remove the effect]
    L --> M[Server, last effect gone: remove JIP event, clear state]
```

## Public functions

```sqf
// start, change or cross-fade: storm, duration in seconds, intensity 0..1
["Sandstorm", 600, 0.75] call storm_core_fnc_request;

// with modifiers: a name, [name, coefficient], or a HashMap as an unnamed one
["Sandstorm", 600, 0.75, ["Red", ["Thunder", 0.5], createHashMapFromArray [["fog_viewDistance", 60]]]] call storm_core_fnc_request;

// end the storm within 10 minutes
[600] call storm_core_fnc_stop;

// texts about what can't work in time, before the request
["Snowstorm", 600, 0.75] call storm_core_fnc_getWarnings;

// a single lightning strike at a position ASL, with or without a storm. Harmless without the second argument
[getPosASL myTower, "storm_fx_lightning_Lethal"] call storm_fx_lightning_fnc_strike;

// a single object that comes down at a position ASL. Harmless without the second argument
[getPosASL myCar, "storm_fx_debris_Rocks_Dangerous"] call storm_fx_debris_fnc_drop;
```

- All can be called on any machine. `request` and `stop` raise a server event; the server validates and decides.
- Durations are in **seconds**, like the engine commands. The old beta used minutes.
- A request during a running transition is allowed and continues from the current intensity.
- `storm_core_fnc_stop` without an active storm does nothing except write a log line.
- **`init.sqf` and `initServer.sqf`** run while the mission time is still 0. That is too early: the storm would keep the wrong weather for its end, and presets from Eden modules don't exist yet. Requests and stops from there wait until the mission runs, then `storm_core_fnc_handleEarly` handles them in their order.
- A request is rejected with a log line, and changes nothing, if the storm is unknown or a base class, the duration is not a number from 0, the intensity is not a number from 0 to 1, or the modifiers are not an array. The first three arguments are required.
- The optional fourth argument is a list of [modifiers](#modifiers). One that can't be used is skipped with a log line, the storm still starts.
- A duration of 0 changes everything at once.
- Intensity 0 ends the storm, like `storm_core_fnc_stop`.
- A valid storm replaces the running one even if none of its effects can be used. The running storm then fades out, with a log line.
- Presets without config, on the server: `storm_core_fnc_addEffectPreset` for effect presets ([Modules for effect presets](#modules-for-effect-presets)), `storm_core_fnc_addStorm` for storms ([Changed values in the running storm](#changed-values-in-the-running-storm)). `storm_core_fnc_checkEntry` checks a single value against the definition of its entry.
- For own dialogs: `storm_core_fnc_listModifiers` lists the modifiers of a storm, and `storm_core_fnc_getStorm` returns a storm with its modifiers applied.

## State

The server builds one HashMap per request and sends it as the event payload.

| Key | Meaning |
|---|---|
| `revision` | Number of the state, one higher with every request |
| `storm` | Class of the storm, `""` after a stop |
| `timeStart`, `timeEnd` | Transition in `CBA_missionTime` |
| `slots` | HashMap: slot ID -> `[effect, effectPreset, from, to]`. `from` and `to` are 0..1 and already contain the coefficients of the storm and its modifiers |
| `presets` | Only if the storm uses effect presets [that are in no config](#modules-for-effect-presets): name in lower case -> values. Also those that only fade out |

Sending the state inside the event means it cannot arrive later than the event, so no machine has to wait for a second variable.

Details:
- `to` is `request intensity * coefficient`, limited to 0..1. The state doesn't hold the request intensity, the coefficient or the modifiers, so no other machine has to know the rule.
- `CBA_fnc_globalEvent` hands the **same HashMap reference** to local handlers. Every machine keeps its own copy and never changes it. What is active on a machine is kept separately.
- The current intensity of a slot is `linearConversion [timeStart, timeEnd, CBA_missionTime, from, to, true]`, and `to` from `timeEnd` on. It is never stored or broadcast. If the effect preset follows a [signal](#signals), `onUpdate` gets less while the signal is weak.
- A machine ignores a state whose `revision` is not higher than the last one it has seen. A joining machine can get the same state twice, and an update that arrives late can't bring back a storm that has ended. This number is the only thing that stays after a storm.

### Slots

A storm can have **several presets of the same effect type**, for example three particle presets at once. A new storm replaces the whole list.

The state therefore has one entry per active effect preset, called a slot. Its ID decides what happens when a new storm brings another preset of the same type:

| Effect | Slot ID | At the same time | New storm with another preset |
|---|---|---|---|
| `particle` | `particle_<preset>` | Any number | Old one fades out, new one fades in |
| `sound` | `sound_<preset>` | Any number | Same |
| `post` | `post_<type>_<layer>` | One per type and layer, e.g. colour correction + film grain + blur | The engine blends from the old look to the new one |
| `weather` | `weather` | One | Values move from the current ones to the new targets |
| `wind` | `wind` | One | Same |
| `fog` | `fog` | One | Same |
| `ai_skill` | `ai_skill` | One | Same |
| `lightning` | `lightning_<preset>` | Any number | Strikes of the old one get rarer, those of the new one more frequent |
| `debris` | `debris_<preset>` | Any number | Objects of the old one get rarer, those of the new one more frequent |
| `blink` | `blink` | One | The new preset goes on with the running pause |
| `interference` | `interference` | One | The compass changes to the new values |
| `exposure` | `exposure` | One | The darkening moves to the new value |
| `leafabscission` | `leafabscission` | One | The trees are picked by the new preset |
| `fires` | `fires` | One | The fires are picked by the new preset |
| `blowing` | `blowing_<preset>` | Any number | Of several presets with streamers, the one that wants more spots counts. So they change half way |
| `plumes` | `plumes_<preset>` | Any number | The same. `SandPlumes` has twice as many spots as `SnowPlumes`, so they change after two thirds of the way |

- **Stackable:** particles, sounds, lightning strikes, debris, streamers and plumes. Any number of presets can be active together.
- **Exclusive:** weather, wind, fog, AI skill, exposure, blinking, interference, leaves and fires. They change values that exist only once, so two presets would overwrite each other's wind, for example. Post-processing is exclusive per type and layer.

If two effect presets of a storm have the same exclusive slot, for example the same layer of post-processing, the first one is used and the other is skipped with a log line.

An effect preset that is listed under another effect than its own, for example a fog preset in `particles[]`, is also skipped with a log line.

The slot ID comes from the `slot` entry of the effect preset, so `core` doesn't need to know the effects. The effect class can set a default for all its presets. Presets with the same `slot` are exclusive. Without any entry it is `<effect>_<preset>`, which makes the preset stackable.

### Preset change

The server compares the slots of the running storm with those of the new preset:

| Slot is in | Result |
|---|---|
| Both | `from` = current intensity, `to` = new target, effect preset replaced if it is a different one |
| New only | `from` = 0, `to` = new target |
| Old only | `from` = current intensity, `to` = 0, removed when it gets there |

- A slot whose target would be 0 (a coefficient of 0) counts as not in the new storm.
- An old slot that is already at 0 is not part of the new state. Every machine removes an active slot that is missing in the state.
- If another **effect** takes over the slot ID, the old effect is removed at once and the new one starts at 0. This only happens if two effects share a `slot`.

Example for particles, sandstorm at 80 % to snowstorm at 60 %:

| Slot | Sandstorm | Snowstorm | During the transition |
|---|---|---|---|
| `particle_Branches` | yes | no | 0.8 -> 0, then removed |
| `particle_Dust_35` | yes | no | 0.8 -> 0, then removed |
| `particle_Dust_100` | yes | no | 0.8 -> 0, then removed |
| `particle_Snow` | no | yes | 0 -> 0.6 |

After the transition only the list of the new storm is active. A preset that both storms use keeps running without a restart and only changes its intensity, like the wind sounds here.

Stopping a storm is the same operation with an empty new storm. This fixes the known issue of the old beta where effects stayed active after switching storms.

## Events

| Event | Sent with | Purpose |
|---|---|---|
| `storm_core_request` | `CBA_fnc_serverEvent` | A request from any machine |
| `storm_core_stop` | `CBA_fnc_serverEvent` | A stop from any machine. Separate from the request, so an empty storm name is always an error |
| `storm_core_update` | `CBA_fnc_globalEventJIP`, fixed JIP ID | New state for every machine |
| `storm_core_askOvercast`, `storm_core_answerOvercast` | `CBA_fnc_globalEvent`, then `CBA_fnc_serverEvent` | Overcast of the clients for the warning in the log, see [below](#warnings-before-a-transition) |
| `storm_fx_weather_rainParams` | `CBA_fnc_globalEventJIP`, own fixed JIP ID | Switch between rain and snow, see [Rain parameters](#rain-parameters) |
| `storm_fx_weather_localValues` | `CBA_fnc_globalEventJIP`, own fixed JIP ID | Targets of waves, lightning and humidity for the clients, which the engine doesn't synchronise |
| `storm_fx_wind_engineGusts` | `CBA_fnc_globalEventJIP`, own fixed JIP ID | Target of the engine's gusts for every machine, which the engine doesn't synchronise either, see [Gusts](#gusts) |
| `storm_core_placement_changes` | `CBA_fnc_globalEvent` | What is new, changed or gone in a list of places, see [Shared placement](#shared-placement) |
| `storm_core_placement_request`, `storm_core_placement_lists` | `CBA_fnc_serverEvent`, then `CBA_fnc_ownerEvent` | A client that has joined or missed a change asks for the whole lists |
| `storm_core_noise` | `CBA_fnc_localEvent`, on the server | Something loud has happened at a place, for effects that react to it, see below |
| `storm_fx_lightning_strike` | `CBA_fnc_serverEvent` | A single strike, requested on any machine |
| `storm_fx_lightning_show` | `CBA_fnc_globalEvent` | A strike as every player sees it, and what it sets on fire. Not for late joiners, they see the next one |
| `storm_fx_lightning_damage` | `CBA_fnc_targetEvent` | Damage for one unit or vehicle, to the machine where it is local |
| `storm_fx_debris_drop` | `CBA_fnc_serverEvent` | A single object, requested on any machine |
| `storm_fx_debris_show` | `CBA_fnc_globalEvent` | A flight as every player sees it. Not for late joiners, they see the next one |
| `storm_fx_debris_clear` | `CBA_fnc_globalEvent` | A slot has ended, its objects disappear |
| `storm_fx_debris_damage` | `CBA_fnc_targetEvent` | Damage for one unit or vehicle, to the machine where it is local |
| `storm_fx_weather_askRainParams`, `storm_fx_weather_answerRainParams` | `CBA_fnc_targetEvent`, then `CBA_fnc_serverEvent` | A dedicated server asks one client for the rain parameters of the mission |

- The fixed JIP ID means each update overwrites the previous one. A late joiner gets only the latest state.
- Handlers are registered in **preInit**, because CBA replays JIP events one frame after its postInit.
- `CBA_fnc_globalEventJIP` also runs on dedicated servers and headless clients. `runOn` decides which effects a machine handles.
- `CBA_fnc_removeGlobalEventJIP` only affects future joiners. Connected machines end the storm on their own when `to` = 0 is reached.
- Client effects wait until the player unit exists. All effects on a client wait for the mission time of the server: `CBA_missionTime` is -1 until it arrives.
- **`storm_core_noise`** is for an effect that reacts to a bang, like birds that fly up. Effects don't know each other, so the one that is loud raises this event of `core` and the other one listens to it. The arguments are `[position ASL, kind]`, and the kind is a text in lower case. An earthquake has its strength as a third one:

    | Kind | Raised by | When and where |
    |---|---|---|
    | `"lightning"` | `storm_fx_lightning_fnc_handleStrike` | Once per [strike](#lightning-strikes), at the strike, also for a single one without a storm |
    | `"debris"` | `storm_fx_debris_fnc_launch` | Once per object of the [debris](#debris), at the moment and the place where it hits the ground, a roof, a wall or the sea. Also [meteors](#meteors) and the parts of [space debris](#space-debris) |
    | `"earthquake"` | `core` itself, for the Zeus module "Earthquake" of ZEN | Once per player within the radius of the quake, at the place of that player, with the strength 0 to 3. ZEN is optional: `core` only listens to its event `zen_common_earthquake`, which reaches the players and not the server, so the machine of each player sends it on |

    - It only exists on the server, so a listener is registered there. Lightning and debris never come twice. One earthquake comes once for every player who feels it, so a listener counts what arrives within a few seconds as one quake. Nothing in `core` listens to it.
    - The earthquake of the base game (`BIS_fnc_earthquake`) raises nothing: it is local and has no event, and `core` doesn't poll for it.
    - There is one event per strike or impact, also for hail with several stones per second. A listener that does something costly limits itself.
    - No event for debris that burns up or breaks up in the air, and none for an object that disappears in the air because its storm has ended.
    - The distant lightning of the `weather` effect is drawn by every client for itself, so there is no event for it.

This replaces `jipMonitor` and `jipExists` from the old code.

## Effect interface

An effect registers itself in `CfgStorm_Effects`. `core` reads the class and calls the functions. Its presets are in `CfgStorm_EffectPresets`, one flat list for all effects, so missions can import them (see [Presets in missions](#presets-in-missions)).

```cpp
class CfgStorm_Effects {
    class particle {
        runOn = "client";                           // "server", "client" (hasInterface) or "all"
        onApply  = "storm_core_particle_fnc_apply"; // new state for a slot: create or retarget
        onUpdate = "storm_core_particle_fnc_update"; // optional, every loop run with the current intensity
        onRemove = "storm_core_particle_fnc_remove"; // target 0 reached: delete everything
        slot = "";                                  // optional default for all presets, e.g. "fog" for an exclusive effect
        property = "particles";                     // its name in a storm, see "Storms"
        stackable = 1;                              // optional, a storm has a list of its presets
        types[] = {};                               // optional, a storm has a class with one preset per type, like postProcessing
        defaultPreset = "";                         // optional, used if a storm only changes single entries, like fog_viewDistance
        inEveryStorm = 1;                           // optional, a storm that doesn't name the property uses defaultPreset, see "Storms"
        getWarnings = "";                           // optional, see "Warnings before a transition"
        class entries {};                           // type and limits of every entry of its presets, see "Types and limits of the values"
    };
};

class CfgStorm_EffectPresets {
    class storm_core_particle_base {
        scope = 0;                                  // 0: base class, can't be used directly. 2: usable
        effect = "particle";                        // class in CfgStorm_Effects
        slot = "";                                  // optional, overrides the default of the effect
    };
    class storm_presets_Snow: storm_core_particle_base {
        scope = 2;
        cloudlet = "storm_presets_Snow";            // CfgCloudlets class
        /* effect-specific values */
    };
};
```

| Function | Arguments |
|---|---|
| `onApply` | `[slot ID, effect preset, from, to, remaining duration]`. `from` is the intensity at this moment |
| `onUpdate` | `[slot ID, effect preset, current intensity]`, at most what the [signal](#signals) of the preset allows |
| `onRemove` | `[slot ID, effect preset]` |

Rules for effect functions:
- `onApply` can be called at any time for a slot that already exists, also in the middle of a transition.
- `onApply` can be called with another effect preset for a slot that already exists, if the slot is exclusive. There is no `onRemove` in between, so `onApply` replaces what is left of the old preset. `onRemove` gets the preset of the last `onApply`.
- `onApply` can be called late. A joining client gets the current intensity and the remaining duration, not the full one.
- `onUpdate` also runs right after `onApply`, and goes on every second while the storm holds its intensity.
- `onRemove` leaves nothing behind: no objects, handlers or variables. Only the weather baseline may stay until the clouds are back.
- `onRemove` can come without an `onApply` for the way down, after a stop with duration 0. It then has to restore everything itself.
- Presets are only read through the loader function in `core`, never directly from config. Further sources can then be added in one place.
- `onApply` must work with `from` = `to` and a duration of 0, and show the effect at that intensity at once.
- Client effects ask `core` for the object to follow (`storm_core_fnc_getFollowObject`) instead of using the player directly. It is an object and not a position, because effects also need its velocity. It can be `objNull` for a moment. See [Object to follow](#object-to-follow).
- Effect functions run unscheduled. They may send a request, which is handled in the next run of the loop.

The loop in `core` runs once per second, and only while there are slots. A new state is applied in the next frame. When the last slot has reached 0, every machine ends its loop and clears its state on its own, and the server also removes the JIP event. Effects that need a finer step (wind) or their own timing (sound) handle that themselves and stop in `onRemove`.

## Warnings before a transition

Some requests can't work as expected, for example a snowstorm in 10 minutes with a clear sky. Whoever starts the storm should know **before** it starts.

- An effect can provide `getWarnings`. It gets `[effect preset, target intensity, duration, start overcast]` and returns a list of texts, empty if everything is fine. `storm_core_fnc_getWarnings` collects them for the whole storm with its modifiers, so the modules only have to show them, and `core` still doesn't need to know the effects.
- The `weather` effect warns if the preset needs rain or snow and overcast can't reach 0.5 within the duration. The text names the problem and the expected delay. The rule is in [When the warning appears](#when-the-warning-appears).
- No warning, no dialog.
- **Start overcast:** in multiplayer the clouds of the clients count, and they are behind the server. `getWarnings` uses the overcast of the machine it is called on by default. Zeus is a client, so the Zeus module needs nothing else.
- For the log line, the server asks all clients for their overcast, waits 3 seconds and uses the lowest one. That is the worst case.

| Started from | Behaviour |
|---|---|
| Zeus module | Dialog with the problem and "Continue anyway?". Cancel sends no request |
| Eden module | Message when the module is placed or its attributes change. It uses the start weather of the mission, so it says "may", because the weather can be different when the storm starts |
| Script | Log line only, the storm starts |

The dialog has no choice for forcing the clouds, because STORM doesn't force them in normal play (see [Overcast](#overcast)).

## Storms

A storm is one class in `CfgStorms`, with everything it does at intensity 1 (#239).

```cpp
class CfgStorms {
    class StormBase {
        scope = 0;
        displayName = "";
        description = "";
    };

    class Sandstorm: StormBase {
        scope = 2;
        displayName = "$STR_storm_presets_Sandstorm";
        description = "$STR_storm_presets_Sandstorm_desc";

        weather = "storm_fx_weather_Sandstorm";             // one effect preset
        wind_speed = 15;                                    // a single value: <property>_<entry>
        fog_viewDistance = 30;
        particles[] = {"storm_presets_Dust_35", "storm_presets_SandGrains"};    // a list
        class postProcessing {                              // one per type
            colorCorrections = "storm_presets_CC_Mars_Storm";
            blur = "storm_presets_DB_20";
        };
        leafabscission = "storm_fx_leafabscission_Wind";
        leafabscission_coef = 0.5;                          // weaker than the rest of the storm

        class modifiers {
            class Red {
                displayName = "$STR_storm_presets_modifier_Red";
                description = "$STR_storm_presets_modifier_Red_desc";
                class postProcessing { colorCorrections = "storm_presets_CC_Sand_Red"; };
            };
        };
    };
};
```

- **Properties:** each effect names its own in `CfgStorm_Effects >> <effect> >> property`, so the effects of other mods work the same way. One that no loaded effect knows is skipped with a log line, the rest of the storm still works.

| Kind | Properties |
|---|---|
| One effect preset | `weather`, `wind`, `fog`, `exposure`, `ai_skill`, `blink`, `leafabscission`, `fires`, `interference` |
| A list | `particles[]`, `sounds[]`, `lightning[]`, `debris[]` |
| A class with one effect preset per type | `postProcessing` with `colorCorrections`, `filmGrain`, `blur` |

- **Coefficient:** `<property>_coef`, 0 to 1.5, 1 without an entry. In `postProcessing` also per type, for example `blur_coef`. The target intensity of a slot is `request intensity * coefficient`, limited to 0..1.
- **A single value:** `<property>_<entry>` changes one entry of the effect preset, checked like every other value ([Types and limits of the values](#types-and-limits-of-the-values)). Not for lists, they have more than one effect preset. An effect can name a `defaultPreset`, so `fog_viewDistance` or `wind_speed` alone is enough. `core` makes an effect preset from it with a name like `storm_fx_fog_Default(viewdistance=30)`. The state carries its values, and it is in no list.
- **Take an effect out:** `""` or `{}`.
- **An effect that every storm uses:** an effect with `inEveryStorm = 1` is in every storm that doesn't name its property, with its `defaultPreset` and a coefficient of 1. So a storm that nobody has thought about, also one of a mission or another mod, still has the effect. Only the storm can say that it doesn't want it:

    | In the storm or a modifier | The storm has |
    |---|---|
    | Nothing | The default preset, coefficient 1 |
    | `<property> = "";`, for a list `{}` | Nothing of the effect |
    | `<property> = "<preset>";` | That effect preset |
    | `<property>_coef = 0.5;` | The default preset, half as strong |
    | `<property>_<entry> = 3;` | The default preset with this entry changed |

    - It is the same on every way to a storm: the config of a mod or a mission, a modifier, an unnamed modifier in a request, and `storm_core_fnc_addStorm`. `core` adds the default preset when it makes the slots (`storm_core_fnc_getStormSlots`), so `storm_core_fnc_getStorm` still returns the storm as it is written.
    - A class that inherits from a storm with `""` has no effect either, until it names an effect preset.
    - An effect preset that can't be used is skipped with a log line as always, and then counts as not named: the storm has the default preset.
    - For an effect with a list, the default preset is the whole list. Not for an effect with `types[]`, and not without a `defaultPreset`: `core` writes a log line for such an effect when it loads.
    - No effect of the mod has it yet (2027-01-02). The autotest suite `everyStorm` checks it with effects of its own.
- **A new effect preset** replaces the whole effect: changed values of the old one go away with it, only the coefficient stays. This also holds for a class that inherits from the storm.
- `description` says in one or two sentences what the storm is like. Zeus, Eden and the editor show it as the tooltip in the list of storms. Optional.

### Modifiers

A modifier changes one thing about its storm. It has the same properties as a storm, and they are laid over the storm.

- Texts and numbers are replaced, a list is replaced as a whole, and `postProcessing` is merged per type. So a new colour leaves film grain and blur alone.
- Several are laid over the storm in the order of the request, the last one wins. The modules use the order of the config.
- **Coefficient of a modifier:** `["Thunder", 0.5]` in the request, 0 to 1.5. It is multiplied with the coefficient of the effects whose effect presets the modifier names, in `postProcessing` only with that type. The product is at most 1.5. Values like `fog_viewDistance` don't change with it.
- **Unnamed modifier:** a HashMap with the same properties in the request, for example `createHashMapFromArray [["fog_viewDistance", 60]]`. The modules use one for their lists of effect presets and the view distance.
- An unknown modifier, or a value that can't be used, is skipped with a log line.

### Storms of the mod

All in the addon `presets`. Some come from the old beta, the others were added from 2026-12-17 on, and their own effect presets are in the files with `_More` at the end, in `presets` and in the addons of their effects. Zorn played and rated all storms of the mod on 2026-12-25, the values here are the ones after that.

Since 2027-01-01 there are 21 storms. 13 of the 35 before were another storm with one thing changed, they are modifiers now, and `SnowStorm_Calm_Bleak` is `CalmSnowfall` with `Bleak` (#239).

| Storm | Weather | View distance | Particles | Colours, grain, blur, darkening (`storm_presets_`) | Blinking | Lightning | AI |
|---|---|---|---|---|---|---|---|
| `Sandstorm` | `Sandstorm` | 30 m | `Dust_35`, `Dust_High`, `SandGrains` | `CC_Mars_Storm`, `FG_Storm`, `DB_20` | `Sand` | | 1 |
| `Snowstorm` | `SnowStorm` | 13 m | `Snow`, `SnowHaze`, `SnowHaze_High` | `CC_ColdSnow`, `FG_Storm_10`, `DB_15` | `Snow` | | 1 |
| `CalmSnowfall` | `SnowStorm_Calm` | 13 m | `Snow` | `CC_ColdSnow`, `FG_Storm_10`, `DB_15` | `Snow`, 0.3 | | 1 |
| `Whiteout` | `SnowStorm` | 13 m | `Snow`, `SnowHaze`, `SnowHaze_High`, `SnowBurst_35` | `CC_ColdSnow`, `FG_Storm_10`, `DB_20` | `Snow` | | 1 |
| `DustHaze` | Unchanged | 350 m | `Dust_50`, `Dust_High`, `HeatShimmer` | `CC_01`, `FG_Basic`, 0.5 | `Sand`, 0.3 | | 0.5 |
| `Heatwave` | `Heatwave` | Unchanged | `HeatShimmer` | `CC_Heat` | | | Unchanged |
| `GroundBlizzard` | `GroundBlizzard` | 130 m | `SnowHaze` | `CC_ColdSnow`, `FG_Storm_10` | `Snow` | | 1 |
| `IceFog` | `IceFog` | 55 m | `FrostMist`, `IceCrystals` | `CC_IceFog`, `FG_Basic` | | | 1 |
| `Thunderstorm` | `Thunderstorm` | 350 m | `Leaves`, `Twigs`, `RainSplash` | `CC_ColdSnow_Bleak` | | `Approaching`, `Lethal_Rare` | 0.5 |
| `Gale` | `Gale` | Unchanged | `Leaves`, `Leaves_Dry`, `Twigs` | | `Wind` | | 0.2 |
| `DenseFog` | `DenseFog` | 25 m | | `CC_Muted_Pale_Blue` | | | 1 |
| `Hailstorm` | `Hailstorm` | 350 m | `Hail`, `Hail_Large` | `CC_ColdSnow_Bleak` | `Wind` | `Approaching`, 0.3 | 0.5 |
| `Monsoon` | `Monsoon` | 130 m | `RainSplash` | `CC_Monsoon`, `DB_05` | | `Distant`, 0.5 | 0.8 |
| `Hurricane` | `Hurricane` | 55 m | `Branches`, `Leaves`, `RainSplash` | `CC_ColdSnow_Bleak`, `FG_Storm`, `DB_20` | `Wind` | `Approaching`, `NonLethal_Frequent` | 1 |
| `AshRain` | `AshRain` | 55 m | `Ash` | `CC_Ash`, `FG_Storm` | `Sand` | `Distant`, 0.5 | 1 |
| `MeteorShower` | `ClearSky` | Unchanged | | | | | Unchanged |
| `Armageddon` | `Armageddon` | 350 m | `Ash`, `Embers` | `CC_Armageddon`, `FG_Storm`; `Exposure_Dark` | `Sand`, 0.25 | `Distant`, `NonLethal_Frequent` | 0.5 |
| `NuclearFallout` | `NuclearFallout` | 130 m | `Ash_Light` | `CC_Fallout`, `FG_Storm` | `Sand`, 0.5 | | 0.8 |
| `IonStorm` | `Sandstorm` | 130 m | | `CC_Frosted_Blue_Purple`, `FG_Storm_02` | | `NonLethal_Frequent`, `Lethal`, `Distant` | 0.8 |
| `WildfireSmoke` | `WildfireSmoke` | 55 m | `Smoke_50`, `Smoke_100`, `Smoke_High`, `Ash_Glowing`, `Sparks`, `Sparks_Soft` | `CC_Wildfire`, `FG_Basic`; `Exposure_Smoke` | `Sand` | | 1 |
| `Firestorm` | `Firestorm` | 350 m | `Smoke_100`, `Ash_Glowing`, `Sparks`, `Sparks_Soft` | `CC_Firestorm`, `FG_Basic`; `Exposure_Dark` | `Sand`, 0.5 | `Distant`, `Dry` | 0.7 |

| Modifier | Storm | What it changes | Before |
|---|---|---|---|
| `LessFog` | `Sandstorm` | View distance 100 m | `Sandstorm_Light` |
| `Pale` | `Sandstorm` | `CC_01` | `Sandstorm_Light` |
| `Red`, `Yellow`, `Brown` | `Sandstorm` | `CC_Sand_Red`, `CC_Sand_Yellow`, `CC_Sand_Brown` | `Sandstorm_Red`, `_Yellow`, `_Brown` |
| `Green` | `Sandstorm` | `CC_Alias` | `Duststorm_Green` |
| `Drift` | `Sandstorm` | View distance 55 m. The streamers and plumes stay. Particles `SandGrains`, `Dust_Cloud_Own` 1 to 4 and `_High` | `Sandstorm_Drift` |
| `Thunder` | `Sandstorm` | Lightning `Approaching`, interference `Light` 0.5 | `Sandstorm_Thunder` |
| `LessFog` | `Snowstorm` | View distance 45 m | `SnowStorm_lessFog` |
| `Thunder` | `Snowstorm` | Lightning `Approaching` and `NonLethal_Frequent`, interference `Light` 0.3 | `SnowStorm_Thunder` |
| `Bleak` | `Snowstorm`, `CalmSnowfall` | `CC_ColdSnow_Bleak` | `SnowStorm_Bleak`, `SnowStorm_Calm_Bleak` |
| `Severe` | `Hailstorm`, `MeteorShower`, `Armageddon` | Debris that injures or kills, see [Debris](#debris), [Meteors](#meteors) and [Armageddon](#armageddon) | `Hailstorm_Severe`, `MeteorShower_Severe`, `Armageddon_Severe` |

- A number after a name is the coefficient.
- Leaves, blinking and the AI are part of the storm and not of a modifier, so they stay the same with less fog.
- Nearly all use the sound `WindBursts` on top of the wind that is always there.
- The wind is set in the storm with `wind_speed`, `wind_gusts` and `wind_gustPause`, without an effect preset of its own. See [Wind](#wind) for the values.
- A sandstorm has about 4,600 live particles, a snowstorm 7,800, the calm one 6,000 (see [Particle limit](#particle-limit)).
- The autotest suite `stormPresets` starts every one of them with all effects, also with each modifier.
- "AI" is the coefficient of `ai_skill`. It follows the view distance, because the AI should be as helpless as the sight is bad: 1 up to 55 m, 0.8 at 130 m, 0.5 at 350 m, 0.2 with clear sight. Measured, see [How well the AI sees and hits](#how-well-the-ai-sees-and-hits).
- More effects, with their coefficient:

| Effect | Storms |
|---|---|
| Loose debris (`storm_fx_debris_Debris`), [harmless](#debris) | `Hurricane` 1, `Gale` 0.5, `Sandstorm` 0.3, `Thunderstorm` 0.2 |
| Glowing rocks (`storm_fx_debris_Rocks`), harmless | `AshRain` 1 |
| Burning meteors out of the clouds (`storm_fx_debris_Armageddon`, `..._Large`), harmless | `Armageddon` 1 |
| The same, and they kill (`..._Dangerous`, `..._Large_Dangerous`) | `Armageddon` with `Severe` 1 |
| Meteors (`storm_fx_debris_Meteors`), harmless | `MeteorShower` 1 |
| Meteors that kill (`storm_fx_debris_Meteors_Dangerous`) | `MeteorShower` with `Severe` 1 |
| Large hailstones (`storm_fx_debris_Hailstones`), they injure from 80 % on | `Hailstorm` with `Severe` 1 |
| Leaves from the trees (`storm_fx_leafabscission_Wind`), as many as the wind allows | `Hurricane`, `Gale` and `Thunderstorm` 1, `Hailstorm` 0.6, `Monsoon` 0.6 without the wind (`leafabscission_signal = ""`), because the rain brings them down, `Sandstorm`, `IonStorm`, `WildfireSmoke` and `Firestorm` 0.5 |
| Fires around the players (`storm_fx_fires_`), [harmless](#fires) | `Firestorm` `Firestorm` 1, `WildfireSmoke` `Wildfire` 1 |
| [Streamers](#streamers) of sand (`storm_fx_blowing_SandStreamers`) | `Sandstorm` 1, also with `Drift` |
| Streamers of snow (`storm_fx_blowing_SnowStreamers`) | `Snowstorm`, `Whiteout`, `GroundBlizzard` 1 |
| [Plumes](#plumes) of sand (`storm_fx_blowing_SandPlumes`) | `Sandstorm` 1, also with `Drift` |
| Plumes of snow (`storm_fx_blowing_SnowPlumes`) | `GroundBlizzard` 1. Not `Snowstorm` and `Whiteout`: there is no room left for them in the frame rate |
| Compass, radios and devices (`storm_fx_interference_`), only in storms with lightning or ash | `IonStorm` `Heavy` 1; `Light`: `Armageddon`, `NuclearFallout` and `Sandstorm` with `Thunder` 0.5, `Thunderstorm`, `Hurricane`, `AshRain` and `Snowstorm` with `Thunder` 0.3 |

- Rain looks like the rain of the terrain. On a winter terrain the rain storms bring snow, and nothing splashes.
- Storms with "Unchanged" weather keep the wind and the clouds of the mission, so they start at once.

## Presets in missions

Example to copy: `extras/examples/description.ext`. For an own mod with storms, copy the project in `extras/extension-template`.

A mission can define its own storms **and** its own effect presets in `description.ext`, with the same classes as the mod. Both can be mixed freely: a mission storm can use effect presets from the mod, from the mission, or both.

```cpp
// description.ext
class CfgStorm_EffectPresets {
    import storm_fx_weather_SnowStorm from CfgStorm_EffectPresets;

    class myMission_lessClouds: storm_fx_weather_SnowStorm {
        overcast = 0.7;                             // everything else comes from the mod's preset
    };
};

class CfgStorms {
    import Snowstorm from CfgStorms;

    // an own storm
    class myMission_lightSnow: Snowstorm {
        displayName = "Light snow";
        weather = "myMission_lessClouds";
        wind_speed = 4;                             // m/s
        fog_viewDistance = 500;                     // metres
    };

    // a new modifier for a storm of the mod: the same name, and only what is new
    class Sandstorm {
        class modifiers {
            class myMission_Night {
                displayName = "Night";
                exposure = "storm_presets_Exposure_Dark";
            };
        };
    };
};
```

```sqf
["myMission_lightSnow", 600, 0.5] call storm_core_fnc_request;
```

- **Lookup:** `missionConfigFile` first, then `configFile`. An effect preset of the mission with the name of one of the mod replaces it. A **storm** with the name of one of the mod is laid over it, like a modifier: the mission only writes what is new. To replace a whole storm, use an own name.
- **Inheritance:** `import <class> from <root class>;` copies a class from the mod into the mission config, where it can be inherited from as usual. Values the class itself inherits are copied too, also in nested classes, so its base class doesn't have to be imported. MUM uses the same for arsenal kits.
- **Where it ends up:** the imported class is placed in the root of the mission config, wherever the `import` line stands. It is not part of `CfgStorms` or `CfgStorm_EffectPresets` there. It therefore never replaces or duplicates the mod's preset.
- **Import each class only once per mission.** A second import of the same class gives the warning "Cannot import '...', entry already exists".
- Lists for Zeus and Eden show every name once and skip `scope = 0`.
- **Slots:** mission presets follow the same rules. An exclusive effect stays exclusive, because `slot` comes from the effect's default if the preset doesn't set it.
- **Network:** only class names are sent. Every machine has the mission config, so late joiners can read the presets too. Only presets from [modules](#modules-for-effect-presets) are sent with their values.
- **Modules:** the Zeus and Eden modules list mission storms as well.
- **Limit:** a mission can add presets to existing effects, but no new effect types.

Some effects refer to other engine classes:

| Effect | From the mission |
|---|---|
| `sound` | Own sounds through `CfgSounds` in `description.ext` work with `say3D` |
| `particle` | The preset names a `CfgCloudlets` class and holds STORM's own values (intervals, offsets) separately. Classes from any loaded mod or the base game can be used. `CfgCloudlets` in `description.ext` doesn't work: `setParticleClass` only looks in the mod config |
| Others | All values are in the preset itself |

## Weather

How the engine behaves, with all measurements, is in [WEATHER-ENGINE.md](WEATHER-ENGINE.md). This section only says what STORM does with it.

### Return to the previous weather

In the old beta, a mission with snowy weather ended up with a clear sky after a snowstorm. The reset interpolated every value between **0** and the stored value, using the target intensity. A reset has intensity 0, so the result was always 0 and the stored values were never used.

New rule: the server stores a **baseline** when a storm starts, and every target is calculated from it.

```
value = baseline + (preset value - baseline) * intensity
```

With intensity 0 this gives exactly the baseline. A light storm is also a small change from the existing weather, instead of first clearing the sky.

| Value | Baseline | Note |
|---|---|---|
| Overcast, rain, waves, lightning, humidity | Engine value | Humidity doesn't follow the formula, see [Wet ground](#wet-ground) |
| Fog | `fogParams` | Density with the formula above. Decay and base altitude: see [Fog](#fog) |
| Wind, gusts | `wind`, `gusts` | The wind is a vector, so the direction is restored too |
| Temperature | Always 0 | STORM has its own shift in ACE. See [below](#temperature) |
| Rain parameters (rain or snow) | See below | Not a number, can't be interpolated |

- **Each effect takes its own baseline** in its first `onApply`, one frame after the request. Nothing has changed the weather by then, so `core` doesn't need to know about it. If the weather effect only joins in with a later preset, its values are still untouched at that moment.
- The baseline is taken once per storm. Intensity and preset changes keep it.
- Clouds change slowly (see below). If a new storm starts before overcast is back at the old baseline, the whole old baseline is kept. Otherwise every storm would shift the "normal" weather a bit further. This ends after an hour, or if overcast has left the way back, because then somebody else has changed the weather.
- For one minute after a storm the old baseline is always kept, because wind and rain need some seconds to settle. The wind has nothing else that takes long: after that minute, the next storm takes the wind of that moment. Until 0.6.4 it was part of the weather and waited for the clouds as well, for up to an hour.
- If the weather was already changing when the storm started, the values at that moment count.

**Transitions.** The formula gives the target. A transition moves from the value the storm has set last to that target, in a straight line over the duration. With the same preset that is the same as following the intensity. With another preset in the same slot it avoids a jump. The server calculates the values itself and sets them every second, also while the storm holds. Only overcast is handed to the engine with the whole duration. Waves, lightning and humidity are local to each machine, so the server also sends their targets to the clients, and each client sets them every second as well. The engine's gusts are local too, the wind effect sends them with an event of its own.

**Values a preset doesn't set** are left alone, until a storm has changed them. Then they go back to the baseline.

### Rain parameters

They decide whether it rains or snows, are **local** to each client, and a **dedicated server doesn't know them**, so it can't store them itself (facts: [WEATHER-ENGINE.md](WEATHER-ENGINE.md#rain-parameters)).

- A preset sets them with a class `RainParticles`, with the same entries as in `CfgWorlds`. Missing entries are those of normal rain. Without the class, rain stays rain and snow stays snow.
- Baseline: on a hosted server read directly; on a dedicated server ask one connected client through a CBA event. Without an answer use `[]`, which resets to the terrain default - correct for snow terrains unless the mission set its own parameters.
- The request may come before the client has answered. That is fine, because the parameters are only switched halfway through the transition. Until then the server asks again every second, also if the first player joins in that time. A transition of a few seconds would be faster than the answer, so the switch waits for it, at most 3 seconds.
- The `weather` effect runs on the server and decides **when** to switch. It sends the parameters with `storm_fx_weather_rainParams`, and each client applies them locally with `setRain`. The JIP event is removed when the storm ends.
- They can't be blended. If they change, rain fades to 0 in the first third of the transition, the parameters switch at the halfway point, and rain fades in during the last third. If they stay the same, rain changes directly.
- The rain of the clients is some seconds behind the server. With a transition of 60 seconds they are at 0.04 two seconds before the switch, so it is clean from about a minute on. With 30 seconds they were still at 0.28 three seconds before it, so in shorter transitions the switch can be visible. Accepted: waiting for the rain on each client would delay the right parameters for late joiners and for a duration of 0.

### Wet ground

`humidity` of a preset, 0 to 1, decides whether footsteps splash. From about 0.5 on they do. The engine raises it in the rain and lets it fall slowly afterwards, but not while it snows. So after rain, a storm of snow, sand or ash sounded like wet soil the whole time.

- 0.25 for snow and ice, 0 for sand, ash, smoke and a clear sky. The storms with rain don't set it.
- **The same at every intensity:** weak snow covers wet ground as well, it only takes longer.
- The value from before the storm comes back at the end.

### Engine limits

| Limit | Consequence |
|---|---|
| In singleplayer an overcast change takes at least 60 minutes, whatever duration is given | Clouds lag behind the storm, both at the start and at the end |
| On a dedicated server the server keeps the duration, but its clients need up to an hour. `setOvercast` on the clients doesn't help | Rain and snow start late on the clients, and players who joined at different times see different weather |
| Rain and snow need overcast of at least 0.5 | With a clear sky, snow starts late. In multiplayer the overcast of the client counts |
| `forceWeatherChange` applies clouds at once, for all connected clients | Visible jump, and one long frame of 0.3 to 0.5 s per call. Not used in normal play |
| It also ends a running fog change at its target | Fog must be set again in the same frame |
| Players who join during a forced storm have a clear sky | STORM doesn't repair it, because that needs `skipTime`. One more reason not to force |
| With overcast of 0.5 or more, the engine starts rain on its own | Rain must be re-applied while the storm holds, even if it is 0 |
| When a `setFog` transition ends, the engine picks a new random forecast | Fog must be re-applied while the storm holds |
| Fog with a transition time is capped at `1 - windStr`, but only if `setWindStr` was used | Don't use `setWindStr`. Storm wind and high overcast are fine |
| `setLightnings` and `setWaves` need "Manual Override" in the Eden intel settings | Document it, can't be fixed by script |

The overcast limit was the **largest technical risk**. It was tested in game for #94.

### Overcast

**Decided (Zorn, 2026-12-16):** overcast changes naturally, and the user is warned if rain or snow will be late. STORM doesn't speed the clouds up:

| Rejected | Why |
|---|---|
| `forceWeatherChange`, once or in small steps | The clouds jump, and every call costs a long frame. Allowed at most as an explicit option for a moment when nobody sees the sky, for example a cutscene with a black screen |
| `skipTime`, in any form and on any machine | It changes the time for everything else as well, so it can interfere with mechanics of the mission or of other mods. It also creates no clouds, or costs a long frame |

What was tried, with all results, stays documented in [WEATHER-ENGINE.md](WEATHER-ENGINE.md#overcast).

What this means:

- There is no jump and no long frame, but clouds, rain and snow come late, on a dedicated server up to an hour. Players who joined at different times see different weather.
- The server runs `setOvercast` with the duration of the transition. The clients need no command, it has no effect there.
- Rain and fog are re-applied while the storm holds. Rain only becomes visible on a client once its own overcast is 0.5 or higher.
- Fog, wind, particles, sound and post-processing don't depend on overcast, so the storm itself still starts on time. Only clouds, rain and snow are late.
- The way back to the baseline is a natural change as well, and just as slow.
- If a force is ever used behind a black screen, the rules for it are in [WEATHER-ENGINE.md](WEATHER-ENGINE.md#practical-rules). Players who join afterwards keep a clear sky, because the only local repair uses `skipTime`.

#### When the warning appears

Only if the preset has rain or snow. `start` is the overcast now, `target` the overcast at the requested intensity, all times in minutes.

| Case | Warning |
|---|---|
| `target` below 0.5 | It can't rain or snow at this intensity |
| `start` is 0.5 or higher | None |
| `wait` is longer than `duration` | Rain or snow starts up to `wait - duration` minutes late |
| Otherwise | None |

```
part = (0.5 - start) / (target - start)
singleplayer:      wait = max(60, duration + 30) * part
dedicated server:  wait = 60 * part + (1 - part) * duration / 2
```

| Example, 10 minutes | Singleplayer | Dedicated server, up to |
|---|---|---|
| Clear sky to 0.9 | 23 min late | 26 min late |
| 0.3 to 0.9 | 10 min late | 13 min late |
| Clear sky to 0.6 | 40 min late | 41 min late |

- Singleplayer: calculated from measured rates.
- Dedicated server: calculated from the measured behaviour of the clients, for durations well below an hour. It is the worst case. The clients were watched for 14 minutes, not until it rained.
- The server's overcast can't be used as `start` after a recent change, because the clients are behind it. See [Warnings before a transition](#warnings-before-a-transition).
- During a storm, `target` is calculated from the baseline. The server publishes its overcast for that.

### Wind

The wind is an effect of its own, `wind` in `fx_wind` (#262). Until 0.6.4 it was part of `weather`. All values are in the storm:

| Entry | Meaning | Not set |
|---|---|---|
| `wind_speed` | m/s, 0 to 60. 0 is a storm without wind | The wind stays as it is |
| `wind_gusts` | 0 to 1, how strong the gusts are | No own gusts |
| `wind_gustPause` | Average seconds between two gusts | 12 |

There is one effect preset, `storm_fx_wind_Default`, in which nothing is set. Storms only change its entries. A module or a mission can add presets of its own, then `wind = "<preset>"` takes one.

| Storm | Speed in m/s | Gusts | Pause in s |
|---|---|---|---|
| `Hurricane` | 30 | 1 | 6 |
| `Gale` | 18 | 1 | 8 |
| `Sandstorm`, `IonStorm` | 15 | 1 | 12 |
| `GroundBlizzard` | 12 | 1 | 12 |
| `Firestorm` | 10 | 0.8 | 12 |
| `Thunderstorm`, `Hailstorm` | 8 | 0.8 | 12 |
| `Snowstorm`, `Whiteout` | 7.5 | 1 | 12 |
| `Armageddon`, `WildfireSmoke` | 6 | 0.5 | 12 |
| `CalmSnowfall` | 5 | 0.3 | 25 |
| `AshRain` | 3 | 0.2 | 12 |
| `Monsoon`, `NuclearFallout` | 2 | 0.1 | 12 |
| `Heatwave` | 1.5 | 0 | |
| `IceFog`, `MeteorShower` | 0 | 0 | |
| `DustHaze`, `DenseFog` | Unchanged | Unchanged | |

`setWind` has no transition time, so `fx_wind` interpolates the vector every frame. ACE's wind simulation writes the wind as well and stays paused **for the whole storm**. The setting from before the storm comes back at the end, when the wind is at the baseline again.

- A preset only has a speed. The direction stays that of the baseline.
- After the storm the wind is unlocked. There is no way to read whether the mission had locked it. With ACE's wind simulation this makes no difference, because ACE locks it again within a second.

### Gusts

The engine adds its own gust on top of `setWind`. It draws one every 30 to 60 seconds or later, and while the engine's gusts are above 0 a strong wind can draw a big one: after a hurricane of 30 m/s it was 6 to 12 m/s. Once drawn, it is a fixed amount on top of the wind and stays for minutes, also after `setGusts 0`, with and without "Manual Override". A script can't end it or make the engine draw a new one (facts: [WEATHER-ENGINE.md](WEATHER-ENGINE.md#wind-and-gusts)). So **a storm that sets the wind makes its own gusts** (decided by Zorn on 2026-12-22). The CBA setting "Gusts during a storm" (`storm_fx_wind_set_gusts`, server, global) chooses:

| Value | What |
|---|---|
| Advanced (`"advanced"`, default) | Our own gusts, as described below |
| Normal (`"normal"`) | The engine's gusts, `gusts` of the preset goes to `setGusts` over the duration. The leftover gust after a strong storm can happen |

The server reads the setting whenever a storm starts or changes, so a change counts from the next request. Advanced:

- **The engine's gusts are 0** on every machine for the whole storm, from the first frame. Until 0.6.4 only the server did that at once, the clients took the whole transition. The baseline keeps the value from before, and it comes back when the storm ends. A gust that the engine drew before the storm stays, but it is as small as the wind was then.
- **Our gusts** are added to the wind in the wind loop, every frame, on the server only. `setWind` is global, so clients and late joiners get the same wind. The loop runs for the whole storm, not only during the transition.
- A gust rises and falls smoothly (sine squared) over 5 to 12 seconds, comes up to 15 degrees from the side, and has a random strength of 40 to 100 %. Between two gusts there is a pause of 0.5 to 1.5 times `gustPause`.
- **Strength:** the strongest gust is `gusts x 0.4 x wind speed` on top of the wind. A sandstorm with 15 m/s and gusts 1 has gusts of up to 6 m/s, a hurricane with 30 m/s up to 12 m/s.
- **In presets:** `gusts` (0..1) is the strength. It moves with the intensity like the other values, from what was set last to `gusts x intensity`, so at the end of a storm the gusts fade out with the transition and nothing is left. `gustPause` (seconds, optional, default 12) is how often: 6 for `Hurricane`, 8 for `Gale`, 25 for `CalmSnowfall`. A storm without `wind_gusts`, or with 0 like `IceFog` and `MeteorShower`, has no gusts.
- A storm with `wind_gusts` but without `wind_speed` doesn't control the wind. There the engine's gusts are set as before, like with Normal.
- `setGusts` works with and without "Manual Override" for the wind (measured on 2026-12-22), so Advanced works in every mission.
- Tested: a hurricane of 30 m/s with our gusts reached 41 m/s, and the engine's gusts stayed 0. After the end, with the wind locked at the baseline, it stayed exactly there for 60 s, so no gust was left (autotest on VR, today in the wind suite).

### Temperature

A preset gives the change in degrees Celsius (`temperature = -15`), on top of ACE's temperature. Two optional limits (Zorn, 2026-12-28) keep it plausible: 15 degrees less in the summer of Altis are still 11 °C, and snow would fall.

| Entry | Meaning | Presets |
|---|---|---|
| `temperature` | Change, times the intensity | `SnowStorm` -15, `GroundBlizzard` -10, `IceFog` -20, `Heatwave` 12 and others |
| `temperatureMax` | Never warmer than this | `SnowStorm` -2, `GroundBlizzard` -3, `IceFog` -10 |
| `temperatureMin` | Never colder than this | `Heatwave` 32 |

- Both limits with the same number are a fixed temperature.
- They count fully at any intensity, or weak snow would fall in the heat. The change of the preset grows with the intensity.
- The server checks once a minute, because the temperature also follows the time of day and the clouds.
- They need the weather simulation of ACE. Without it there is no temperature at all.

How ACE calculates it: [WEATHER-ENGINE.md](WEATHER-ENGINE.md#temperature-ace).

- STORM uses `ace_weather_fnc_setTemperatureShift` with one fixed id of its own. It never reads or changes the shift of ACE or of other mods, so its baseline is always 0.
- ACE updates the temperature once per interval, 60 seconds by default, so it moves in steps.
- With ACE's weather setting off there is no temperature, and the change has no effect.

**Workaround for a bug in ACE (decided 2026-12-16).** In ACE 3.21.3 and 3.21.4 the temperature is lost as soon as a change other than 0 has finished, or if it is instant. Details: [Bug in ACE's temperature shift](WEATHER-ENGINE.md#bug-in-aces-temperature-shift). So `storm_fx_weather_fnc_setTemperature` never lets a change finish:

1. A change is sent to ACE with twice the difference and twice the duration. Halfway it has reached the real target.
2. There it is replaced by a change to the same value that takes over 11 days. This holds the value, also at 0 after a storm.

- A duration under 5 seconds takes 5 seconds, because ACE treats less than 1 second as instant, and a stuttering server needs some time for step 2.
- It can't protect against other mods or scripts: if one of their changes finishes at another value than 0, ACE still loses the temperature.
- Once STORM requires an ACE version with the fix, a plain call is enough (#121).

### Fog

| Entry of a fog preset | Meaning |
|---|---|
| `viewDistance` | How far one can see at intensity 1, in metres, on the ground where most players are. At this distance 10 % of the contrast is left, so an outline can just be guessed |
| `halfHeight` | Metres further up where the fog is only half as dense. 0: the same at every altitude. Only for a fog made by hand for one terrain, no storm of the mod uses it |
| `altitude` | Optional, metres above sea level: the view distance counts there and not where the players are, for fog in a valley |

**Metres instead of the values of the game (Zorn, 2026-12-28).** A density of 0.4 could mean a sight of 200 or of 13 m, depending on decay, base and terrain. `storm_fx_fog_fnc_getFogParams` calculates these from the metres, with the formula from [WEATHER-ENGINE.md](WEATHER-ENGINE.md#fog). `storm_core_fnc_getVisibility` is the other way round. It stays in `core`, because the particles, leaves, streamers and plumes use it too, and they must not depend on `fx_fog`. Both take the numbers of the formula from `addons\core\script_fog.hpp`.

**One preset (#239, #266):** `storm_fx_fog_Default` is static, the same at every altitude. A storm only names its view distance (`fog_viewDistance`). How that becomes fog is the business of the fog addon alone. The presets `Even`, `Layer` and `Ground` are gone: a fog shaped to the altitude only works when it is made by hand for one terrain and mission. Before, the sandstorms and snowstorms had a deep layer (half as dense every 44 m), and `Armageddon`, `GroundBlizzard` and `IceFog` a fog on the ground (every 18 m).

- **Intensity and transitions:** the sight gets shorter by the same share in every moment, counted from 500 m. A storm with 13 m has about 45 m at intensity 0.75, 90 m at 0.5 and 400 m at 0.2. With the old values it was 22, 42 and 135 m, so weak storms were already thick. The old entry `curve`, which made up for this in the old light sandstorm, is gone. The decay follows the fog that is denser at that moment.
- **Less than 16 m** needs a fog that gets thinner with altitude, because the density of the game ends at 1. Then the base goes above the players. A `halfHeight` of 0 becomes 88 m for this. Of the storms this is only so in the snowstorms.
- **Decay:** `halfHeight` is rounded to a decay that clients in multiplayer can get, a multiple of 1/127. That is 44 m for 0.0157 and 18 m for 0.0393.
- **Altitude of the players:** the median of the ground below them, so a few players on a mountain don't move the fog of all others. Who counts is the [rule for all placed effects](#around-whom), so a Zeus, or a unit that a Zeus remote-controls, only counts without any normal player. It is never below sea level (#81), and moves by about 5 m per second at most. While nobody counts, for example when everyone is dead, a running storm keeps its altitude, and one that starts then begins at sea level.
- **Holding:** the server sets the fog again every few seconds, always for a bit longer than that. So a change never ends, and the engine never picks its own forecast.
- **End of a transition:** the fog slows down and lands softly, up to 9 seconds after the end. The shortest `setFog` lasts 4 seconds and is set again every second, so at the end about a second of the change is still missing. Setting it at once would be a small jump.
- **After the storm** the server sets the fog from before the storm once more with a duration of an hour. Otherwise the engine picks a new forecast for the clouds too, and they would never get back to their baseline.
- **A storm right after another one** keeps the old baseline. The engine needs up to 2 seconds for a new fog, and until then `fogParams` is still the fog of the old storm. So the server only forgets the baseline 5 seconds after the end.
- **High terrains** need no extra values. The old beta raised the base by up to 230 m there, but in pictures from Lythium the fog at 1294 m was as dense as at 32 m, and hid everything with the raised base.
- **Terrains with thin fog (#63):** on Livonia the same values of the game give a ten times thinner fog, because its `fogBeta0Max` is 0.005 instead of 0.05. The storm reads it from the config of the terrain, so there is no list of terrain names.
  - There, fog 1 still lets one see 200 m. For anything less the base is above the players, so far above them the fog is thinner than on Altis, and aircraft see more.
  - In pictures one sees about a quarter further there than calculated, so STORM counts with 1 instead of 0.8 / density.
  - The fog from before the storm is never changed.
- `tools\pictures.ps1 fog -Terrain altis,livonia,lythium` takes pictures of all presets.

## Client effects

- **Particles:** one local source per slot, placed ahead of the player based on movement and wind. Intensity controls the drop interval. Client settings scale the amount for weaker PCs. Details: [Particles](#particles).
- **Wind sound (Zorn, 2026-12-28):** it belongs to no storm. Each client plays the wind of the game all the time (`storm_fx_wind_fnc_soundTick`), so one hears as much wind as one sees, also in a mission without a storm.
  - It starts at 2 m/s, has its full volume at 20, and from 16 m/s a deeper roar joins in. Both follow the [signal](#signals) `wind`, with the limits and volumes of the presets `storm_fx_wind_AmbienceWind` and `storm_fx_wind_AmbienceHurricane`. Sections of 20 seconds overlap, because a playing sound can't change its volume.
  - When the wind rises clearly above its average of the last 15 seconds, a gust is played on top, at most one every 8 seconds. So one hears the gusts of the storm when they come.
  - Every player has a setting for its volume (`storm_fx_wind_set_volume`), 0 turns it off.
  - The storms only add special sounds: `WindBursts`, hail. Before, they also had `WindLong` and `Gusts`, which played at random times and were too loud for the wind one could see. Both presets still exist for own storms.
  - All sounds of the wind follow the signal in a storm too: `AmbienceWind` from 2 to 20 m/s, `AmbienceHurricane` from 16 to 32, `Corners`, `WindLong` and `WindBursts` from 3 to 12, `Gusts` from 8 to 20. So a storm without wind has no gusts. `AmbienceHail` only follows the storm.
- **Sound of a storm:** steady layers in 2D, and single gusts in 3D around the player or at the corners of buildings. The entry `type` of the preset decides which:
  - `"ambience"`: 2D with `playSoundUI`, for the atmosphere. Sections of 20 seconds overlap by 5 seconds, so there is no break. A playing sound can't change its volume, so every section gets the one for its middle. It follows the storm in steps of 15 seconds. `volume` is for intensity 1, up to `intensityStart` the layer is silent. `AmbienceHail` is the patter of both hailstorms.
  - `"corner"`: 3D with `say3D`, at one of the two corners of a building nearby where the wind has to go around it. In open terrain a gust somewhere around, but only after `pauseMax`.
  - `"around"`: 3D, somewhere around the player. `direction` is `"WIND"` (from upwind), `"RAND"` or degrees. The height is that of the followed object, so aircraft hear the sounds too.
  - The 3D types play one sound at a time, each sound of the preset once in random order before they repeat. The pause goes from `pauseMax` near intensity 0 to `pauseMin` at 1, the distance of `"around"` from `distanceMax` to `distanceMin`. Both vary by up to 20 %. A sound stays where it started.
  - In a transition the first 3D sound comes after a pause. Without one, for example for a late joiner in a running storm, it comes at once.
  - At the end of the storm everything that is still playing is cut off. The long ones take up to 70 seconds and would go on in calm weather. The 2D layers are nearly silent by then.
  - Only `sounds[]` is necessary in a preset, missing values come from `storm_core_sound_base`. Classes that are not in `CfgSounds` of the mission or a mod are left out, with a log line.
  - A client setting changes the volume of the 2D layers, down to 10 %. `say3D` has no argument for the volume. Inside buildings and closed vehicles the 2D layers play at 40 %, because the game probably doesn't muffle them.
- **Post-processing:** the engine does the transition with `ppEffectCommit`, from what is on the screen to the new target. Intensity scales between a neutral look and the preset.
  - **Minimum:** colour corrections keep their minimum of 50 % from the old beta, because weaker values looked wrong. It only applies to the two ends of a transition, and 0 stays 0. A storm that goes from 0 to 20 % therefore moves the look from 0 to 50 % in a straight line, without a step, and back the same way.
  - **Handles:** one per slot, with the next free priority from the number in the preset. STORM never touches the effect of another mod that exists already. It can't protect mods that create theirs later with the same number, because they would get the one of STORM. Its numbers are therefore not the usual ones (1500, 2000, 400).
  - **`ppEffectCreate`**, measured in game and different from the BI wiki:
    - If an effect with the same type and priority exists, it returns the handle of that effect, not -1.
    - New handles count up by one for all types together, and a number isn't used again after `ppEffectDestroy`. STORM creates a marker effect first: only a handle with a higher number is new.
    - An unknown type is a script error. STORM checks the type before.
    - The same priority with another type: the effect isn't created, and the game writes an error line to the log. STORM then takes the next number.
  - **Late joiners** get the strength of the moment at once and blend over the remaining time. Two cases are only close, because the state doesn't hold what was before the last request: during a change between two looks they start with the new look, and if a request came in the middle of a transition below the minimum, they start at the minimum.
  - **Second layer:** a preset with its own `slot`, for example `post_ColorCorrections_1`, is shown on top of the others.

### Exposure

Effect `exposure` in `core_post`: makes the day darker like a camera, with `setAperture`. The sky gets dark, but fire and lightning stay bright. Colour corrections can't do this, they darken everything.

- `darken`: how many times darker a bright day gets at intensity 1. `Exposure_Dark` has 4, `Exposure_Smoke` 2.2.
- It follows the aperture that the game would choose, every frame. From 20 on (day) it has the full effect, about a third at dusk (7.7), and none below 5 (night).
- Off with night vision and thermal sights. At the end the game chooses alone again.
- Another script that uses `setAperture` at the same time would be overwritten.

### Object to follow

`storm_core_fnc_getFollowObject` returns what the player sees the world from:

| View | Object |
|---|---|
| Normal | The unit, or the vehicle it is in |
| Zeus | The curator camera |
| Zeus remote control, drones | The controlled unit, or its vehicle |
| Spectator (base game and ACE) | The free camera, otherwise the watched unit or its vehicle |
| Any other scripted camera, for example in a cutscene | Still the unit. The game has no command that returns the active camera |

### Particles

Values of a particle preset. Only `cloudlet` is necessary, missing values come from `storm_core_particle_base`. How a single particle looks and moves is in the `CfgCloudlets` class.

| Entry | Meaning |
|---|---|
| `cloudlet` | `CfgCloudlets` class from a loaded mod or the base game |
| `interval` | Seconds between two particles at intensity 1, at least 0.001 |
| `leadTime`, `leadTimeAir` | How many seconds the source is ahead of the player, on the ground and in aircraft |
| `windTime` | How many seconds the source is upwind |
| `height` | Metres above the player, with a `holdTime` above the ground |
| `cloudletNight`, `intervalNight` | Optional, the same at night |
| `cloudletInside` | Optional, the class while the player is in a building, see below |
| `intensityStart` | Nothing below this intensity, then up to the full amount at 1 |
| `needsRain` | 1: never more than the rain of the moment, and nothing while it snows |
| `altitudeMax` | Metres above the ground up to which there are particles. 0 for any height |
| `holdTime` | Seconds that a source stays at one place, about. 0: always at the player |
| `sources` | How many sources, each at a place of its own. They share the interval |
| `followWind` | 0: the source stands still and the wind draws a band, 1: it flies with the wind and makes a dense group |
| `placeRadius`, `placeHeight` | Metres around the player for the places, and how much higher than `height` they can be |

- **Moving sand:** in a fog, particles that are spread over 100 m can't be seen. The clouds close to the player that fly with the wind are an effect of their own, the [plumes](#plumes), and so are the flat streaks over the ground, the [streamers](#streamers). A preset with a `holdTime` also has places of its own, but every client picks them by itself. Such a place has to be free: no roof above it, no wall and no steep ground on the way downwind.
- **Two layers of clouds:** dust, smoke and haze start near the ground, and a preset with `_High` adds larger clouds from 4 to 15 m, also right above the player. It is a preset of its own, because more variation in height would thin out the dust at the ground. The dust and smoke at the ground have 70 % of their old number for it, so the total stays below the old one. The upper classes have no `circleRadius`: with it, nothing was visible above the player. Dust and soft clouds are darker than the fog there, in its colour nobody saw them. In the dense fog of `Sandstorm` they can still hardly be seen when looking up (video, 2026-12-29). `GroundBlizzard` has no upper layer, because the air above it is clear.
- **Night:** lamps and headlights light up particles, but not the fog. Bright sand would glow in front of black, so it has darker and smaller classes at night. The change comes when `sunOrMoon` falls below 0.5. The class for the night must use the same `particleShape` and `particleFSNtieth` as the one for the day: `setParticleClass` on a running source doesn't change `particleFSNtieth`, and a change from a single picture to a picture of the `Universal` sheet shows the whole sheet.
- **In a building:** particles go through roofs and walls, so snow and leaves would fall in the room. While the player is in a building or under the roof of one, a preset with a `cloudletInside` uses 8 sources. Each one stands at a random place outside for about half a second, 3 to 24 m away, and only where no building is above it or on the way of its particles. So the storm can be seen through windows and doors, and the room stays empty.
  - The classes for it are in `CfgCloudlets_Inside.hpp` of `presets`: the same look with a small start area and a short life.
  - Dust, smoke and haze have none. They are large and soft, and the game fades them where they are close to a wall.
  - `storm_core_particle_fnc_isInside` decides about it. `storm_core_fnc_isOutside` counts the crowns of trees as a roof, so it would stop snowing in a forest.
  - In a vehicle nothing changes, because it moves too fast for this.
- **Things that belong to the ground,** like leaves, twigs, splashes and shimmering air, have an `altitudeMax`, so there are none around a helicopter.
- **Splashing rain:** `RainSplash` has `needsRain`. Rain needs clouds, and they come late, so without it the ground would splash before it rains.
- **Larger hail in a stronger storm:** `Hail_Large` starts at intensity 0.5 and comes on top of `Hail`.
- **Amount:** the number of particles is proportional to intensity and client setting: half the intensity, half the particles. The old beta changed the interval in a straight line instead, so nearly nothing was visible until shortly before full intensity.
- **Frame rate:** below 30 FPS the amount goes down by 5 % per second, to no less than half of what the client setting allows. Above 40 FPS it comes back. A second client setting turns this off.
- **Fair PvP:** particles also hide things, so whoever has fewer of them sees more. Each player decides about both settings, but a server or a mission can force them (Zorn, 2027-01-01). A PvP server has to force **both**: `storm_core_particle_set_amount` to 100 % and `storm_core_particle_set_adaptive` off. With only one of them, some players still have thinner clouds. In `cba_settings.sqf` of the server or the mission:

  ```sqf
  force storm_core_particle_set_amount = 1;
  force storm_core_particle_set_adaptive = false;
  ```

  What stays different: the random place of each particle in a cloud, and the particle setting in the video options of the game.
- **Late joiners** get the right drop rate at once. The air around them still needs a few seconds to fill.
- **Placement:** every frame and in world directions, not with `attachTo`. A banking aircraft or a tilted camera would swing an attached source around.
- **Height:** a cloudlet with a `circleRadius` needs `onSurface = "false"`, like the classes of STORM. Otherwise the game puts its particles on the ground, far below an aircraft.
- **Distance:** the game drops fewer particles the further away a source is, only a quarter beyond 500 m. Fast aircraft have their source that far ahead, so the classes of STORM turn this off with `smokeIntervalCoef = 1`.
- Particles that are already in the air when a source is removed live on until their time is up.

#### Particle limit

The game allows 18,000 particles at once according to the BI wiki, for everything together. When the limit is reached, the oldest ones disappear first, also the smoke of grenades and fires. Short effects like muzzle flashes aren't affected.

A source has about `lifeTime / interval` live particles at full intensity. All slots of a storm add up, and during a cross-fade the old slots count as well.

| Preset | Live particles at full intensity |
|---|---|
| `Dust_35`, `Dust_50`, `Dust_100`, each | 1,050 |
| `Dust_High`, on top of one of them | 200 |
| `SnowBurst_35`, `SnowBurst_50`, `SnowBurst_75`, each | 1,500 |
| `Branches` | 540 |
| `Branches_Light`, half of them. No storm of the mod uses it | 270 |
| `Snow`, `Snow_25`, each | 6,000 |
| `Ash` | 6,000 |
| `Ash_Light` | 2,000 |
| `Hail` | 3,000 |
| `Hail_Large` | 1,300 |
| `RainSplash` | 220 |
| `IceCrystals` | 1,250 |
| `FrostMist` | 470 by day, 1,200 at night |
| `Smoke_50`, `Smoke_100`, each | 1,050 |
| `Smoke_High`, on top of both | 600 |
| `Embers` | 1,000 |
| `Ash_Glowing`, flakes that glow a little, for `WildfireSmoke` and `Firestorm` | 1,200 |
| `Sparks`, rising dots with STORM's own picture that glow in the dark and pulse, for `WildfireSmoke` and `Firestorm` | 350 |
| `Sparks_Soft`, the same with a softer glow, to mix with them | 700 |
| `HeatShimmer` | 320 |
| `Leaves`, `Leaves_Dry`, `Twigs` | 700, 350, 60 |
| `fx_leafabscission`, all trees together | At most 20 drops per second on a client, about 300 to 400 |
| `fx_fires`, each fire: embers 210, flames 50 to 75, glow 12 to 24, a large one also smoke 35 and sparks 80 | About 270 to 430, ten fires of `Firestorm` about 3,300 |
| `fx_blowing`, the streamers of one group | About 100 |
| `fx_blowing`, the plumes of one group | About 2,700, by day and at night. All groups near a camera together at most about 7,000 |
| All of `GroundBlizzard` together: `SnowHaze`, streamers and plumes | About 3,300 by day, 3,800 at night |
| `SnowHaze_High`, in the snowstorms | 150 by day, 300 at night |
| `Dust_Cloud_Own` 1 to 4 and `_High` together, STORM's own soft clouds | 500, 100 of them in the upper layer |
| All of `Sandstorm` with `Drift` together | About 4,100 by day and at night |

**In dense fog there are fewer** (Zorn, 2026-12-28): the particles start only as far away as one can see (`storm_core_fnc_getVisibility`, at least 15 m), and their number goes down as much as the radius. So it stays as dense where one can see. This counts for presets with a `circleRadius` or with places. The numbers above are those without fog: at 15 m of sight or less, `Dust_100` has 160 instead of 1,050.

**Keep a storm at 15,000 or less.** In the measurement, 12,000 flakes plus a snow burst left a smoke of 20 seconds alone. With 15,000 flakes and about 450 other particles it was gone after about 14 seconds, so in practice the limit comes earlier than 18,000.

| Storm of the old beta | Presets | Live particles | Now |
|---|---|---|---|
| Sandstorm | `Branches`, `Dust_35`, `Dust_100` | 6,540 | 4,600: `Dust_35`, `Dust_High`, `SandGrains`, the streamers and the plumes. The sand flies close to the player: in this fog nothing can be seen of `Dust_100`. No branches (Zorn, 2026-12-28), and dust that flies with the wind and lives for 12 seconds instead of 30 |
| SnowStorm | `Snow` | 30,000, far over the limit | 6,000, because the flakes live for 6 seconds instead of 30 |

The vectors of a class in `CfgCloudlets` are `{x, up, y}`, not `{x, y, up}`. In the wrong order, the height was swapped with one of the horizontal directions. All classes of STORM have the right order now.

## AI skill

`setSkill` only works where the unit is **local**. The old code ran on the server only, so AI on headless clients or owned by a Zeus player kept its full skill.

- The effect runs on all machines, each handling its own local AI. Players are never changed.
- A preset has one factor per sub-skill at intensity 1. The skill is always `original * (1 + (factor - 1) * intensity)`, calculated from the original and never from the current skill, so nothing can add up.
- The original skills are stored on the unit as a public variable (`storm_fx_skill_original`), so a new owner can restore them.
- With another preset, the factors move from the current ones to the new ones over the duration of the request.
- Every machine goes through its local AI in rounds, about one per second and 10 units per frame. A round finds new units and units that have changed the owner, so there are no event handlers on units.
- `setSkill` is only called for a difference of 0.01 or more. After the storm the skills are the original ones.
- **Rounding:** the game sends skills over the network in steps of 1/127, and a client also rounds the skills of its own units a moment after `setSkill`. A new owner therefore knows the skills with an error of up to 0.004. Differences below 0.01 never count as a change by someone else, otherwise every rounding would make a reduced skill the new original.

| Case | What happens |
|---|---|
| Zeus or another mod sets a skill during the storm | The new value counts as the original one, if it differs by more than 0.01. The storm reduces it, and it stays after the storm |
| A unit changes the owner during the storm | The new owner uses the stored skills. For 5 seconds it doesn't look for changes by others, because late updates of the old owner would look the same |
| A unit changes the owner while the storm ends | Every machine goes on restoring until no unit in the game has the variable any more, for at least 5 and at most 60 seconds |
| A player takes over an AI unit, or leaves one | It gets its original skills back, or is handled like a new unit |
| A unit dies during the storm | Its body loses the variable after the storm |
| A new storm starts while units are still being restored | Units that aren't restored yet keep their stored skills, the others are new units again |

### How well the AI sees and hits

Measured on 2026-12-23 on Altis with `tools\pictures.ps1 ai` (#139). 8 soldiers with skill 0.7 per distance, looking at a player who stands still in the open for 40 s. They don't know about the player before. "Hits" is the share of their shots.

| Fog | Coefficient | Noticed up to | Hits at 10 m | 25 m | 50 m | 100 m |
|---|---|---|---|---|---|---|
| None | No effect | 100 m | 64 to 66 % | 44 to 50 % | 34 to 36 % | 27 % |
| 350 m | No effect | 100 m | 61 % | 47 % | 34 % | 25 % |
| 350 m | 0.5 | 100 m | 21 % | 13 % | 24 % | 14 % |
| 130 m | No effect | 100 m | 66 % | 47 % | 33 % | 24 % |
| 130 m | 0.8 | 50 m | 17 % | 8 % | 18 % | |
| 55 m | No effect | 50 m | 65 % | 45 % | 34 % | |
| 55 m | 1 | 50 m | 18 % | 8 % | 9 % | |
| 45 m (layer) | No effect | 50 m | 61 % | 47 % | 36 % | |
| 45 m (layer) | 1 | 50 m | 17 % | 8 % | 13 % | |
| 13 m (layer) | No effect | 25 m | 57 % | 50 % | | |
| 13 m (layer) | 0.8 | 25 m | 18 % | 7 % | | |
| 13 m (layer) | 1 | 25 m | 19 % | 12 % | | |

- **How far the AI sees comes mostly from the fog.** The engine takes it into account by itself. The skills only changed it with a view distance of 130 m, from 100 m to 50 m.
- **How often it hits comes from the skills.** Fog alone changes nothing.
- The skills delay noticing by about a second.
- Soldiers who already know where the player is also shoot at distances where they wouldn't notice them: at 50 m with a view distance of 13 m, at 100 m with 55 m.
- Nobody noticed the player at 200 m, also in clear weather. So this distance says nothing about fog.

## Lightning strikes

Real strikes near the players. The distant lightning of the engine is part of the `weather` effect (`lightnings`), the two don't depend on each other.

| Entry of a preset | Meaning | `NonLethal` | `Lethal` | `Distant` | `Approaching` |
|---|---|---|---|---|---|
| `intervalMin`, `intervalMax` | Average seconds between two strikes at intensity 1 and near 0, for every group of players. At least 1 | 20, 180 | 20, 180 | 10, 90 | 20, 45 |
| `distanceMin`, `distanceMax` | Metres from a player at the highest intensity | 50, 600 | 0, 400 | 1500, 8000 | 50, 600 |
| `distanceMinStart`, `distanceMaxStart` | The same near intensity 0. -1: as at the highest intensity | -1 | -1 | -1 | 3000, 8000 |
| `directionMode` | 0 all around, 1 with the wind, 2 from `direction` | 0 | 0 | 0 | 1 |
| `direction` | Degrees the storm comes from with `directionMode` 2 | 0 | 0 | 0 | 0 |
| `spread`, `spreadStart` | Degrees of the area at the highest intensity and near 0. -1: as at the highest | 360, -1 | 360, -1 | 360, -1 | 360, 60 |
| `attraction` | The tallest object within this many metres draws the strike. 0 for none | 50 | 50 | 0 | 50 |
| `damage` | Damage for units right at the strike. 1 or more kills | 0 | 2 | 0 | 0 |
| `damageVehicle` | The same for vehicles. 1 or more destroys | 0 | 0.6 | 0 | 0 |
| `damageRadius` | Metres at which the damage has gone down to 0 | 10 | 10 | 10 | 10 |
| `fire` | Seconds that the place burns, 0 for no fire | 180 | 180 | 0 | 180 |
| `mark` | Seconds that a burnt spot stays on the ground, 0 for none | 600 | 600 | 0 | 600 |

The names are `storm_fx_lightning_` and the name in the table. Missing values come from `storm_fx_lightning_base`, which is harmless. `Distant` puts the strikes on the horizon: the flash first, the rumble 5 to 25 seconds later. `Approaching` is a storm that comes with the wind, see below. The storms with lightning use it, `IonStorm` is close from the start. `Lethal_Rare` comes with the same front, so it only reaches the players while the storm is above them. Further out it still harms what is at the strike, for example AI 5 km away.

### An approaching storm

- **Progress:** distances and spread move from their start values to those at the highest intensity, with the intensity compared with the target of the last rise. A storm with a coefficient of 0.3 comes just as close when it grows to its peak of 0.3. A fall keeps the scale, so the strikes move away.
- **Direction:** with `directionMode` 1 the strikes are on the side the wind comes from (`windDir + 180`, read at every strike, so the front turns with the wind). Below 1 m/s the strikes keep the last direction of the wind, or a random one if there was none. All slots share it, so `Approaching` and `Lethal_Rare` come from the same side. With 2 they come from `direction`. The area is `spread` degrees wide around it.
- **Passing over:** a slot is on the side the storm comes from while it grows. If it falls after the target of its last rise (within 0.05), it has passed over the players and the strikes go to the other side, moving away as it fades. If it falls before, for example when a storm is stopped early, the front moves back on its side instead of jumping over. If it grows again, it comes from its side again. A change to a weaker storm is such a fall: the stronger storm moves on and the strikes of the weaker one stay further away. A transition that keeps the intensity makes it the new target.
- `onApply` decides scale, side and target from `from` and `to` and stores them in the slot, with the direction for calm weather. `storm_fx_lightning_fnc_getHeading` turns them into the direction of the moment.

- **The storm decides** which ones it uses, see [Storms of the mod](#storms-of-the-mod). A storm can use both presets, for example many harmless strikes and a few lethal ones.
- **Time:** the server decides once per second, by chance. The interval is an average, so two strikes can follow each other closely. The number of strikes is proportional to the intensity: at 0.5 the presets have one every 36 seconds.
- **Around whom:** the [rule for all placed effects](#around-whom). A Zeus draws strikes only when no normal player is connected.
- **Groups:** players within the `distanceMax` of this moment of each other share their strikes. A hundred players in one place cause as many strikes as one. Each strike is around a random one of them.
- **Place:** at a random distance between the two limits, in a random direction within the area. `distanceMin` counts for every player who counts as a target. So a strike can hit a Zeus who stands next to normal players. `attraction` can move a strike a bit beyond `distanceMax`.
- **Tall objects** are trees, masts, towers and buildings from 5 m height on.

### What a strike does

| Part | How |
|---|---|
| Flash in the fog | The light of a strike doesn't change the fog, so by day nothing of it was visible there, not even from 100 m (pictures of 2026-12-25). In fog from about 0.2 on, the whole picture gets up to 22 % brighter for half a second, less with the distance, nothing beyond 3 km, and 40 % of it in a building or vehicle |
| Flash and bolt | Local on every client, with the light and the models of the game's own strike. Gone within a second |
| Thunder | Local, with the delay of the distance (343 m per second). Shakes the camera within 150 m. Nothing is shown or played beyond 10 km |
| Damage | Only with a preset that has damage. The server finds the units and vehicles and sends each one its damage, so it counts once |
| Fire | The server decides what burns and for how long, every client shows it. It harms nothing |
| Bang for other effects | The server raises `storm_core_noise` with the place of the strike, once per strike, see [Events](#events) |

- **Which thunder:** the server chooses one sound of each pool per strike (near up to 500 m, middle up to 2 km, far beyond), never the same one of a pool twice in a row within a slot (the slot keeps the last one, a single strike without a storm has none), and a pitch from 0.85 to 1.1. Every player hears the sound of the pool for his own distance when it arrives, so all players at the same distance hear the same thunder. The pools are `THUNDER_POOLS` in `addons/fx_lightning/script_component.hpp`: 6 near, 25 middle and 18 far sounds, cut from recordings on freesound.org. Source, license and changes of every file are in `addons/fx_lightning/data/LICENSE.md`. Several of them are CC BY: the Workshop page has to credit their authors.
- **End of a thunder:** its sound source and helper go when the sound has ended, at the latest after 90 s. Both go: the source can stay without its helper.
- **Far thunder** beyond 1 km comes from a place in the direction of the strike, but closer, because the game hardly plays a sound from several km away. That place moves away by a fifth of the real distance, so a further strike stays quieter: 2800 m for a strike 10 km away.
- **The game's own strike isn't used.** `BIS_fnc_moduleLightning` creates the ammo `LightningBolt`, which always explodes: damage, crater, and it can set off explosives. The function also sets the lightning of the engine to 0, against the `weather` effect.
- **Distance for damage:** the current goes down to the ground. A strike in a treetop also hits those standing below it.
- **Units** get a burn with ACE medical. From damage 1 on it is at the head, which is fatal unless the settings of ACE say otherwise. Without ACE medical it is normal damage.
- **Vehicles** get damage to all parts, at most 85 % each, so they don't explode. Damage of 1 or more destroys them. The crew is safe as long as the vehicle isn't destroyed.
- **Never harmed:** units inside a building, spectators, headless clients, everything invulnerable or hidden, buildings, mines and explosives. There are no craters. A Zeus is [harmed like everyone else](#who-is-harmed).
- **Fire:** in the grass there are flames for a bit more than half of the time, then only embers and smoke. A tree glows in its crown, but never burns down or falls. Nothing burns on water, roads and snow, and on buildings, masts and vehicles. Full rain takes away 70 % of the time. A client shows at most 12 fires at once, and none further away than 1,500 m. They don't spread.
- **Bolt:** the models `Lightning1_F` and `Lightning2_F` touch the ground 36 and 39 m beside their middle. The client moves them, so their foot is at the strike.
- **Mark:** a burnt spot of 2 to 3 m, see [Marks on the ground](#marks-on-the-ground).
- **Modules:** `storm_fx_lightning_Module` in Eden (harmless or lethal, number of strikes, radius, pause; ends when the module is deleted) and two for Zeus, `..._Module_Harmless` and `..._Module_Lethal`, one strike where they are placed or at the object they are placed on.
- **Lightning module of the game:** the server setting `storm_fx_lightning_set_vanilla` keeps the original (default) or turns `ModuleLightning_F` into a harmless or lethal strike of ours. `BIS_fnc_moduleLightning` in scripts stays the original.
- **At the end of the storm** there are no new strikes. The thunder of the last one is still heard, and its fire burns out.

## Debris

Objects that fall from the sky or fly with the wind and hit the ground near the players (#135). Effect `debris` in `fx_debris`, built like the [lightning strikes](#lightning-strikes): the server decides, every client draws.

| Entry of a preset | Meaning | `Rocks` | `Debris` | `Hailstones` |
|---|---|---|---|---|
| `objects` | List of `{model, {sounds}}`, one is chosen for each object | 4 lumps of lava | Pallet, crates, chairs, basket, canister, bucket | A ball of ice |
| `intensityStart` | Nothing falls below this intensity. The values for intensity 0 and 1 count from here on | 0 | 0 | 0.8 |
| `intervalMin`, `intervalMax` | Average seconds between two showers at intensity 1 and near 0, for every group of players. At least 1 | 6, 60 | 8, 60 | 1, 5 |
| `number` | Most objects in a shower at intensity 1. Near 0 it is one | 3 | 2 | 4 |
| `distanceMin`, `distanceMax` | Metres from a player | 20, 200 | 15, 120 | 0, 15 |
| `direction` | `"ABOVE"`: from the sky. `"WIND"`: with the wind, in a flat arc | `ABOVE` | `WIND` | `ABOVE` |
| `height`, `speed` | Metres above the ground at the start, m/s | 150, 45 | 8, 20 | 60, 32 |
| `tilt` | Smallest and largest angle from the vertical at the start in degrees, only for `"ABOVE"` | 0, 25 | | 0, 25 |
| `spread` | 0: all objects of a storm fly side by side. Above: most degrees from their common direction, 180 for any. Only for `"ABOVE"` | 180 | | 180 |
| `drag` | How much the air slows it down, only for `"ABOVE"`. The speed gets closer to a free fall with 9.81 / `drag` m/s. 0 for a straight line | 0 | | 0 |
| `flightDistance` | Metres from the start to the impact, only for `"WIND"` | | 60 | |
| `spin` | Most degrees per second | 180 | 360 | 720 |
| `size` | Smallest and largest length of the longest side in metres, `{0, 0}` for the size of the model | 0.2 to 0.35 | `{0, 0}` | 0.05 to 0.1 |
| `trail`, `dust` | `CfgCloudlets` classes for the flight, and for a moment at the impact | Fire and smoke, dust and sparks | None, dust | None, bits of ice |
| `glow` | Brightness of an orange light, 0 for none | 0.2 | 0 | 0 |
| `flash` | Brightness of a flash at the impact, 0 for none | 0 | 0 | 0 |
| `begin` | `CfgCloudlets` classes for a moment at the start in the sky | None | None | None |
| `shake` | How much the ground shakes at the impact. It can be felt for 100 m times this value | 0 | 0 | 0 |
| `hearingDistance` | Metres in which the impact can be heard. The sound needs its time to get there | 250 | 250 | 60 |
| `lifeTime` | Seconds on the ground | 50 | 12 | 3 |
| `burnTime` | Seconds on the ground until the trail goes out, 70 % less in full rain. The light is off after 8 seconds at the latest | 40 | | |
| `mark`, `crater` | Seconds that a [mark on the ground](#marks-on-the-ground) stays, and whether it is a crater | 180, no | 0 | 0 |
| `damage`, `damageVehicle`, `damageRadius` | As for the strikes | 0 | 0 | 0.12, 0, within 0.5 m |
| `damageBuilding` | The same for buildings, from 1 on they collapse | 0 | 0 | 0 |

`Rocks_Large` is one rock of 0.5 to 1 m per minute at full intensity, on top of `Rocks` in `AshRain`. It leaves a crater for 10 minutes.

The names start with `storm_fx_debris_`. `Rocks_Dangerous` and `Debris_Dangerous` do damage (1.5 and 0.7 for units, 0.4 and 0.15 for vehicles, within 3 m) and have no `distanceMin`. No storm of the mod uses them.

`Hailstones` are for `Hailstorm` with the modifier `Severe`, on top of its small hail. By calculation, someone in the open is hit about every 7 seconds at full intensity: bruises first, and after about two minutes it gets deadly. A roof or a vehicle protects.

### Meteors

`Meteors` are fast and flat, unlike the rocks of a volcano. They start with about 250 m/s, 70 to 78° from the vertical. The air slows them down to about 100 m/s, so their way bends, and they hit the ground at 35 to 60°. That takes about 8 seconds, with about 200 m of flames behind them. They come down 60 to 800 m from a player, burst with a flash and a bang, and only leave a crater in a burnt spot for 10 minutes. The bang can be heard for 1,500 m and arrives after the flash.

All meteors of a storm fly side by side (`spread` 0): the same direction, angle, speed and height, only moved to another place. So their ways never cross, and seen from the ground they seem to come from one point far away, like real meteors. The server chooses this axis by chance when a storm starts the first debris, and it stays until the last one ends.

`Meteors_Dangerous` comes down within 150 m, every 15 seconds at full intensity. It does 1.5 damage to units and vehicles, going down to 0 at 15 m, so it is deadly within 5 m. By calculation, someone in the open has one within 15 m every 2 to 3 minutes, and within 5 m every 7 to 8 minutes. As with the other debris, a roof protects.

A **single large meteor** with 5 to 8 small ones within 250 m around it, all from the same direction:

- For Zeus: the modules `storm_fx_debris_Module_Meteor` (harmless) and `..._Module_Meteor_Dangerous`, where they are placed or at the object they are placed on.
- In a script: `[getPosASL myCar, true] call storm_fx_debris_fnc_meteor`, `true` for the dangerous one. It works with and without a storm.
- The large one is 2.2 to 2.8 m (`Meteor_Large`). It can be seen for 5 km and heard for 4 km, and stays in its crater for 10 minutes. It is only for the eyes: one can walk through it. `Meteor_Large_Dangerous` is deadly within 27 m and does damage up to 40 m.
- **Buildings:** only `Meteor_Large_Dangerous` harms them (`damageBuilding` 1.3). A building within 9 m of the impact collapses, one within 40 m gets damage. Nobody inside a building that collapses is protected, and the meteor lies in its ruin. Buildings that are invulnerable, hidden or that the game has no ruin for stay as they are. Ruins stay after the storm, like after any other explosion.
- A hill on the way can stop a flat flight. So a single object tries up to 10 ways, first other angles and then other directions, and takes the first that ends within 5 m, or the closest one.

### Space debris

A space station or a rocket burns up in the atmosphere: it crosses the sky, breaks up, and its parts come down. An event of its own, with and without a storm.

- **For Zeus:** the modules `storm_fx_debris_Module_SpaceDebris` (harmless) and `..._Module_SpaceDebris_Dangerous`.
- **In a script:** `[getPosASL myCar, true] call storm_fx_debris_fnc_spaceDebris`, `true` for the dangerous one.
- **In the sky:** the whole object, 17 to 20 m, flies in a straight line for 8 seconds, in a flame that is much larger than itself, because it is 3 km away at first. About 600 m above the ground it breaks up with a flash, and the bang arrives later. For this event everything can be seen for 6 km, if the view distance allows it.
- **The parts:** 4 large ones, 10 smaller ones, and 8 that burn up in the air. All start at the same place with about the same speed, but the air slows light ones down more (`drag`). So they come down one after the other, in a strip of a few hundred metres along the way. This takes 9 to 14 seconds. One large part comes down at the chosen place.
- **Wreckage** burns and smokes for up to 2 minutes, and lies there for 4 minutes, large parts for 15. It is only for the eyes: one can walk through it.
- **Damage:** the large parts are deadly within 12 m, the smaller ones within 2.5 m. A building within 6 m of a large part collapses. The rest is as for the [meteors](#meteors).
- **How:** `storm_fx_debris_fnc_findBreakUp` looks for a free way, first with the direction of the storm. The server calculates the ways of the parts one by one while the whole object is still flying, so there is no hitch at the break-up.
- **On the ground** the light of an object is at most 1.5 (`glow`), for meteors too. The bright one of the flight turned the dust of the impact into a white wall at night.
- **In a storm:** no storm of the mod uses it. Missions can use the effect presets `storm_fx_debris_SpaceDebris`, `..._Large` and their `_Dangerous` versions like the other debris: single parts, without the break-up. The presets `..._Whole` and `..._Burning` are only for the event.

### Armageddon

Meteors that break through dark clouds, for the storm `Armageddon`: larger and faster than `Meteors`, with black smoke. On average two per second at full intensity, and a large one every 25 seconds (`Armageddon_Large`).

- **Out of the clouds:** the game draws the trails in front of its clouds, so they would begin in the middle of the sky. A glow and a torn cloud at the start hide that (`begin`).
- **Fire by day:** an emissive colour has a limit in the game and looks dull in daylight. So there is a second class with `_Day` at the end for the flames, with colours far above 1. `storm_fx_debris_fnc_createSources` takes it when the aperture of the game is above 30.
- **Haze:** a view distance of 350 m. It was a fog only on the ground until #239, because one that is the same everywhere hides the meteors. How this looks now is judged with the looks at the end of 0.7.
- **The modifier `Severe`** adds impacts within 150 m of the players every 10 seconds, and a large one within 400 m every minute that lets buildings collapse.
- **Cost:** 2.4 ms per frame by day, 1.9 at dusk and 2.8 at night, at full intensity (2026-12-27, game in front, no vsync, airfield of Altis). There, 148 / 142 / 130 FPS became 109 / 111 / 95. Measure this only with the game in front: without the focus Arma limits itself to about 58 FPS.

### How it works

- **Time, groups and around whom** work as for the strikes. All objects of a shower come down around the same random player of the group. The number of showers is proportional to the intensity.
- **Flight:** a start, a velocity, a gravity and a drag. The server follows this way in lines until something stops it, and sends the flight with the impact in one event. Every client calculates the same way from it, so all see the impact at the same place.
- **What stops an object:** the ground, roofs, walls, trunks and the sea. At a wall it falls down. Crowns of trees, units and vehicles don't stop it.
- **`distanceMin`** counts for every player who counts as a target, and for the whole way, so a harmless object never flies through one of them. It can fly through a Zeus next to normal players.
- **On the client** an object is a local simple object without collision, so it can't push a player or stop a car. A roadway LOD would stay solid, so only models without one are used. A trail goes on for `burnTime`, with a fifth of the particles, and at the end of `lifeTime` the object sinks into the ground. One per-frame handler moves all objects and ends with the last one.
- **End of the storm:** all objects of the slot disappear at once, also those in the air. Those can't harm anything any more.
- **Bang for other effects:** the server knows the place and the time of the impact when it sends the flight. At that time it raises `storm_core_noise` with the place, once per object, see [Events](#events). Below a wall this is the hit at the wall, before the object falls to the ground.
- **Models and sounds** are from the base game (`a3\structures_f`, `a3\sounds_f\weapons\hits`), except for:
  - The hailstone, made by `extras/models/make_hailstone.py`: the game has no small ball of ice.
  - The wreckage, made by `extras/models/make_wreck.py` with a metal texture of the game.
  - The rocks, made by `extras/models/make_rocks.py` with the lava texture of the game. The rocks of the game are groups of boulders, 5 to 12 m wide, which look odd when they are scaled down. Nearly all of its small stones have a roadway LOD, or moss on one side.

### Damage

- Only with a preset that has damage, and only as much as the CBA setting "Damage from debris" (`storm_fx_debris_set_damage`, server, global) allows. 0 % makes every preset harmless.
- The server finds units and vehicles at the moment of the impact, and sends each one its damage, so it counts once. With ACE medical a unit gets one wound like from a blow (`punch`). `storm_core_fnc_addDamage` does this for the strikes too.
- **Roofs protect** units and vehicles, as long as the building doesn't collapse: everything that would stop an object does. Crowns of trees and other debris don't. That is why `storm_core_fnc_isOutside` isn't used here.
- Below a wall, the damage comes when the object reaches the ground.
- **Never harmed:** spectators, headless clients, everything invulnerable or hidden, the crew of a vehicle that isn't destroyed, mines and explosives. A Zeus is [harmed like everyone else](#who-is-harmed). Buildings only with `damageBuilding`, see [Meteors](#meteors).

### Limit

At most 40 objects at once on a client. For a new one, the oldest disappears. Objects that come down further than 1,500 m from the camera aren't created at all, a large meteor not further than 5 km, everything of a [break-up](#space-debris) not further than 6 km, objects below 20 cm like hailstones not further than 40 m. The damage doesn't depend on it. At intensity 1, `Rocks` has about 20 live objects per group of players, `Debris` about 4 and `Hailstones` about 20. Objects below 20 cm also sound different: quieter, with their own recordings of hail, and their preset is only heard within 60 m.

Measured in the suite `debris`, rocks with both trails and a light, script time per frame: 0.25 ms for 10 objects, 0.48 ms for 20 and 0.87 ms for 40. The game stayed at 100 FPS each time, which seems to be its cap there, so the frame rate shows no difference.

## Marks on the ground

`storm_core_fnc_placeMark` leaves a burnt spot or a crater where a lightning or a glowing rock came down. Every client creates it on its own from the event of the impact, so nothing is synchronized. The direction and the size come from the position or the flight, so all players see the same.

- Models of the game: `decal_scorchmark_01_small_f` and `shellcrater_01_f`, as simple objects without collision, scaled and tilted with the slope. The crater is raised a bit, or the ground would hide its pit.
- The model of the crater has a roadway LOD, which stays solid without collision: one walks over its rim. So a crater is at most 2.4 m wide, and a larger impact gets a burnt spot of its full size around it. The rim then lifts a unit by up to 8 cm. Units and cars aren't slowed down. At 3.6 m it was 18 cm.
- The grass on a mark is gone as long as the mark is there (`Land_ClutterCutter_...`), otherwise it would hide the mark.
- Only on the terrain: not on water, roofs and in trees. On a road it is always a burnt spot.
- At most 60 at once, the oldest makes room. They stay after the storm until their time is over. Late joiners don't see the ones from before.

## Leaf fall

Leaves fall from trees near the players and sail away with the wind (#40). Players read "Leaf fall" ("Laubfall" in German), the code uses the scientific term, leaf abscission (#273). Effect `leafabscission`, preset `storm_fx_leafabscission_Wind`. It follows the [signal](#signals) `wind`: more wind gives more trees, a wider radius and more leaves. It is separate from the particle preset `Branches`, which follows the player. Both stay.

| Entry of a preset | Meaning | `Wind` |
|---|---|---|
| `maxTrees` | Trees with leaves around a group of players at intensity 1. A lone player gets half, a group of 4 or more all | 12 |
| `radiusMin`, `radiusMax` | Metres around a player in which trees are chosen, near intensity 0 and at 1 | 80, 120 |
| `distanceMin` | No tree closer than that | 5 |
| `lifeMin`, `lifeMax` | Seconds a tree drops leaves before another one takes over | 15, 50 |
| `signal`, `signalMin`, `signalMax` | What the leaves follow, and the values for intensity 0 and 1 | `wind`, 4, 15 m/s |
| `intervalMin`, `intervalMax` | Seconds between two leaves of a tree at intensity 1 and near 0. A large crown drops more | 0.4, 6 |
| `leaves`, `needles`, `bush` | Cloudlet for each kind of plant, `""` for nothing | own leaves |

- **Shared code:** groups, choice of the trees, the list and the loops are in `core_placement`, see [Shared placement](#shared-placement). `fx_leafabscission` only brings what belongs to leaves: which plants, how many, the fog, and the particles.
- **The server picks the trees,** every 2 seconds, so all players see the leaves on the same tree. The particles are local and not identical, which is fine. Every client gets the list, and then only what changes in it; the intensity in it moves in steps of 0.1.
- **Around whom:** the normal players, see [Around whom](#around-whom). A Zeus and a remote-controlled unit only get leaves of their own when no normal player is connected.
- **Groups:** players within the radius of each other share their trees. A tree stays for a random time between `lifeMin` and `lifeMax`, then another one takes over, which reads like single gusts. A tree is also dropped when it is destroyed, when no player is within `radiusMax`, or when the intensity goes down.
- **In fog** (Zorn, 2026-12-28) only trees that can be seen drop leaves: the radius ends where the sight ends (`storm_core_fnc_getVisibility`), but at least 15 m. In a full sandstorm the sight is about 13 m. Plus trees in a second place upwind of it, up to about twice as far away. Nobody sees those, but the wind carries their leaves past the player. The view distance of the video settings doesn't matter, it is always further than `radiusMax`.
- **Plants:** trees and bushes of the terrain (`nearestTerrainObjects`), not destroyed or hidden. Only a few random ones are looked at closely, so a forest costs no more than a field. Placed trees only through a module.
- **Groups next to each other** never take trees from each other: the groups are formed the same way every time, and every tree belongs to the group whose first player is nearest.
- **Kind of plant:** a class per model in `CfgStorm_Trees` (`kind`, and the crown box `center` and `size`), otherwise words in the model name (`pinus`, `fir` ... are needles; palms, cacti and dead trees drop nothing), otherwise leaves, a bush small leaves. Without a class, the crown is the upper part of the bounding box (about 60 to 80 % of the height, for a bush only 60 to 70 %, and 35 % of the width), and the leaves start in a box whose corners stay inside it. The classes for the models of the game come later from a config session in game, like the ACRE relays.
- **Client:** a particle source in the crown of every listed tree within 400 m of the camera. All of them together drop at most 20 leaves per second; above that every interval is stretched by the same factor (see the particle limit). Gone at once when the tree is destroyed or leaves the list. The client setting `storm_fx_leafabscission_set_strength` makes fewer leaves, 0 % none.

### Three ways to start it

1. **Storm:** the storm forces it for its duration (slot `leafabscission`). Which storms do it is in the table under [Storms of the mod](#storms-of-the-mod).
2. **Background:** the server setting `storm_fx_leafabscission_set_background`, off by default. Leaves fall whenever the wind is above `signalMin`, also without a storm.
3. **One tree:** `storm_fx_leafabscission_fnc_addTree` (public, any machine) gives one tree leaves with a preset, intensity and duration, -1 until the mission ends. Such a tree doesn't wait for the wind. `storm_fx_leafabscission_fnc_removeTree` takes them away. The Eden module `storm_fx_leafabscission_Tree` uses a synchronised object or the nearest plant within 15 m; the Zeus modules `..._Tree_Few` (intensity 0.3) and `..._Tree_Many` (1) take the nearest plant until the mission ends. The module stays at the tree as a helper: when a Zeus deletes it, the leaves stop at once. Placing another one on the same tree takes the leaves away too. Scripts can pass a helper object of their own. A tree of a module drops leaves even if it is a palm.

**Helper objects** (Zorn, 2026-12-29): while there is a Zeus, every tree that drops leaves has a helper with the storm icon, named "STORM: Leaf fall". For trees of the modules it is the module, for all others a plain logic of the server (`storm_fx_leafabscission_fnc_updateHelpers`). Every Zeus can see and delete it, also one that comes later (within 2 seconds). Deleting it stops the leaves of this tree for everyone at once. No storm and no background chooses the tree again until a storm ends or nothing wants leaves any more; a module or `addTree` can still use it. When the server ends a tree itself, it deletes the helper and the tree stays free.

**Both layers at once** (see #41): the storm and the background don't add up. The one with more trees (intensity times `maxTrees`) picks the trees, see [Signals](#signals). A tree of a module counts once, with the stronger intensity. The end of a storm leaves the background and the modules alone: the loop on the server stops only when none of the three wants leaves.

## Birds

Flocks of crows sit in the plants near the players, call, and flee from noise and from storms (#267). Addon `fx_avifauna`; avifauna is the word for the birds of a region. Like the leaf fall it is there without a storm, and a storm is only one of the things that drive the birds away. This section says what is built. The reaction to people, the following flock and the ominous flight come with later steps of 0.6.7.

**Who turns them on.** The birds are off by default. Each of the three values "Birds" (off, as the terrain says, on every terrain), "Amount" and "Sensitivity" comes from the first of these that has one: a script variable on the server (`storm_fx_avifauna_mode`, `_amount`, `_sensitivity`), the module of the mission (`storm_fx_avifauna_Mission` in Eden, which fills `storm_fx_avifauna_module`), the CBA setting of the server. So a script, a mission maker or a server admin can turn them on, also in a game mode without access to the mission file.

| Setting | Who | Meaning | Default |
|---|---|---|---|
| Birds (`set_mode`) | Server | Off, as the terrain says, on every terrain | Off |
| Amount (`set_amount`) | Server | 0 to 200 % of the flocks | 100 % |
| Flocks at most (`set_flocksMax`) | Server | Flocks on the whole map that a player is near. If the groups of players together want more, each gets its share | 12 |
| Flocks in the air at most (`set_airMax`) | Server | Groups that are shown flying near the same players. One more only falls silent until it has landed. Pairs always fly | 3 |
| Sensitivity (`set_sensitivity`) | Server | 0 to 200 %, one factor for the distances and the points of all causes. 0 %: only storms and modules drive birds away | 100 % |
| Quiet time (`set_quietTime`) | Server | 0 to 200 % of the time the fright needs to halve, so how long the birds stay away | 100 % |
| Crows over the fallen (`set_fallen`) | Server | Crows circle over a place with several dead, see [Circling crows](#circling-crows) | On |
| Mark players (`set_mark`) | Server | Crows circle over players who are down: off, the unconscious, the unconscious and the dead. It gives their position away | Off |
| Volume (`set_volume`) | Client | 0 to 100 % | 100 % |
| Visible birds (`set_visible`) | Client | 0 to 100 % of the birds of each flock that flies. Above 0 % at least one. 0 % only leaves the calls | 100 % |

### Flocks

- **The flocks are the only record.** The server keeps them in `storm_fx_avifauna_record` (id to flock, see `storm_fx_avifauna_fnc_addFlock` for the keys). There is no second list of trees or places.
- **Two kinds** (`CfgStorm_Avifauna >> Kinds`): a `group`, whose number of birds follows the height of its plant, and a `pair`, which holds on to its tree. A terrain says how many flocks it has and which share of them are pairs (`Terrains`): Livonia 1, Altis 0.6, a desert 0. A terrain without a class is estimated once from its trees (`storm_fx_avifauna_fnc_estimateTerrain`) and never gets 0. "On every terrain" gives a terrain with 0 an amount of 0.3 where its plants are tall enough. A mission or another mod can add classes.
- **Where:** `core_placement` picks the plants, as for the leaves: 6 flocks for a group of 4 or more players at "Amount" 100 % on a terrain with amount 1, within 400 m, none closer than 40 m, ahead of players who move. A flock keeps its plant for good. What the server places by itself is placed around the normal players, see [Around whom](#around-whom).
- **Memory:** a flock that no player is near any more is only remembered, for 30 minutes (`memory`): the other machines don't know it. When players come back, it gets its plant back before a new flock is made, so the same crows sit in the same tree. A remembered flock doesn't count for the group of players, so it never makes one have too many.
- **For every machine:** a flock that a player is near is one value in the namespace `storm_fx_avifauna_flocks`, which is public and so also reaches a machine that joins later: `flock_<id>` is `[revision, kind, count, seed, mood, position ASL, flight]`. Everything a client plays follows from this value and the time: which bird calls when, with which sound and pitch, and where the flock is on its flight. So all players hear the same crows at the same place, and the server sends nothing while a flock only sits.
- **Calls:** by day only. More in the half hour after sunrise, less in rain, and less when a storm builds up. An uneasy flock calls more.
- **Calm moves:** by day a calm group moves to a free plant 100 to 400 m away every 7 to 25 minutes (`moveMin`, `moveMax`), which is its home from then on. Of the new flocks 30 % are not in their plant yet and fly in from 1500 m (`arriveShare`).

### Fright

Every cause has a distance and points (`CfgStorm_Avifauna >> Causes`). Nobody on foot drives the birds away.

| Cause | Within | Points |
|---|---|---|
| Shot | 200 m | 2, beyond 100 m 1 |
| Suppressed shot | 50 m | 1 |
| Bullet that passes | 20 m beside the flock, up to 300 m from the muzzle | 4 |
| Explosion, lightning strike, impact of debris, exploding vehicle | 400 m | 4 |
| Vehicle with its engine on | 30 m | 1 |
| Aircraft with its engine on, below 100 m | 150 m | 1 |
| A neighbour flock that flees | 150 m, with a chance of 70 %, 1 to 4 s later, and only once | 1 |
| Earthquake of the Zeus module of ZEN | 700 m around every player who feels it | 1, 2, 4 or 8 by its strength |

- **Two sums:** a flock adds up its points, and so does the place: every 200 m cell of the map where something loud happened. Both halve every 5 minutes. A flock is as afraid as the larger of the two, so one that comes to a place where a fight is going on is afraid from the start. The place alone never makes a flock leave the area.
- **Four levels** by the sum (`level2`, `level3`, `level4` of the kind: 2, 4 and 20 for a group):
  1. Startled: it circles for 20 to 60 s and comes back into its plant.
  2. Nearby: to a free plant 100 to 400 m away, on the side away from the cause.
  3. Retreat: to a plant 600 to 1500 m away. The flocks of an area share one retreat, and it is remembered for the mission.
  4. Gone: it leaves the area, 3000 m far. The other machines don't know it until it comes back.
- **Back home** when its home is calm again (the sum is below `calm`) and no storm keeps it away. A flock that was gone flies in from 1500 m. A flock that is away and disturbed again goes one level up, and from a retreat to another one.
- **Uneasy first:** a cause up to 1.5 times its distance away (`uneasyShare`), or a neighbour that flew, makes a sitting flock uneasy for 90 s: it calls more and stays. After every flight it is uneasy too.
- **Take-off:** one bird warns with a sharp call, and 0.6 s later the wings of all are heard, louder for more birds. For 3 s nothing makes the flock take off again.
- **Getting used to it** (`Habits`): every take-off from a vehicle or an aircraft (3 times) or from a far shot (5 times) makes that cause count less, down to nothing. So a convoy no longer lifts the flock beside the road, and crows at a firing range ignore far shots. A bullet that passes, an explosion, a lightning strike or debris end that at once (`alarms[]`).
- **A vehicle that stays** gives its point again each time the flock wants to land, so the flock circles on until it is used to it or has moved away.
- **No new flock** where the place is not calm.

### Who notices what

- **Shots:** the machine of the shooter decides. It handles `FiredMan` and `Fired` of its own units, at most one shot per unit in 0.3 s, and looks in the public namespace whether a flock would notice. Only then it sends an event to the server, so a firefight far from any flock costs no network traffic. The points of the places are added up per cell on each machine and sent every 10 s.
- **Suppressed:** the weapon in the hands has a muzzle attachment. Weapons that are suppressed by their build count as loud.
- **Explosions:** the projectile of an explosive ammunition gets the handler `Explode` on the machine of the shooter. A destroyed vehicle counts on the server (`EntityKilled`).
- **Lightning and debris:** `fx_lightning` and `fx_debris` raise `storm_core_noise` in `core`, see [Events](#events). `fx_avifauna` listens there, so the effects don't know each other.
- **Vehicles and aircraft:** the server looks around every flock that a player is near, every 2 seconds. Static weapons and parachutes don't count.
- **Earthquakes** (Zorn, 2027-01-02): the quake of ZEN comes as `storm_core_noise` with the kind `"earthquake"`, once for every player who feels it. What arrives within 15 s is one quake, and a flock gets its points once (`storm_fx_avifauna_fnc_quake`). The flocks go up in the first second, all around and in any direction: a weak quake only lifts them, a strong one sends them to their retreats. The place doesn't remember a quake. There is no premonition here, because the quake starts with the event; for minutes of warning a Zeus uses "Ominous flight of birds" before it.

### Flight

A flight is part of the value of the flock: `[pattern, from ASL, to ASL, time of the take-off, seconds, metres it rises]`, with the patterns `startle`, `nearby`, `retreat`, `leave`, `home`, `arrive` and `move`, and `circle` for [crows that circle over a place](#circling-crows). Every machine works out the same path from it and from the seed of the flock (`storm_fx_avifauna_fnc_getPosition`): whole circles that start and end in the plant for `startle`, otherwise an arc to one side with small turns, never below the ground or the sea. The calls and the birds follow the flock along this path. The speed is 11 m/s plus half of the wind along the way, and at least 6 m/s.

The birds fly this path, so nothing on it is faster or steeper than a crow flies:

- **Up and down:** a flock climbs after its take-off and sinks before its landing at 3 m/s on average and 4.5 m/s at most, without a jolt at either end. A short flight therefore stays low: 100 m to the next tree rise by 4 to 8 m, not by 25 to 33.
- **Circles:** a startled flock flies whole circles at 9 m/s, so it comes back to its plant from the side it left it. The shorter the flight, the smaller the circle: 29 m for 20 seconds.
- **Turns:** one small turn per 120 m of the way, up to 8 m to each side and never more than a twentieth of the way.
- **Low flight:** 12 m above the ground at least, but next to its plant a flock is as low as the plant: the limit grows by 3 m per second from both ends.
- Worked out for flights of 60 to 1,500 m and circles of 20 to 60 seconds: at most 13.8 m/s between two plants and 11.3 m/s in a circle.

### Visible birds

A player sees the birds of a flock while it flies (`storm_fx_avifauna_fnc_showFlight`, `_moveBirds`, `_getBirdPosition`). A flock that sits is only heard.

- **Only in the air:** the crow of the game has no pose for sitting, it spreads its wings wherever it is (crow test of 2027-01-02). So a bird is created when it leaves the plant and deleted when it lands in it. The crown hides both.
- **Objects of each machine:** every machine with a screen creates its own birds with `camCreate`, of the class `storm_fx_avifauna_Crow`: the crow of the game without its own call. Nothing is sent for them. The flight in the value of the flock is enough, and every machine shows the same.
- **Position, direction and velocity in every frame.** The crow test compared the ways to move a bird:

| Way | Result |
|---|---|
| Steering of the game (`camSetPos`) | Doesn't hold a path: −2 to 25 m/s, the birds bunch, and none lands |
| Simulation off, or a simple object | Frozen with spread wings |
| Position in every frame | Exact, but the game moves the bird up to 8 cm against it between two frames, and it flies at 5 km/h by its own count |
| Position, direction and velocity in every frame | Exact to 0.2 m, the bird beats its wings and leans, 39.6 km/h by its own count. **Chosen** |
| `setVelocityTransformation` | No better than the line above |

- **A flock is strung out along its path:** every bird takes off 0.25 s after the one before and lands as much later. On the way it is 1 to 4 m beside the path, on a side that changes slowly. Nothing of that in the plant, so the birds come out of one place and go into one.
- **It turns to where it flies** and leans into the turn, by its speed and how fast it turns, 50° at most.
- **A new flight while the birds are in the air:** they are the same birds. They turn to the new path and follow each other closer, and none is faster than 1.6 times the flock, so none jumps. Those that were still in the plant come out at once.
- **Which flocks:** the message of a take-off shows a flock within 800 m of the camera (`drawDistance` of the species). In the crow test, in a window of 1720 x 696, a crow was a dot of one or two pixels at 200 m and not to be seen from 400 m on. A screen with twice as many lines shows the same dot at twice the distance, so 800 m is where a flock stops being worth its birds. Once a second a machine looks for flocks that fly and that it doesn't show: it joined later, or the flock came nearer. Beyond 1,000 m the birds are deleted, and within a second when the server takes the flock away.
- **Limits:** "Flocks in the air at most" is the limit of the server, "Visible birds" the share of each flock a player wants to see.
- **Cost:** in the crow test 120 birds moved in every frame cost no frame (56 to 58 per second in every scene) and about 1 ms of script per frame, 6 to 30 birds less than the timer shows. The birds of a flight work out more per bird than that test did. What they cost is measured in the test run of the milestone.
- One handler per frame moves all birds, and it only exists while a flock is shown.

### Storms

The effect `avifauna` runs on the server and has `inEveryStorm = 1`: every storm uses its default preset `storm_fx_avifauna_Scare`, so a storm whose config says nothing about birds never leaves them calm (Zorn, 2027-01-02). A storm takes the birds out with `avifauna = "";` and weakens the effect with `avifauna_coef`.

| Entry of a preset | Meaning | `Scare` |
|---|---|---|
| `quietFrom` | Intensity from which the flocks call less | 0.1 |
| `quietRate` | Share of the calls that is left at `retreatMax` | 0.25 |
| `retreatMin`, `retreatMax` | Between these intensities the flocks go to their retreat, each at its own limit | 0.35, 0.7 |
| `leaveMin`, `leaveMax` | Between these they leave the area, each at its own limit | 0.7, 0.9 |
| `returnShare` | A flock comes back when the intensity is below this share of its limit | 0.8 |

The limits of a flock follow from its seed, so the flocks go one after the other while a storm builds up, with the wind, and come back slowly after it. A new flock in a storm that it would flee from is created gone. The storm changes nothing about how many flocks the players get.

**Premonition** (Zorn, 2027-01-02): birds feel some things before they happen, as before an earthquake. The preset `storm_fx_avifauna_Premonition` has the limits `leaveMin = 0.01` and `leaveMax = 0.06` and no retreat: the flocks leave the area at the very beginning of the storm, one after the other, when nothing of it shows yet. For the players it is the first sign that something is coming. With the usual build-up of 10 minutes to full intensity they go between its 6th and its 36th second; the meteors of `MeteorShower` fall from the start, about once a minute at first. A storm that builds up within seconds sends all flocks off at once. The storm itself is not delayed, so the warning is never longer than the build-up allows. For a warning of several minutes before a storm there is the module "Ominous flight of birds".

What the storms of the mod say (all others say nothing, so the birds flee from them):

| Storm | Line | At full intensity |
|---|---|---|
| `CalmSnowfall` | `avifauna_coef = 0.4;` | The flocks call less, a few go to their retreat |
| `DustHaze`, `Heatwave` | `avifauna_coef = 0.3;` | The flocks only call less |
| `GroundBlizzard`, `Monsoon` | `avifauna_coef = 0.6;` | Most flocks go to their retreat, none leaves the area |
| `DenseFog`, `IceFog` | `avifauna = "";` | The birds stay as they are |
| `MeteorShower`, `Armageddon`, `AshRain` | `avifauna = "storm_fx_avifauna_Premonition";` | All flocks are gone before the first impacts or the first ash |

### Circling crows

Crows circle over a place or over an object, and follow the object (`storm_fx_avifauna_fnc_addCircle`, `..._fnc_removeCircle`). Three things use it: a script or the module "Birds: circle of crows", the crows over the fallen, and the crows that mark players who are down.

- **The flock:** a group of 6 to 12 crows without a plant, with the key `circle` (target, end, cause, height). It is there whatever "Birds" says, like a bird tree, and it doesn't count for "Flocks at most" or "Flocks in the air at most". A script or a module can let crows circle in a zone without birds; the fallen and the marks don't start there.
- **The flight** has the pattern `circle`, with the centre as its target and the height above it (25 to 45 m) as its rise. It never ends by itself (`CIRCLE_TIME`): the server sends the next flight. The crows come in from 1,200 m away, 90 m up, straight to where their way touches the ring, and are as slow as on the ring when they get there (11 m/s down to 9 m/s). From inside the ring they turn at once and the turn widens until it is the ring. The ring is 25 to 45 m wide, from the seed of the flock, and no perfect circle: it gets 15 % wider and narrower and 4 m higher and lower. Worked out for 10 starting points and 3 sizes: at most 11.0 m/s, 4.5 m/s up or down.
- **Following:** when the object is more than 15 m from the centre, the server sends a new flight to the new centre, at most every 10 seconds. The crows keep up with people on foot. A vehicle leaves them behind, and they catch up when it stops.
- **How it ends:** when its time is over (10 to 20 minutes by chance, a number of seconds, or never), when its object is gone, when a Zeus deletes its helper, or with `removeCircle`. The crows fly calmly to a plant 100 to 400 m away, which is their home from then on: there they are a flock like any other, and with "Birds" off the server forgets them when they have landed. Without a plant they leave the area.
- **Fright:** a shot, a bullet, an explosion, lightning or debris drives them away like a flock that sits, but they are never only startled, because there is no plant to come back to. The plant or the retreat they flee to is their new home, and if there is none they are gone for good. A vehicle, an aircraft and a neighbour flock that takes off change nothing for crows in the air. "Scare a tree" takes crows that circle too.
- **Storm:** a storm that this flock would flee from, to a retreat or out of the area, sends the crows out of the area for good, with the wind. They have no home to wait in.
- **Sound and look:** the mood of the flock is `uneasy`, so it calls 8 times a minute with mixed calls, and there is no sentinel and no sound of wings when the circle starts. The birds are those of any flight, see [Visible birds](#visible-birds): they follow each other on the ring a quarter of a second apart, so 12 crows are a string of about 25 m. Spreading them around the whole ring needs a place of its own for each bird, which is left for the fine-tuning of the looks.
- **Helper for Zeus:** the module is the helper of its circle. A circle of a script gets the helper of the server while there is a Zeus, and it moves with the centre. Deleting it ends the circle as above, and nothing is kept empty afterwards.

**Crows over the fallen** (setting "Crows over the fallen", on by default, `storm_fx_avifauna_fnc_updateFallen`). Every 30 seconds while the birds are on, the server looks for 3 dead within 30 m of one of them. Crows come when all of this holds:

- It is day, and no storm is on.
- Every one of them has been dead for 5 minutes. The server counts from when it first saw the body, so the dead of a fight before the birds were turned on count from then.
- No noise in the cells around the place for 5 minutes (shots, explosions, lightning, see [Fright](#fright)).
- A player is within reach of the flocks (400 m and the margin), and the place is in no zone without birds.
- Fewer than 2 such circles exist, and the place is more than 150 m from every place that had one before.

A body counts once, the dead in a vehicle don't count, and the crows stay 10 to 20 minutes. One circle per look, so a battlefield gets its crows one after the other.

**Crows mark players** (setting "Mark players": off, unconscious players, unconscious and dead players; off by default because it gives a position away, `storm_fx_avifauna_fnc_updateMarks`). By day and while the birds are on, crows circle over a player who has been down for 60 seconds, and stay until the player is up again. Unconscious is what ACE says (`ACE_isUnconscious`) or the game (`lifeState`). During a storm no crows are sent; they come when it is over.

- Once each time a player goes down: crows that a shot drove away don't come back.
- With "unconscious and dead" the body of a player gets crows 60 seconds after the death, for 10 to 20 minutes, and crows over a player who dies under them stay that long. The server knows the body of a player because it marks the units of all players while the setting is on (`storm_fx_avifauna_isPlayer`, on the server only): the body of a player who died before that gets none.
- With "unconscious" the circle ends when the player dies.

### Modules and script functions

The modules are in the category of the storm module. A Zeus module has no attributes, so there are variants of it, as for the leaf fall. Every module only calls a script function, and those can be called on any machine: the server does the work.

| What | Eden | Zeus | Script |
|---|---|---|---|
| Birds in this mission | `storm_fx_avifauna_Mission`: "Birds", and "Amount" and "Sensitivity" in percent, 0 to 200. Once per mission, the last one counts | | `storm_fx_avifauna_mode`, `_amount`, `_sensitivity` on the server |
| Bird tree | `..._Tree`: group or pair, "Used to noise" | `..._Tree_Group`, `..._Tree_Pair`, and each as `..._Tame` | `storm_fx_avifauna_fnc_addTree`, `..._fnc_removeTree` |
| Scare a tree | `..._Scare`, also with a repeatable trigger | `..._Scare_Zeus`, gone after use | `..._fnc_scare` |
| Remove flocks | `..._Remove`: radius (0 is the whole map), fly away or gone at once, and what happens afterwards | `..._Remove_Away` and `..._Remove_Instant` (300 m), `..._Remove_All_Away`, `..._Remove_All_Instant` | `..._fnc_removeFlocks` |
| Circle of crows | `..._Circle`: birds (0: 6 to 12) and minutes (0: as long as the module exists), also with a repeatable trigger | `..._Circle_Zeus`: on a unit, a vehicle or a place, until a Zeus deletes it | `..._fnc_addCircle`, `..._fnc_removeCircle` |

- **Bird tree:** a synchronised object comes first, then the nearest standing plant of the kind within 15 m, then the place of the module itself: crows on a tower, a wreck or a pole. A place is as tall as it is above the ground, and the number of birds follows the height. The flock is fixed (`isFixed`): it is there whatever "Birds" says, doesn't move by itself, isn't forgotten and doesn't count for the limits. It still flees from noise and storms and comes back, and it goes when its tree or object is destroyed. A home has one flock: setting it again replaces the first, and a Zeus who places a module onto a bird tree takes the flock away. Two places within 3 m are the same (`PLACE_RADIUS`).
- **Used to noise** (`isTame`): for crows at an airfield or a base. The flock is used to everything of `Habits` from the start (vehicles, aircraft, shots far away), and no alarm ends that. A shot nearby, a bullet, an explosion, lightning, an earthquake and a neighbour that takes off frighten it as usual.
- **Scare:** the nearest flock within 100 m that sits or circles over its plant takes off and lands in a plant nearby, away from the place, and neighbours may follow. It works whatever "Sensitivity" says and also for a flock that is used to noise. The flock gets the fright of level 2, so it stays away for some minutes.
- **Remove:** every flock goes whose home or whose place right now is within the radius, also a bird tree. "Fly away" is the flight out of the area, and the flock is deleted when it is gone (`isRemoved`). A flock that no machine knows goes at once.
- **Zones without birds** (`storm_fx_avifauna_zones`, `storm_fx_avifauna_fnc_isBlocked`): after "Remove" new flocks may come at once, after a time, or not while the module exists. In a zone the server puts no flock of its own, and no flock flees to a plant or a retreat in it. A bird tree can still be set there. The Zeus modules always make a zone that lasts as long as the module: a Zeus who wants birds back deletes it. Every Zeus can do that, also one who comes later.
- **Circle of crows:** see [Circling crows](#circling-crows). In Eden the crows circle over the first synchronised unit, vehicle or object and follow it, otherwise over the place of the module. A Zeus places the module on a unit or a vehicle, and it goes with it (`curatorCanAttach`), or on the ground. When the crows are driven away, the server deletes the module of the Zeus; the one of Eden stays, so a trigger can start it again. Calling it again for the same object or place goes on with the same crows.
- **At the start of a mission:** the modules for a bird tree, for scaring and for a circle wait until the mission runs. "Remove" acts at once. So a "Remove" module without a trigger never takes a bird tree of Eden away, and one that a trigger starts later does.
- **Helper objects:** as for the [leaf fall](#leaf-fall). While there is a Zeus, every flock has a helper named "STORM: Birds" at its home: a bird tree or a circle of a module has the module itself, one of a script a plain logic of the server, and so has every flock that the server places around the players, while a player is near its home (`storm_fx_avifauna_fnc_updateHelpers`). So a Zeus can take any flock away, as any tree of the leaf fall. The helper stays at the home while the flock is away, and goes along when the flock gets another home. Every Zeus can see and delete it. Deleting it takes the flock away at once, and for 10 minutes the server puts no flock of its own within 2 m of where the birds sat (`HELPER_BLOCK`, `HELPER_RADIUS`). With 12 flocks on the map that is at most 12 logics more, and none without a Zeus.
- The modules show the animal icon of the game until the birds have their own.

### Sounds

22 sounds of crows and of wings in `addons/fx_avifauna/data`, all CC0, with their sources in `LICENSE.md` there. They are played in 3D with `playSound3D`, local to each machine.

### Testing

The suites `avifauna` (settings, control chain, flocks around a player, memory, limits, calls) and `avifaunaFright` (points, levels, the way back, habits, the limit in the air, vehicles, the machine of the shooter, lightning, storm and premonition, earthquake) and `avifaunaModules` (bird tree, used to noise, scaring, removing, zones, the module of the mission, helpers for Zeus) and `avifaunaShow` (a bird on the path of its flock, the objects of a flight from take-off to landing, a new flight in the air, the setting, the distance, a flock that is taken away) and `avifaunaCircle` (the path onto the ring, a circle over a place and over an object that moves, how it ends, fright, storm, removing, the fallen, the marks, the modules, the helper) of the autotest mission. In `avifaunaCircle` civilians of the test stand in for the dead and for a player who is down. The functions of the modules are called by hand there: what Eden and Zeus show of them is nothing a test can tell.

The multiplayer test has a part for the birds (`tools\mptest-local.ps1 -Options only,birds`, `fn_scenarioBirds.sqf`, tests B01 to B07). VR has no trees, so invisible helipads stand in for them and the scenario says which one a flock finds. It checks what only several machines can show: every client knows the same flocks as the server and works out the same calls and the same place of a flock in the air, one disturbance is one take-off for every client, a flock stays away while it is afraid and comes home when it is calm, a storm drives all flocks away and they come back after it, what six flocks in the air cost in frames on the clients and the server, a player who joins while a flock flies sees its birds in the right place, and after the flocks were removed from a client no flock, bird or handler is left on any machine. A bird tree and the removal are called from a client there, so the public functions are tested over the network.

## Fires

Fires burn around the players for a while, then others start elsewhere (Zorn, 2026-12-29). Effect `fires` in `fx_fires`. They harm nothing, and nothing burns down.

| Entry of a preset | Meaning | `Firestorm` | `Wildfire` |
|---|---|---|---|
| `maxFires` | Fires around every group of players at intensity 1, also for a lone player | 10 | 6 |
| `plantShare` | Share of the fires that burn in a tree or a bush | 0.35 | 0.5 |
| `largeShare` | Share of the other ones that are large. The rest burns flat in the grass | 0.5 | 0 |
| `radius`, `distanceMin` | Metres around a player in which fires start, and none closer than that | 300, 50 | 120, 20 |
| `lifeMin`, `lifeMax` | Seconds a fire burns | 60, 300 | 60, 300 |

- **The server picks the places,** every 2 seconds, so all players see the same fires. Choice, list and showing are those of the [shared placement](#shared-placement), with the type `fires`. Flames, smoke, embers and lights are local.
- **Around whom:** the [rule for all placed effects](#around-whom). Players within half the `radius` of each other are a group and share their fires. With the whole `radius`, two players with a few hundred metres between them would get only half as many. Where the areas of several groups overlap, their fires count together: a group only gets a new one while fewer than `maxFires` are within `radius` of its first player, no matter whose they are. Otherwise a player between many groups would have the fires of all of them.
- **One after the other:** a group gets at most one new fire every 2 seconds. When it has too many because the storm gets weaker, they go out at the same pace, first the ones that would end soonest. A fire also goes out when its time is over or when no player is within 1.5 times `radius`.
- **Where:** a plant of the terrain within 40 m of a random place, or the ground. Flat fires need a ground where grass grows and no road. A plant from 4 m height on burns in its crown.
- **Embers** fly up from every fire, live for about 25 seconds and go far with the wind.
- **Lights:** the game handles only a few at once, so at most 4 fires have one: the closest ones, and a large fire counts as three times closer. Fires within 40 m of each other share a light, which gets brighter for it. More can exist for the 6 seconds in which old ones fade.
- **How the light falls off** (Zorn): very bright at the fire, then it drops fast, and a weak rest goes on. That is the linear part of `setLightAttenuation`; it ends at 70 m, at 120 m for a large fire. Three to ten times brighter, whole villages were orange.
- **At the end of the storm** all fires go out, and the lights fade.
- **Lightning in `Firestorm`:** `Dry` strikes about every 40 seconds. What it burns has a small light of its own that doesn't count here, so it burns for only 60 seconds.

## Streamers

Sand and snow blow over the ground in long, thin bands, in short gusts: the streamers (#261). Effect `blowing` in `fx_blowing`, presets `SandStreamers` and `SnowStreamers`. Until 0.6.2 they were particles that every client placed on its own. Now the server finds the spots, so all players see the same gust at the same moment.

| Entry of a preset | Meaning | Both presets |
|---|---|---|
| `cloudlet`, `cloudletNight` | `CfgCloudlets` class with the list of its models, by day and at night | Sand, snow |
| `spots` | Spots around every group of players at intensity 1, also for a lone player | 12 |
| `interval` | Seconds between two streaks, all spots together | 0.019 |
| `radius` | Metres around a player for the spots | 20 |
| `windTime` | Seconds that the streaks start upwind of the spot | 2 |
| `height`, `placeHeight` | Metres above the ground, and how much higher at most | 0.1, 0.06 |
| `burstTime`, `pauseTime` | Seconds that a spot blows, and seconds until it does again | 2.5, 4 |
| `lifeMin`, `lifeMax` | Seconds that a spot stays | 8, 16 |
| `signal`, `signalMin`, `signalMax` | What the streaks follow, and the values for intensity 0 and 1 | `wind`, 5 to 14 m/s for sand, 3 to 8 for snow |

- **They follow the wind,** see [Signals](#signals). In a storm, its intensity is the limit. Without a storm, they blow if the server setting `storm_fx_blowing_set_background` names what lies on the ground: sand or snow. It is off by default, because STORM can't know that. Storm and setting don't add up, the one with more spots counts.
- **The server picks the spots,** every 2 seconds, with the [shared placement](#shared-placement), type `streamers`. A group gets at most 6 new ones at a time. Players within 10 m of each other share theirs: further apart, the one at the edge would see too few.
- **Ahead of someone who moves:** the spots are picked and kept around the point where a player will be after 2.5 seconds. Before, most of them stayed behind and still counted, so a walking player had hardly any ahead. That is also why a spot stays for only 8 to 16 seconds. Calculated for a lone player on flat ground, spots within 45 degrees ahead on average, and the share of the time without any:

  | Speed | Without the lead, 20 to 40 s | Now |
  |---|---|---|
  | Standing | 3.2, 2 % | 3.2, 1 % |
  | 1.5 m/s | 0.8, 43 % | 2.5, 6 % |
  | 4 m/s | 0.7, 48 % | 3.3, 3 % |
- **Where:** a spot has to be free (`storm_fx_blowing_fnc_findPlaces`): no roof above it, no wall and no steep ground on the way downwind. So no streaks start in a house. Downhill they go down to 25 %. Uphill they get rarer from 5 % on, and from 12 % on there are none, because that looked wrong (Zorn, 2026-12-30). A streak ends before a bump or a wall.
- **What is sent:** the start of the streaks, the preset, the rise of the ground, its upright vector and the longest life of a streak. The clients don't search any more.
- **Bursts** are not sent. Every client calculates them from the time of the mission and the position of the spot (`storm_fx_blowing_fnc_getBurst`), so they blow at the same moment everywhere, also for someone who has just joined. Model, tilt and speed of a streak and the exact direction of a burst (up to 4 degrees from the wind) are random on every client.
- **The wind turns:** a spot was checked for one direction. When the wind has turned by more than 15 degrees, it is dropped and another one is found. The gusts of a storm turn it by less.
- **Less intensity** means fewer spots, each as dense as before. In dense fog the spots are only as far away as one can see, at least 15 m, and there are fewer of them.
- **How they look:** the streaks are flat 3D models, because a billboard turns with the camera. The game can't animate their picture, so many see-through ones slide through each other. They lie parallel to the ground.
- **One axis for each burst** (#275): a client reads the wind once, when a burst starts. All streaks of the burst lie along this axis and fly along it, on a slope parallel to the ground. Each one is up to 7 % faster or slower, so they slide through each other and the band gets looser, but none leaves the axis. The wind doesn't move them in flight (`rubbing = 0`). Before, it did, and they lay across their way when it turned. The price: when the wind turns, bands in the air keep the old direction for up to 8 seconds, the 2.5 of the burst and the life of its last streak.
- **On slopes,** heavy streaks that bounce on the ground were tried too: uphill they weren't visible, downhill they took off (video, 2026-12-30).
- **What is different from particles:** the spots are around the players, not around the camera. A camera far away from all players sees none, and neither does a player more than 100 m above the ground. At 25 m/s the server is too slow to fill the way evenly: it only looks every 2 seconds, so for about a quarter of the time there is no spot within 40 m ahead (calculated).
- **Size of the messages** (calculated, not measured): about 115 bytes for a new spot, a third of it the name of the preset, and 5 for one that is gone. A lone group gets about 0.9 new spots per second while it stands, 1.3 while it walks and 2.2 while it runs, and loses as many. For 10 groups apart from each other, with 120 spots, that is about 1.1, 1.5 and 2.7 KB/s for each client. The most is 6 new spots for every group every 2 seconds, when all of them drive: about 3.6 KB/s. The whole list of them, about 12 KB, only goes to a client that joins.
- **Cost of the search:** a call makes at most 30 tries for all its spots together, each with 9 heights of the ground and up to 2 lines. Where hardly any place is free, a group fills more slowly.

## Plumes

Long clouds of sand or snow that fly past with the wind. They replaced the puffs of `Drift` and `GroundBlizzard`, and they make a fog look like something that moves instead of a calm wall. Second effect of `fx_blowing`: `plumes`, presets `SandPlumes` and `SnowPlumes`. They don't need any other effect of a storm.

They work like the [streamers](#streamers) and share their code: the server picks the spots, the bursts come from the time of the mission, a spot is dropped when the wind turns, and in dense fog there are fewer. So in a PvP all players see the same cloud at the same place and time. What is different:

| Entry of a preset | Meaning | Sand | Snow |
|---|---|---|---|
| `spots` | Spots around every group of players at intensity 1 | 16 | 8 |
| `spotInterval`, `spotIntervalNight` | Seconds between two particles of one spot while it blows. At night 0 for the same | By kind | 0.008 |
| `radius` | Metres around a player for the spots | By kind | 28 |
| `windTime` | Seconds that the cloud starts upwind of the spot | 2 | 2 |
| `height`, `placeHeight` | Metres above the ground, and how much higher at most | By kind | 1.5, 2 |
| `burstTime`, `pauseTime` | Seconds that a spot blows, and seconds until it does again | 3, 2 | 3, 2 |
| `lifeMin`, `lifeMax` | Seconds that a spot stays | 8, 16 | 8, 16 |
| `kinds` | Different clouds in one preset | Three | None |
| `signal`, `signalMin`, `signalMax` | What the clouds follow, and the values for intensity 0 and 1 | `wind`, 5, 14 m/s | `wind`, 3, 8 m/s |

- **They follow the wind** like the streamers, see [Signals](#signals), but only in a storm. The background setting is for the streamers alone: plumes are made for a fog, and about 2,700 live particles per group are a lot for a day without a storm.
- **Kinds of cloud:** the class `kinds` names them, each with its `share` and the entries that are different from the preset. The server picks one for every spot and sends its name, so everyone sees the same mix.

  | Kind of `SandPlumes` | Share | `spotInterval`, at night | `radius` | `height`, `placeHeight` |
  |---|---|---|---|---|
  | `Normal` | 5 | 0.017, 0.015 | 28 | 1.5, 2 |
  | `Dark` | 4 | 0.0272, 0.024 | 28 | 1.5, 2 |
  | `High`, above the horizon | 7 | 0.0154, 0.014 | 35 | 4, 7 |
- **Where:** no roof above the start, and nothing in the way for 1.5 seconds downwind. They fly above bumps, so the ground doesn't have to be even as for the streamers. They don't follow a slope.
- **What is sent:** the start of the cloud, the preset and the kind.
- **Ahead of someone who moves:** 5 seconds (`LEAD_TIME_PLUMES`), twice as much as for the streamers. A particle needs the 2 seconds of `windTime` and about 0.3 until the wind has it up to speed, so a cloud arrives after 2.3 seconds and is seen for about 3 more. And the spots drift back while the player goes on. Calculated in a wind of 15 m/s, not measured: how much of a cloud is within 30 m and 45 degrees ahead, compared with someone who stands, and the share of the time with nearly nothing there. In a wind of 12 m/s it is nearly the same.

  | Speed | No lead | 2.5 s, as for the streamers | 5 s |
  |---|---|---|---|
  | 1.5 m/s | 59 %, 2 % | 73 %, 1 % | 88 %, 0 % |
  | 4 m/s | 29 %, 17 % | 51 %, 3 % | 87 %, 0 % |
  | 6 m/s | 13 %, 50 % | 46 %, 6 % | 92 %, 0 % |
  | 12 m/s | 3 %, 85 % | 31 %, 14 % | 70 %, 1 % |
- **Many groups near each other:** the particles of all plumes on a client are limited to 1,500 per second, about 7,000 live ones. A group has 540 to 600. Above that, all of them get thinner by the same factor, like the leaves. Otherwise a large battle could reach the [particle limit](#particle-limit), and the smoke of the players would go first.
- **How they look:** large and faint particles that start far apart. Close together, or in shorter and denser bursts, they made balls with an edge (videos, 2027-01-01). With the wind from the side they are fainter than when they come towards you.
- **Frame time:** on one PC, by day, about 0.3 to 0.7 ms more per frame than the puffs, one usable round each. At night it isn't measured.

Plain fog with plumes, as an own storm in the `description.ext` of a mission. The clouds follow the wind of the mission: none up to 3 m/s, all of them from 8 m/s on:

```cpp
class CfgStorms {
    import DenseFog from CfgStorms;

    class myMission_movingFog: DenseFog {
        displayName = "Moving fog";
        fog_viewDistance = 100;                                 // metres
        plumes[] = {"storm_fx_blowing_SnowPlumes"};
        plumes_coef = 0.5;                                      // half as many clouds
    };
};
```

Without a storm of its own, for a storm that is there already: `["DenseFog", 600, 1, [createHashMapFromArray [["plumes", ["storm_fx_blowing_SnowPlumes"]]]]] call storm_core_fnc_request`.

## Blinking

Wind and storms irritate the eyes of players who are outside without eye protection (#2, #41). The lids close a bit (squinting), and now and then the player blinks a few times until it feels good again. Effect `blink`, presets `storm_fx_blink_Sand`, the weaker `storm_fx_blink_Snow`, and `storm_fx_blink_Wind` for strong wind without sand or snow and for the background setting.

| Entry of a preset | Meaning | `Sand` | `Snow` | `Wind` |
|---|---|---|---|---|
| `irritation` | Points per second at intensity 1 while the player is exposed (scale 0 to 100) | 3 | 1.5 | 0.5 |
| `darkness` | How dark the lids are, for squinting and for a blink. 0 not at all, 1 black | 0.95 | 0.85 | 0.85 |
| `blur` | Strength of the blur of a blink, 0 for none | 2 | 1 | 1 |
| `gogglesDust` | With visible ACE goggles: points per second at intensity 1, one stage of dust per 100. 0 for none | 1.2 | 0 | 0 |
| `signal`, `signalMin`, `signalMax` | What the irritation follows, and the values for 0 and the full `irritation` | none | none | `wind`, 6, 15 m/s |

### Eye irritation

A value from 0 to 100, kept locally on every client for its own player. Nothing goes over the network.

- **Rises** while the player is exposed (`storm_core_fnc_isExposed`): the rate of the preset times its intensity. `Sand` and `Snow` only follow the storm, `Wind` follows the [signal](#signals) `wind`, in a storm and with the background setting. With both, the stronger rate counts, nothing is added up. There is only one timer for both layers.
- **Falls** by 2 points per second in a building, a closed vehicle or with eye protection while the storm or the wind goes on, and by 10 points per second once nothing irritates the eyes any more, both only down to the grit (after the storm, wind below `signalMin`). The timer runs until the eyes have recovered, then ends by itself.
- **Reset** on death, respawn and a change of unit. **Frozen** while the player can't blink (Zeus, spectator, map, unconscious), as long as something still irritates the eyes; otherwise they recover there too, at 10 points per second.
- **Squinting:** from 20 on the lids close with the value, fast at first: at about 45 the upper and lower edge of the screen are dark, at 100 about 40 % of its height is left. The more sand is in the eyes (grit), the less they open again.
- **Series:** from 70 on the player blinks. Every blink takes 5 to 20 points off, the series ends below 40. After a blink the eyes are calm for a while: only 10 % of the irritation counts at first, and all of it again after 4 to 14 seconds, random each time (`storm_fx_blink_fnc_getCalm`). So a dense storm doesn't keep the player blinking forever. A bit of steady blinking can stay in a dense storm: it is a clear sign for "goggles on or get inside".
- **Tears:** from 40 on the picture gets soft and swims a bit (`WetDistortion`), most at 100 and more at the lower lid. Every blink makes it better, because it takes irritation away.
- **Grit:** above 50, sand and dirt stay in the eyes: a quarter of what irritates them, at most 55 points. Neither blinks nor cover bring the irritation below the grit, and a series ends there, so the player blinks again soon. In cover or with eye protection it loses 0.5 points per second, after the storm 2.
- **Rubbing the eyes** takes the grit out at once, and 40 points of irritation. The eyes are closed for a second. By key (Ctrl + Shift + T, the same as "Wipe Goggles" of ACE) or with the ACE self interaction under Equipment, only without eye protection and at most every 5 seconds.
- **Aiming** (through the sight, or with the zoom key held): the eyes stay open for up to 8 seconds although a blink is due. The first blink afterwards is always fully closed and up to 0.5 seconds longer, the longer the eyes were kept open. It also comes if the player stops aiming earlier.
- **Every blink** is rolled on its own: 0.15 to 0.5 seconds; mostly fully closed, one in five only a flutter (40 to 70 % of what squinting leaves open).
- **Timing inside a series:** random gaps of 0.3 to 1.2 seconds, in real time. One blink in four is the first of a double blink: the lids only open to 25 to 50 % closed, and the next one follows after 0.1 to 0.2 seconds. Never two double blinks in a row, so never more than two fast blinks.
- **No flicker:** at least 3 seconds between two series, in real time, also with accelerated time. No preset, intensity or setting can change that. A storm never begins with a blink.
- **Key:** Ctrl + Shift + B blinks on purpose: 2 to 4 blinks in a row, each one different like those of a series, and each takes 4 to 8 points off. Not during a blink or a series, and only a second after the last one, so tapping the key can't make the screen flicker. KAT uses Ctrl + Shift + F for its own.
- All these numbers are starting values in `script_component.hpp` and get tuned in game.

### Settings

- **Strength** (client): weaker or off (0 %). Scales the rate, the squinting, tears, darkness and blur. Server and mission can force a value, like with any other CBA setting.
- **Background** (server, `storm_fx_blink_set_background`): irritated eyes in strong wind also without a storm, with the preset `Wind`. Off by default.

### Lids

One post process effect draws both lids: `ColorCorrections` with less brightness and contrast outside of an ellipse, and a soft change up to its edge (`storm_fx_blink_fnc_getLids`, look by Zorn). The more the lids close, the lower the ellipse, and it moves down a bit: the upper lid comes further down. The interface of the game stays in front of it.

- **One effect, not two pictures** (Zorn, 2026-12-28): two pictures overlapped at the left and right of the screen, and were darker there.
- **Squinting** keeps the lids partly closed. The timer gives them a new value every 0.5 seconds, and the game moves them there in the meantime (`ppEffectCommit`), so they never jump.
- **The more the lids close**, the narrower the ellipse gets, and the softer its edge.
- **They are never quite still:** every 2 to 6 seconds on average they go to another place, at most 5 % of the way away, with a random strength and speed. More often with badly irritated eyes.
- **Blur** grows with the irritation from 20 on, up to 0.8 at 100. A blink adds its own.
- **A blink** closes what squinting leaves open, and opens to there again. Each one takes a random part of its time for closing and for staying closed, and opens fast at first, then slower. One in seven is a heavy one, 0.3 seconds longer. In the short gap of a double blink the lids stay half closed.
- **Darkness** is the same for squinting and blinks (preset times the setting), so nothing gets brighter while the eyes close.

**The picture always gets clear again.** The lids have a timer of their own: it takes them away 2 seconds after they were last shown. Every blink frame and every run of the timer of the irritation shows them again while they are needed, so they never stay if a script error stops either of those. The blur is a `ppEffect` that is turned off outside of a blink, and the timer ends a blink that doesn't end by itself. A blink ends at once, and with it its series, if the player dies, faints, changes the unit or the view, or opens the map or the pause menu.

**Who blinks:** the player, while they see the world through the eyes of their own unit. Not Zeus, also not while controlling a unit, not spectators, the dead and the unconscious, not in the arsenal and not while the map is open. Scripted cameras only count if they are registered with `CBA_fnc_registerFeatureCamera`.

### ACE goggles and KAT

Both without a hard dependency: nothing in `requiredAddons`.

- **ACE, dust on the goggles:** outside with eye protection, the irritation doesn't rise. A counter fills with the storm instead (the strongest `gogglesDust` times intensity of its slots, whatever drives the irritation), and every 100 points `ace_goggles_fnc_applyDustEffect` puts the next of ACE's 2 dust stages on the lens. It stays until the player wipes. Sand about every 85 seconds, snow never.
- **Only with visible goggles:** the function is called only if it exists, `ace_goggles_effects` is 2 or 3 and `ace_goggles_fnc_isGogglesVisible` is true. Without goggles ACE would darken the eyes, on top of the blinking. A helmet with a visor protects but isn't goggles for ACE, so it gets no dust.
- **KAT, dust in the eyes:** once per series the client raises `["ace_goggles_effect", [player, "dust"]]` locally. KAT rolls dust into the eyes with its own settings (only if `kat_ophthalmology_enable` is on), and a medic has to wash it out. STORM never sets KAT's variables. Without KAT the event has no listener and nothing happens.
- **To check in game:** KAT closes the lids itself with dust in the eyes. If that and our squinting together are too much, we squint less while KAT shows dust.

### Exposed to the weather

Effects can ask `[unit] call storm_core_fnc_isExposed`: the unit is outside and wears no eye protection. Both halves also exist alone.

`storm_core_fnc_isOutside` is false in a building, under a roof and under water. In a vehicle, the roof above the seat counts: the back of a pickup is outside, its cab isn't. Turned out is always outside. A cabin without doors but with a roof counts as closed.

`storm_core_fnc_hasEyeProtection` checks facewear, headgear and night vision goggles. For each item, the first of these that gives an answer counts:

| | Where | For |
|---|---|---|
| 1 | CBA setting "More eye protection": a list of class names, the same for everyone | Missions and servers |
| 2 | `storm_core_eyeProtection = 1;` or `0` in the class of the item | Mods |
| 3 | `ACE_Protection = 1;` in the class of the item. ACE uses it for dust | Goggles and some helmets, also in ACE's compat addons |
| 4 | Armour for the face (`HitpointsProtectionInfo >> Face`) | Closed helmets, which ACE mostly leaves out |

- STORM itself sets 2 only where 3 and 4 are wrong: the regulator mask and the VR goggles protect, the jaw guard of the AoW helmet doesn't.
- A helmet of a mod that only covers the jaw can count as closed because of 4. The mod can set 2 to 0.
- **Night vision goggles don't protect.** They leave gaps at the sides, and otherwise everyone would turn them on in a storm. A single model can be added with 1 or 2.

## Interference

Some storms disturb the compass, radios and electronic devices (#137). Effect `interference`, presets `storm_fx_interference_Light` and `storm_fx_interference_Heavy`. Which storms use them is in the table under [More storms](#storms-of-the-mod).

| Entry of a preset | Meaning | `Light` | `Heavy` |
|---|---|---|---|
| `compassAngle` | Largest swing of the needle to both sides at intensity 1, in degrees. 180 is every direction | 25 | 180 |
| `compassPauseMin`, `compassPauseMax` | Seconds until the needle swings to another direction | 2, 6 | 0.5, 2 |
| `radioLoss` | How much weaker radios receive at intensity 1, at most 0.95 | 0.5 | 0.95 |
| `radioFading` | How much of that comes and goes. 0 is a steady signal | 0.7 | 0.4 |
| `panels` | 1: GPS, sensors and camera pictures in the panels fail | 1 | 1 |
| `vision` | Noise over night vision, thermal sights and the picture of a drone, 0 to 1 | 0.7 | 1 |
| `failurePauseMin`, `failurePauseMax` | Seconds between two failures at intensity 1 and near 0. Every pause is up to 50 % shorter or longer, at least 3 seconds | 40, 180 | 12, 90 |
| `failureTimeMin`, `failureTimeMax` | Seconds a failure takes, 0.2 to 5. The longest ones only come at intensity 1 | 0.3, 1 | 0.5, 3 |

Missing values come from `storm_fx_interference_base`, which disturbs nothing. Everything runs on the client of the player and only changes local values. Three settings turn off compass, radio and devices separately, also during a storm. Server and mission can force them.

### Compass

- It uses `setCompassOscillation`, which is local to each player, also on the map. The angle follows the intensity, the pauses stay the same. During a transition the command is sent at most once per two of the longest pauses, so that it can't keep the needle still.
- The game can't return the current values. A compass that the mission has changed itself is a normal one after the storm.

### Radio

Without ACRE2 or TFAR nothing happens. Neither is in `requiredAddons`, the code looks for them while it runs.

The storm only makes the received signal weaker. ACRE2 and TFAR distort the voice themselves, as they do with every weak signal. Who would have contact without the storm keeps a weak one, at least 5 % of the signal. Who is out of range anyway stays out of range. A very weak signal is better than none (Zorn, 2026-12-22). ACRE2 does exactly that, TFAR only in part.

| Mod | How | Back to normal |
|---|---|---|
| ACRE2 | `acre_api_fnc_setCustomSignalFunc` with a function that calls the calculation of ACRE2 and lowers the quality it returns. The strength in dBm stays, because the squelch makes a radio silent below it. So nobody loses a contact, at any distance | The function from before is set again. If another mod or the mission has one, ours calls it. If somebody sets one during the storm, it stays |
| TFAR | `tf_receivingDistanceMultiplicator` on the unit of the player. TFAR multiplies every distance with it, and distorts by distance | The value from before is set again, also after a respawn or a change of unit |

- **Fading:** the signal rises and falls all the time, mostly a little, now and then fully for a second or two. Three waves of different length (`getRadioFade`) make it look random.
- **Limit of TFAR:** there is only the distance, and beyond the range of a radio TFAR is silent. From a loss of 50 % on every distance counts twice, more isn't used. Players close to each other hear little of the storm, and those beyond half of the range can still lose contact. TFAR also sends the value to TeamSpeak only every 2 seconds while nobody changes a radio.
- **Wishes for the mods**, to do it cleanly: TFAR needs a value for the loss of signal on the unit that adds to the distortion and leaves the range alone. ACRE2 needs a public `getCustomSignalFunc` and a public way to call its own calculation. Today the function from before is read from `acre_sys_signal_customSignalFunc`, and the calculation is `acre_sys_signal_fnc_getSignalCore`.
- ACRE2 gets a plain wrapper, never the function from `CfgFunctions`: that one is final and would lock the variable of ACRE2 until the end of the mission. A guard stops endless calls if another mod wraps ours.
- Only receiving gets worse, because every client calculates what it receives. The storm is the same for everyone.
- The radio of the game itself (chat, voice of the engine) isn't disturbed.

### Devices

Devices fail together for a moment, at irregular intervals. A storm never begins with a failure.

| Device | In a failure | How |
|---|---|---|
| GPS, sensors, camera pictures and drone feed in the panels | Closed, and open again afterwards | `enableInfoPanelComponent` for the seat of the player. Only what was on is turned on again |
| Night vision goggles, night vision and thermal sights of vehicles and weapons | Dark, with noise | A layer over the picture, only while `currentVisionMode` isn't 0 |
| Drone, while the player controls it | Dark, with noise | The same layer. The connection stays |

- **Crackling** comes with a failure that the player notices. Without night vision, drone or open panel nothing is seen or heard.
- **Source of picture and sound:** both are from the base game. The noise is the calculated texture that `RscNoise` uses, the crackling is `A3\Dubbing_Radio_F\Sfx\radionoise1.ogg` to `radionoise3.ogg`. No files of our own.
- **The picture always gets clear again.** The noise is a layer (`cutRsc`) that the game removes after 6 seconds, also after a script error.
- **Not for** Zeus, spectators, the arsenal, the map, the dead and unconscious.

Not used on purpose:

| Command | Why not |
|---|---|
| `disableNVGEquipment`, `disableTIEquipment` | They work for the whole vehicle on every machine. Two players of one crew would store the disturbed state of each other as the normal one, and a player who disconnects during a failure would leave the sight broken. AI gunners would lose it, too |
| `connectTerminalToUAV objNull` | It throws the player out of the drone. Terminal and seat can't be given back reliably |
| `disableUAVConnectability` | Belongs to the terminal item and has no clean state from before |
| Taking off night vision goggles | It takes an item from the player |

## Storm module

One module for Eden (#105) and Zeus (#103) in the addon `modules`: start or change a storm with modifiers, duration and intensity, or end it. It only calls the public functions.

**Decided (Zorn, 2026-12-16):** a vanilla module, because Eden and Zeus can share it. There is no dependency on ZEN, not even an optional one.

| | Eden | Zeus |
|---|---|---|
| Input | Attributes of the module | Dialog (`curatorInfoType`), opens when the module is placed |
| Sent by | The server: at mission start, or when all synchronised triggers are active | The machine of the Zeus |
| Warnings | Message when the module is placed or its attributes change | "Continue anyway?" in the dialog. "Cancel" goes back to the dialog |
| Module object | Stays | Is deleted when the dialog closes |

- Both use the class `storm_modules_Storm` with the function `storm_modules_fnc_moduleStorm`, and the same list of storms.
- `isGlobal = 0`: the function only runs on the server. `core` brings the storm to late joiners, so the module needs nothing for them.
- `is3DEN = 1`: the game also calls the function in the editor, which is needed for the warnings. It changes the arguments to `[mode, arguments]`.
- Without a trigger the request waits until the mission time runs. The game calls modules while the mission is still loading, too early for the baseline of the weather.
- Several modules work one after another, for example one that starts a storm and one that ends it, each with its own trigger. A repeatable trigger can activate its module again. When a trigger becomes inactive, nothing happens.
- Two modules without triggers both run at mission start, in no fixed order. Use triggers instead.
- The game calls the same event for a moved module as for changed attributes. The message only comes back if the attributes or the start weather have changed.
- A storm that can't be found, for example because its mod isn't loaded, stays in the attributes and is marked in the list.
- The tooltip of a storm in the list says what it is like (its `description`), and its class name.
- The dialog remembers the last input of this Zeus until the mission ends. Duration is up to an hour in both, scripts can use more.
- **Modifiers:** a list with a check mark per modifier of the chosen storm, in the order of the config. It scrolls, and it is filled again when the storm changes. Eden saves the names as one text, separated by commas. There is no coefficient, that needs a script.
- Weather, wind, fog, AI skill and lightning each have a list to use another effect preset than the storm does. "As in the storm" is the default. Presets from the modules below come first in the list.
- **View distance** in metres. Empty: the value of the storm with its modifiers. An input that can't be used is ignored: Eden shows a message, Zeus asks before the start, the mission writes a log line.
- The five lists and the view distance are one unnamed modifier after the chosen ones, so they win.

## Modules for effect presets

Eden modules that make an own effect preset without editing `description.ext` (#107), in the addon `modules`. There is one module type per effect, because the values differ: `storm_modules_Preset_Weather`, `_Wind`, `_Fog`, `_AiSkill` and `_Lightning`. Each has a name, a preset to start from and the values to change.

- **Empty fields** keep the value of the preset it starts from. That is why the values are text fields and not sliders: a slider always has a value.
- **Use:** choose the preset in a storm module, as Zeus, or in an unnamed [modifier](#modifiers) of `storm_core_fnc_request`.
- **Third source:** `storm_core_fnc_addEffectPreset` adds the preset on the server, `storm_core_fnc_loadClass` finds it after mission and mod config. Scripts can use the function too.
- **Names** follow the rules of class names. A name that a preset in the config or another module already has is rejected, so a module never replaces anything. A preset can't change afterwards.
- **Checks:** each attribute of a module class names the entry of the preset (`storm_modules_entry`). Type and limits come from the effect ([Types and limits of the values](#types-and-limits-of-the-values)). A value that isn't a number or doesn't fit is ignored with a log line, and the preset it starts from counts. In the editor a message shows the same. A comma works as decimal point.
- **Types:** `storm_core_fnc_addEffectPreset` checks each value against the definition of its entry. A value that doesn't fit is ignored with a log line. `effect`, `slot`, `scope` and entries with `fixed = 1` can't be changed.
- **Network:** the server puts the values into the [state](#state), so late joiners get them with the storm. A storm without such presets sends the same as before. The list itself (`storm_core_addedPresets`) is a public variable, sent once per preset at mission start, because a Zeus on a client needs it for the dialog.
- **Order:** the game runs modules in no fixed order. A storm module therefore adds the presets of all preset modules itself before its request.
- Preset modules don't need a trigger, and the presets stay until the mission ends. Zeus can use them but not make them.
- A module can't start from the preset of another module.

Post-processing and particles have many values that are hard to set without a preview, so they come after #106. Another effect needs a module class with its attributes, two lists in `Cfg3DEN.hpp`, a row in the dialog and a line in `STORM_EFFECTS`. Not done yet: export of a module as config text for `description.ext`.

## Planned: preview in Eden (#106)

Planned for 0.7. Needs the rules for effect functions above, so those apply from the start.

Show a storm or a single effect preset directly in the editor, at an intensity chosen with a slider.

- The preview shows a **fixed intensity**, not a transition. `CBA_missionTime` only advances while `time` does, which is probably not the case in Eden.
- It runs locally through the effect functions, without state or events.
- Client effects (particles, post-processing) come first. Sounds use timers that depend on `CBA_missionTime` and may need another solution.
- Weather is harder: clouds change slowly, and the preview must not change the weather that is saved with the mission.
- The preview ends when it is switched off, and before the mission is saved, previewed or closed.

What works in Eden has to be tested first. Together with the modules, this allows tuning a preset live in the editor.

The [preset editor](#preset-editor-141) covers most of what the preview was meant for, with the real storm system. The preview therefore has a lower priority.

## Preset editor (#141)

A scenario that ships with the mod. A mission maker starts it, builds a storm in a dialog and sees the result in the game at once. Then they copy it as config text into `description.ext`, and the mission starts the storm by its class name, from a script, the storm module or Zeus.

```mermaid
flowchart LR
    A[Start the editor scenario] --> B[Choose a base storm]
    B --> C[Change effect presets, coefficients and values]
    C -->|Live, after about 3 s| D[Storm in the game]
    D --> C
    C --> E[Save in the profile]
    C --> F[Export config text]
    F --> G[description.ext of the mission]
    G --> H[Script, storm module or Zeus, by class name]
```

In a running mission `CBA_missionTime` advances, so the editor uses the real request, transitions and cross-fades. It needs no preview path of its own, unlike the Eden preview (#106).

What is done and what is left: [Order of work](#order-of-work).

### Addon and scenario

- In the addon `dev`, functions `storm_dev_fnc_editor_*`. It depends on `core` and uses whichever effect addons are loaded. It is a tool for mission makers: no mission needs it.
- One scenario in `CfgMissions`, listed under Scenarios, starting on Altis. Other terrains are loaded from it (see Terrain change below). The mission holds only the player unit and calls `storm_dev_fnc_editor_init`; all logic is in the addon.
- The dialog opens through an action in the action menu ("STORM Editor"), added again after respawn. Esc closes it; the storm keeps running.
- Own dialog with sliders that act while they are dragged. Unlike the preset modules, every value always has one here: the editor starts from a preset and shows its values.

### Types and limits of the values

Every effect defines type and limits of the entries of its presets, one class per entry, in `CfgStorm_Effects >> <effect> >> entries`. Macros for it are in `addons\core\script_entries.hpp`:

```cpp
#include "\zrn\storm\addons\core\script_entries.hpp"

class CfgStorm_Effects {
    class weather {
        // runOn, onApply, ... as above
        class entries {
            ENTRY_NUMBER_EMPTY(overcast,0,1,0.01,"");   // "" leaves the weather as it is
            ENTRY_NUMBER_EMPTY(temperature,-40,40,0.5,"°C");
            ENTRY_FIXED(RainParticles,"class");
        };
    };
    class fog {
        class entries {
            ENTRY_NUMBER_LOG(viewDistance,0.5,5000,0.5,"m"); // fine steps for small values in the editor
        };
    };
    class sound {
        class entries {
            // "WIND", "RAND" or degrees
            class direction {
                type = "enum";
                values[] = {"WIND", "RAND"};
                min = 0;
                max = 360;
                step = 1;
                unit = "°";
                ENTRY_TEXTS(direction);
            };
        };
    };
};
```

`ENTRY_NUMBER(overcast,0,1,0.01,"")` stands for:

```cpp
class overcast {
    type = "number";
    min = 0;
    max = 1;
    step = 0.01;
    unit = "";
    displayName = "$STR_storm_fx_weather_entry_overcast";
    tooltip = "$STR_storm_fx_weather_entry_overcast_desc";
};
```

The container is called `entries`, not `parameters`, because post-processing presets already have an entry `parameters[]`.

| `type` | Value | Further entries | Macro |
|---|---|---|---|
| `number` | A number | `min`, `max`, `step`, `unit` | `ENTRY_NUMBER`, `ENTRY_NUMBER_EMPTY`, `ENTRY_NUMBER_LOG` |
| `string` | Text, not empty | | |
| `enum` | One text of `values[]`, not case-sensitive. With `min` and `max` also a number in these limits | `values[]`, `min`, `max`, `step`, `unit` | |
| `bool` | 0 or 1 | | `ENTRY_BOOL` |
| `array` | A list | `count`, `elementType`: `"number"` (default, each from `min` to `max`), `"string"` or `"any"` | `ENTRY_ARRAY` (numbers) |
| `color` | `[r, g, b]` or `[r, g, b, a]`, each 0..1 | `alpha` (1: with alpha) | `ENTRY_COLOR` |
| `class` | A sub class, like `RainParticles` | only with `fixed = 1` | `ENTRY_FIXED(NAME,"class")` |

`ENTRY_SIGNAL` stands for the three entries `signal`, `signalMin` and `signalMax` of an effect that can follow a [signal](#signals). Their texts are in `core`.

For all types:
- `allowEmpty = 1` also allows `""`, where a preset uses it for "not set".
- `fixed = 1`: the entry can't be changed, neither in modules, the editor nor `storm_core_fnc_addEffectPreset`. Its type is still checked in the `autotest`. Used for `cloudlet`, the sounds of a sound preset and `type`, `parameters` and `neutral` of post-processing.
- `displayName` and `tooltip` are needed for every entry that can be changed. The macros take them from the stringtable of the addon: `STR_storm_<addon>_entry_<entry>` and `..._desc`. The preset modules keep their own texts, with unit and limits, because a text field in Eden shows neither.

- The class name is the entry of the effect preset. An entry without a class can't be changed. Only `effect`, `slot` and `scope` have none: they say what a preset is and where it belongs.
- `color` is only for real colours. The colour arrays of `ppEffectAdjust`, such as `colorization_rgba`, have values outside 0..1 and stay `array`. No effect uses `color` yet, so the editor only has a text field for it. Sliders for each channel and a preview are planned for the first effect that does.
- The value shown at the start, and the one that "reset" returns to, is the value of the preset the editor starts from. There is no separate default.
- Particles: their look is in `CfgCloudlets`, which can't change while the game runs. The editor offers STORM's own values ([Particles](#particles)). Changing the look would need `setParticleParams` and is not planned.

Where the definitions are used:

| Where | What |
|---|---|
| `storm_core_fnc_checkEntry` | Checks one value against its definition and returns the reason if it doesn't fit |
| `storm_core_fnc_addEffectPreset` | Checks each value with `checkEntry`, for modules, the editor and scripts alike, and that the preset it starts from has the entry. A value that doesn't fit is ignored with a log line; the preset it starts from counts |
| Preset modules | `PRESET_VALUE` only names the entry, type and limits come from here. The message in the editor names the limits |
| Editor | Slider range and step, choice lists, checks on import |
| `autotest` (suite `entries`) | Every definition is complete, and every preset of the mods has a definition for each entry and fits it |

- Presets from config are not checked while the game runs. A mission maker who writes a value outside the limits into `description.ext` gets what they wrote; the limits protect input in modules, editor and scripts.
- Every effect has to define all entries of its presets. There is no fallback to the old checks. An entry of a mod preset without a definition fails the `autotest`. A new effect addon, or a new entry, adds its definitions and texts in the same change.

### Changed values in the running storm

The editor builds on the [third source](#modules-for-effect-presets):

- **Effect presets:** a preset added with `storm_core_fnc_addEffectPreset` can't change afterwards, and its name can't be used again. So every change in the editor adds a new preset under a new name, starting from the preset the editor started from, and the next request uses it:

  | Interval of a particle preset in the editor | Preset added | Used by the request |
  |---|---|---|
  | 0.4 | `storm_dev_editor_1_particle_0` | `storm_dev_editor_1_particle_0` |
  | 0.5 | `storm_dev_editor_2_particle_0` | `storm_dev_editor_2_particle_0` |

  The player never sees these names; the export uses the name they gave the storm. The old presets stay until the mission ends, which doesn't matter in singleplayer. `core` needs no change for this.
- **Storms without config:** `storm_core_fnc_addStorm` is the counterpart of `addEffectPreset` for storms: name, storm to start from, changes, and a display name. The changes are the same as in an unnamed [modifier](#modifiers). The same rules as for effect presets apply: only the server adds them, a name is used once, the storm can't change afterwards. `storm_core_fnc_loadClass` finds them after mission and mod config, `storm_core_fnc_listPresets` lists them, and the list (`storm_core_addedStorms`) is public for Zeus. Only the server reads storms, so the state doesn't carry them. The editor adds a storm per change and sends only `[name, duration, intensity]`. It only needs an effect preset of its own for changed values in a list, like `particles[]`.

### Dialog

| Area | Content |
|---|---|
| Storm | Base storm, name, intensity, duration. Start, Apply, Stop, a "Live" checkbox, status, warnings from `storm_core_fnc_getWarnings`. Weather before the storm: choose a template from the config, take the current weather, reset |
| Effects | Effects with their coefficient and the number of changed values. Per effect: choose presets (exclusive: one, stackable: a list, post-processing: one per type), the coefficient, and the values of the selected preset with slider and reset. The tooltip has the limits and the value in the base storm |
| Time and place | Date, time of day, quick picks from the config (dawn, noon, evening, night). Teleport to points from the config or to a map click. Change the terrain |
| Library | Presets saved in the profile, import and export |

- **Start** uses the chosen duration, to test transitions and cross-fades.
- **Live** collects changes and, about 3 s after the last one, sends a request with the same intensity and a duration of 3 s. Without Live, **Apply** does the same once.
- Map click uses the `MapSingleClick` mission event handler.
- **Time and date use `setDate`, never `skipTime`.** Tested 2026-12-22 on Altis, sandstorm at 0.8, values logged right after each jump and up to 20 s later:

  | Jump | Overcast | Fog | Gusts | Storm |
  |---|---|---|---|---|
  | `setDate`, same day 12:00 -> 18:00 | Unchanged (0.30) | Unchanged (0.72) | Unchanged | All 12 slots and 3 particle sources stay |
  | `setDate`, other date (June -> December) | Unchanged | Unchanged | Unchanged | Same |
  | `skipTime 10` | Jumps 0.30 -> 0.80 at once | Jumps 0.72 -> 0.83, STORM pulls it back (0.74 after 20 s) | Jumps 0.21 -> 0.56 and stays | Slots stay |

  - `skipTime` lets the engine simulate the weather of the skipped hours, so the clouds reach their forecast at once. After the storm they are still at 0.80 and only return to the baseline at the engine's slow rate ([Overcast](#overcast)). The gusts stay at their new value.
  - `setDate` changes neither weather nor storm, also without a storm. The editor can jump freely during a running storm.
  - Not looked at: how the jump looks (light, fog colour at night), multiplayer.
- Teleport points, weather templates and quick picks for the time are config, in one root class:

```cpp
class CfgStorm_Editor {
    class Spots {
        class Altis {                               // worldName
            class SaltFlats {
                displayName = "$STR_storm_dev_editor_spot_Altis_SaltFlats";
                position[] = {X, Y, 0};             // on the ground: height above it
                direction = 0;
            };
        };
    };
    class Weather {
        class Clear {
            displayName = "$STR_storm_dev_editor_weather_Clear";
            overcast = 0.1;
            rain = 0;
            fog[] = {0, 0, 0};                      // like fogParams
            wind[] = {1, 1};                        // m/s east, north
        };
    };
    class Times {
        class Dawn {
            displayName = "$STR_storm_dev_editor_time_Dawn";
            time = 5.5;                             // hours, like dayTime
        };
    };
};
```

- **Terrain without spots:** at the start the map opens, and the player picks the start position with a click. Later teleports use map clicks too.
- **Terrain change:** `playScriptedMission` loads another terrain from the running scenario, so the editor is **one** scenario for all terrains: it starts on Altis and loads any other terrain by its `worldName`.
  - **Tested 2026-12-22** (CBA, ACE, ADT, ZEN): a scenario from an addon on Altis called `playScriptedMission ["Stratis", code, missionConfigFile, true]`, closed every display except `#0` and ended with `failMission "END1"`. Three seconds later the code ran on Stratis. With `debriefing = 0` nothing waited for a click.
  - On the new terrain the code runs in an empty mission: it has to create the player unit itself (`createUnit`, `selectPlayer`). CBA runs (`CBA_missionTime` counts), STORM's functions exist, and a storm started there at once.
  - Values in `uiNamespace` and `profileNamespace` arrive. The editor passes its state through `uiNamespace` and keeps the library in the profile as before.
  - The new mission has no `description.ext` of its own; the wiki says the config parameter doesn't work. Not needed: the editor sets everything by script.

### Extending the editor

The editor knows no effect, preset or place by name. Everything comes from config, also from other mods:

| What is added | Where | In the editor |
|---|---|---|
| Effect | `CfgStorm_Effects`, with `class entries`, optionally `displayName` | An effect of its own, its controls built from `entries`. Without `displayName` its name is the class name |
| Effect preset | `CfgStorm_EffectPresets`, `scope = 2` | In the preset choice of its effect |
| Storm | `CfgStorms`, `scope = 2` | In the list of base storms. Without its modifiers |
| Teleport point | `CfgStorm_Editor >> Spots >> <worldName>` | In the list of its terrain |
| Weather template, time quick pick | `CfgStorm_Editor >> Weather`, `>> Times` | In their lists |
| Terrain | Its `worldName` | In the terrain list, with or without spots |

Not config:
- **A new kind of value** beyond the types above needs code in the dialog.
- **Presets of a mission:** the editor runs as its own scenario and only reads the mod's config. A mission maker gets them in through the import instead: in their mission they run `[storm] call storm_dev_fnc_editor_exportPreset` in the debug console. It copies the storm as editor text to the clipboard, with each effect preset resolved to the nearest preset of a mod and the values that differ from it. The editor imports that text into the library.

### Library

- Stored in `profileNamespace` under `storm_dev_editor_presets`. Each entry has the name, the base storm, the presets and the coefficient per effect, the changed values, the save date and a format version. `saveProfileNamespace` runs after every change.
- No migration while STORM is in alpha and beta: an entry or editor text of another format version is not loaded, with a message that names it. Entries that no longer fit the definitions, for example after a renamed entry, are loaded without the values that don't fit, with a message that names them.
- Actions: new, save, load, rename, duplicate, delete, import, export one, export all. Delete asks first, and so does a save that would replace another entry of the same name. To keep the old entry, change the name in the storm area before saving.
- Two export formats:
  - **Config text** for `description.ext`. This is the goal of the editor. It can't be read back. Presets and effects that aren't loaded are left out, with a message: a class of a missing mod would be an error at the start of the mission.
  - **Editor text**: the entry as an array, to share presets and import them again. Import reads it with `parseSimpleArray`, checks the format version, and checks every value against the limits.
- Clipboard through `copyToClipboard` and `copyFromClipboard`. The latter is disabled in multiplayer, which doesn't matter for a singleplayer tool. A text field for pasting is the fallback. `forceUnicode 1` comes right before each of the two commands, otherwise umlauts arrive as other characters.

### Config export

```cpp
class CfgStorm_EffectPresets {
    import storm_presets_Dust_35 from CfgStorm_EffectPresets;

    class custom_MySandstorm_presets_Dust_35: storm_presets_Dust_35 {
        interval = 0.02;
    };
};

class CfgStorms {
    import Sandstorm from CfgStorms;

    class custom_MySandstorm: Sandstorm {
        displayName = "My sandstorm";
        ai_skill_coef = 0.6;
        fog_viewDistance = 60;
        particles[] = {"custom_MySandstorm_presets_Dust_35", "storm_presets_SandGrains"};
        weather_overcast = 0.75;
    };
};
```

- Only changed values are written. Everything else is inherited, so later fixes in the mod's presets still reach the mission.
- The storm inherits from its base storm, and only what differs from it is written. A changed value is an entry of the storm. Only in a list does it need an effect preset of its own.
- Class names: a prefix the mission maker can change (default `custom_`), the storm's name reduced to letters and digits, and for effect presets the name of the preset appended.
- "Export all" imports each class only once, because a second `import` of the same class gives a warning (see [Presets in missions](#presets-in-missions)).
- The same function can give the preset modules their missing export to config text.

### Order of work

1. Types and limits in `CfgStorm_Effects` for all effects, in one change. `storm_core_fnc_addEffectPreset` checks them instead of comparing with the mod's presets, the preset modules read them instead of `storm_modules_range`, `autotest` checks the mod's presets against them. Done.
2. Storms without config in `core`. Done.
3. Addon, Altis scenario, action, dialog with the storm area. Done, without the weather before the storm: its templates are config of `CfgStorm_Editor`, so they come with step 6.
4. Effects area. Done. Warnings still use the values of the presets, not the changed ones.
5. Library, config export, import of editor text. Done. Not yet: the export for the preset modules (#107).
6. Time and place, teleport points, map click, start position on a terrain without spots. Weather before the storm: templates, take the current weather, reset. Done, in a third tab "Time and place" together with the weather, because the storm area has no room left. Spot positions are on the ground (height above it), not ASL.
7. Terrain change in the dialog. Done, in the tab "Time and place". The player starts at the first spot of the new terrain, or on the map without spots.
8. `storm_dev_fnc_editor_exportPreset` for presets of a mission. Done. Nearest preset: the class of a mod it inherits from, otherwise the one of the same effect with the fewest different values. Storms added by script remember their base storm for it.

### Testing

- `autotest`: the config export of a known change matches the expected text; editor text survives export and import unchanged; values of the wrong type or outside the limits are ignored by `storm_core_fnc_addEffectPreset`; every preset of the mod fits its definitions; library actions work on a test variable instead of the real profile entry.
- By hand: the dialog, Live, teleports, date changes during a storm.

## Feedback scenario

A scenario that ships with the mod, for players and developers. A list shows every storm of the loaded mods with its last rating. The scenario plays one of them or all of them, and after each storm a dialog asks for a rating.

- In the addon `dev`, functions `storm_dev_fnc_feedback_*`, built like the editor: the mission holds only the player unit, calls `storm_dev_fnc_feedback_run` and turns on ACE Weather (`cba_settings.sqf`). All logic is in the addon. It uses the list of terrains of the editor.
- **One mission for both:** `hemtt launch feedback` opens the folder `addons/dev/missions/StormFeedback.Altis` in the Eden editor and starts the preview by itself (`init3DEN.sqf`). The scenario from the list runs the same folder out of the PBO.
- The storms come from `CfgStorms`, so new ones take part by themselves. They are played without modifiers.
- **Time of day and clouds** are in the list. The game has no screen for mission parameters in singleplayer. They are kept in `uiNamespace`, so they stay when another terrain is loaded.
- **Terrain:** changes like in the editor (`playScriptedMission`). The places (field, town, forest and so on) are searched at the start, so no terrain needs config. The new mission has no `cba_settings.sqf`: with ACE Weather turned off in the settings of the player there is no temperature.
- **Ratings** are saved in the profile (`storm_dev_feedback_ratings`) and written to the RPT, where `tools\feedback-report.ps1` reads them.
- **Export:** "Copy ratings" copies all ratings as Markdown for a GitHub issue: a table, the notes, and folded in the ratings as JSON. "New GitHub issue" opens the page for it in the browser. The game can't send the text itself. To get the table and the CSV, copy the text of the issue into a file and run `tools\feedback-report.ps1 <file>`. GitHub allows 65536 characters per issue; a longer export leaves out the JSON.

Self test: `tools\autotest.ps1 -Mission feedback` with a file `selftest.txt` in the mission folder. The file is not in git, and `project.toml` keeps it out of the PBO. For the scenario from the PBO, set `storm_dev_feedback_selftest` to `true` in `uiNamespace` before it starts.

## Testing

| Level | What |
|---|---|
| `hemtt check` | Every PR |
| Automated in singleplayer (`autotest`) | Config loading, intensity calculation, slot comparison, baseline and restore, cleanup |
| Automated with a local dedicated server (`mptest`) | Late join, rain parameters, AI on other machines |
| Pictures (`tools\pictures.ps1`) | Look of complete storms, particles, post-processing and fog. It runs without anyone at the PC |
| By hand | Look and sound, fog on different terrains, performance |

Minimum scenarios for 0.6:
1. Start, raise, lower and stop a storm. Afterwards the weather matches the baseline and nothing is left over.
2. Snowy mission -> snowstorm -> stop: it still snows as before.
3. Sandstorm -> snowstorm -> stop: no sandstorm effect remains.
4. New request in the middle of a transition: no jump in intensity.
5. Join during the start, during the storm and while it fades out.

## Proposal: effects by reach, signals and shared placement

Status: proposal from 2026-12-30. Built so far: storms as one class with modifiers (#239), [Shared placement](#shared-placement) (#248, #261), the [signals](#signals) with the wind (#249), [wind](#wind) and [fog](#fog) as addons of their own (#262), and the [names](#names) of the addons (#250). It replaced the split into `fx_` (simple) and `sfx_` (special), which no longer says anything about an effect.

### Three properties of an effect

Every effect declares three things. They are independent of each other.

**Reach: where it acts.**

| Reach | Effects | What defines it |
|---|---|---|
| World | `weather`, `wind`, `fog` | One value for everyone. The server sets it, the game sends it to all machines |
| Place | `leafabscission`, `lightning`, `fires`, `debris`, `blowing`, `plumes` | A placed event: the server picks time and place, every client shows it near its camera |
| Player | `particle`, `post`, `exposure`, `sound` | Follows the camera. Every client on its own, nothing is sent |
| Unit | `blink`, `interference`, `ai_skill` | Changes what a unit can do, on the machine where the unit is local |

**Driver: why it is active.** An effect can have more than one.

| Driver | Lifetime | Intensity comes from |
|---|---|---|
| Storm | The time of its slot | The curve of the storm |
| Signal | Always, with or without a storm | A value of the world, see below |
| One-shot | A single event | The caller: a module, a script, Zeus |

If a storm and a signal both want an effect, the stronger one counts and nothing is added up. This rule is `storm_core_fnc_getSource`.

**Stackable or not.** This is what the slot already does, see [Slots](#slots). Presets with the same slot replace each other, and an effect without a slot can run several presets side by side. So a slot also says which presets are in conflict.

### Signals

`core` offers a few values of the world that effects can follow. A storm only changes the values, the effects react to them. So an effect looks the same on a windy day without a storm as in a storm with the same wind.

| Signal | Comes from | Followed by | Status |
|---|---|---|---|
| `wind`, in m/s | The wind of the game, with its gusts | Wind sound, gust sounds, leaves, streamers, plumes, eye irritation | Built (#249) |
| View distance | Fog and dense particles together | AI skill | 0.7 (#263) |
| Rain | The rain of the game | Rain splashes, puddles | 0.7 |
| Temperature | The temperature of the storm | Heat shimmer, ice crystals | 0.7 |

**In a preset:** `signal = "wind"`, and with `signalMin` and `signalMax` the values at which the intensity is 0 and 1. `signal = ""` is a preset that only follows the storm. The effect needs `ENTRY_SIGNAL` in its `entries`.

**How strong is it?**

| Who wants the effect | Intensity |
|---|---|
| A storm, preset without a signal | The one of the storm, as before |
| A storm, preset with a signal | The smaller one of storm and signal. `core` does this in its loop, so `onUpdate` already gets the result |
| A background setting, without a storm | The one of the signal. A preset without a signal does nothing there |
| Both | The one that wants more of it counts: intensity times the main entry of the preset, like `maxTrees`, `spots` or `irritation` |

So a storm never makes an effect stronger than the wind allows, and a storm with little wind has few leaves. A single storm can leave the signal out: `leafabscission_signal = ""`.

**In code:** `storm_core_fnc_getSignal` returns the value, `storm_core_fnc_getSignalIntensity` what it means for a preset, and `storm_core_fnc_getSource` picks the stronger one. `storm_core_signals` holds a name and its code, registered in preInit on every machine. Nothing is sent: the game already sends the wind, and effects that the server places follow the wind of the server.

**Autotest:** the wind of the game takes its time and turns as it likes, so the tests give the signal a fixed value with `autotest_helper_fnc_windSignal`.

Still a plan:

- The view distance is a result, not an effect: `fog` stays, and dense dust or snow lowers the view distance too. In the settings it is called "View distance".
- Open: whether the AI skill follows the view distance alone or keeps fixed factors per storm.

### Shared placement

Several effects pick places around the players, each in its own way. The addon `core_placement` does this once. The leaves (#248), the fires, the streamers (#261) and the plumes use all of it. Lightning and debris (#261) are single events without a list, so they only use its targets and groups.

1. Server: forms groups of players, the same way every time.
2. Server: picks places for each group by the rule of the effect, not closer than its `distanceMin`, and up to the number its intensity allows.
3. Server: sends what has changed in the list. Players who join later ask for the whole one.
4. Client: shows what is near the camera, removes what left the list, and lets the effect keep to its limit.

An effect only brings its rule for a place ("the crown of a tree", "open ground with a free way downwind", "the tallest object nearby") and what to show there.

#### How an effect uses it

- In preInit, on every machine, it registers a type with `storm_core_placement_fnc_register`: a HashMap with code and a few numbers. The header of that function describes every key.
- **Server:** `getRequest` says what is wanted in this tick (number, radius, distance, lifetime, more areas, see `storm_core_placement_fnc_selectPlaces`), `findPlaces` is the rule for a place and gets the request too, with any keys the effect adds for itself, `isNeeded` keeps the loop alive. Optional: `isValid` drops a place early, `getList` changes what is sent, `onStop` cleans up.
- **Client:** `show` and `hide`. Optional: `getState` decides whether a place is shown and when it is shown anew, `afterTick` is where an effect keeps to its limit.
- Three keys of the request are optional. `groupRadius` is the distance within which players share their places, normally `radius`. With a smaller one the areas of groups overlap, so the places of other groups within `radius` count too before a group gets a new one. It only holds back new places. What a group loses still depends on its own places alone, so nothing flickers. `stepMax` is how many places a group gets in one tick, or loses because it has too many, normally without a limit. `leadTime` is for effects close to the players: the places are picked, kept and counted around the point where a player will be after this many seconds, normally 0. Who belongs to a group and `distanceMin` still go by the real positions.
- `storm_core_placement_fnc_startLoop` starts the loop when the effect is needed. The loops of the server and the client end by themselves.
- A place is an object or a position ASL.
- **Only changes are sent,** as one global event without JIP: new and changed entries, and which ones are gone. An entry is named by its number in the list, because a reference to an object can become null. So the server and the clients keep the same order, and a new entry goes to the end.
- **Every change has a number** that goes on counting for each type until the mission ends. A client only takes the change after the last one it knows. An older one is already in its list. With a later one, something is missing, so it asks for the whole lists.
- **Late joiners** ask for the whole lists in postInit, when all handlers are registered, and ask again after 10 seconds without an answer. The answer has the number of the last change for each type, also for an empty list, so it doesn't matter in which order the answer and the next changes arrive. After the end of a storm the lists are empty.
- **Single events** like a strike need no type: `getTargets` and `groupTargets` are enough.

#### Around whom

The rule of `storm_core_placement_fnc_getTargets` (Zorn, 2027-01-01):

- Only normal players count. A player with Zeus rights doesn't, and neither does a unit that a Zeus remote-controls.
- If no normal player is connected, both count: a Zeus alone on the server, or in singleplayer, is testing.
- A normal player who is dead or a spectator is still there, so the Zeus doesn't take over until the respawn. A headless client is not a player.
- Never counted: the dead, hidden units, spectators (also of ACE), and logics without a body. So a Zeus who is only a camera gets nothing, but the unit it controls does when no normal player is there.
- The altitude of the [fog](#fog) uses the same rule, although the fog isn't placed around anyone.

#### Who is harmed

Damage makes no difference between a Zeus and everyone else (Zorn, 2027-01-01). A Zeus who wants to be invincible can already set that up: `allowDamage false` and the setting of ACE medical for a unit are respected. Lightning and debris ask `storm_core_placement_fnc_isTarget`, so spectators, headless clients, hidden units and the dead are left out.

#### What stays

- On the client: particles that follow the camera all the time (dust, snow, ash, embers, sparks, hail), and the change to other particles inside a building.
- Everything with consequences is decided by the server only.

### Terms

The same words are used in the code, the configs, the settings and the documents.

| Term | Meaning |
|---|---|
| Storm | Everything a storm does at 100 % intensity. One class. The storm is the preset, so there is no "storm preset" and no "kind" |
| Parameter | A single value of a storm, for example the view distance in metres |
| Effect | One type of thing a storm can do, for example `particle` or `lightning`. A class in `CfgStorm_Effects` |
| Effect preset | A named set of values for one effect, used instead of writing the values out. A class in `CfgStorm_EffectPresets` |
| Exclusive effect | Exists once per storm: weather, fog, each type of post-processing. One property in the storm |
| Stackable effect | Any number per storm: particles, sounds, lightning, debris. A list in the storm, which is always replaced as a whole |
| Modifier | A partial storm inside its storm. If it is chosen, its values are laid over the storm: it adds, replaces or removes |
| Intensity | 0 to 1, how strong the whole storm is right now. It comes from the driver |
| Coefficient | 0 to 1.5, how strong one effect or one modifier is compared with the rest of the storm. `coef` |
| Slot | Internal word of `core` for the seat of an effect preset in a running storm, see [Slots](#slots). It doesn't appear in configs |
| Reach | Where an effect acts: world, place, player or unit |
| Driver | Why an effect is active: storm, signal or one-shot |
| Signal | A value of the world that effects follow: wind speed, view distance, rain, temperature |
| Placed event | An effect with the reach "place": the server picks time and place, every client shows it |
| One-shot | A single placed event that a module, a script or Zeus starts |

### Names

There are two layers of addons, and the prefix says which one an addon belongs to. Until 0.6.5 there was a split into `fx_` (simple) and `sfx_` (special) effects, and the engines were among them.

| Layer | Prefix | What it is | Addons |
|---|---|---|---|
| Engines | `core_` | Shows or plays something, but knows no weather and has no presets of its own, only their base classes | `core`, `core_placement`, `core_sound`, `core_particle`, `core_post` |
| Effects | `fx_` | Something a storm does. Uses the engines | `fx_weather`, `fx_wind`, `fx_fog`, `fx_lightning`, `fx_fires`, `fx_leafabscission`, `fx_avifauna`, `fx_debris`, `fx_blowing`, `fx_blink`, `fx_interference`, `fx_skill` |
| The rest | none | | `main`, `presets`, `modules`, `dev` |

- An `fx_` addon depends on `core_` addons, never on another `fx_` addon.
- Addon names are lowercase with underscores, like in HEMTT and ACE.
- The reach of an effect is a property in its config, not part of the addon name.
- The presets of the engines (dust, snow, embers, the colour looks, the sound of hail) are in `presets`, because they belong to no single effect. Presets that belong to one effect stay with it: the wind sounds are in `fx_wind`.
- Mission makers see the effects sorted by what they are about (wind, view distance, lightning), not by how they are built (sound, particle, post-processing).
- Thunder stays in `fx_lightning`. `core_sound` is only the engine: 2D, 3D around the player and at the corners of buildings.

### Order of work

One small release per step:

| Milestone | Step | Issue |
|---|---|---|
| 0.6.1 | A storm is one class with parameters and modifiers. First, because the wind and view distance steps build on it | #239 |
| 0.6.2 | `core_placement`, with the leaves as its first user. They look the same afterwards, only a Zeus gets none of their own next to normal players | #248 |
| 0.6.3 | Lightning, fires and debris use it. The streamers become a placed effect, and the plumes come as another one | #261 |
| 0.6.4 | Signals in `core`, with the wind first | #249 |
| 0.6.5 | `fx_fog` and `fx_wind` leave `fx_weather`. The wind takes its sounds along | #262 |
| 0.6.6 | Rename the addons, once and last, and move the presets of the engines to `presets` | #250 |
| 0.7 | Signals for view distance, rain and temperature | #263 |

## Open points

1. An option to keep the storm's weather at the end (#74). Not planned for 0.6; the previous weather is always restored.
