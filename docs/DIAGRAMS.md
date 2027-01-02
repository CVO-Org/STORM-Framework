# STORM Framework - Diagrams

How the framework works, as pictures. GitHub draws the diagrams from the text below ([Mermaid](https://mermaid.js.org/)).

They are made from the code, not from a plan. **When the flow changes, change the diagram in the same pull request.** The file of every step is named, so it is easy to check. The details and the reasons are in [DESIGN.md](DESIGN.md).

- [1. How a storm starts](#1-how-a-storm-starts)
- [2. What the server does with a request](#2-what-the-server-does-with-a-request)
- [3. The loop on every machine](#3-the-loop-on-every-machine)
- [4. How a storm changes and ends](#4-how-a-storm-changes-and-ends)
- [5. A player joins late](#5-a-player-joins-late)
- [6. The life of one slot](#6-the-life-of-one-slot)
- [7. Which add-on does what](#7-which-add-on-does-what)
- [8. Where the data is kept](#8-where-the-data-is-kept)
- [9. The birds](#9-the-birds)

Words used here: a **machine** is the server, a player's game or a headless client. A **slot** is one place for one effect preset, for example `weather` or `particle_Snow`. The **state** is the one HashMap that describes the running storm.

## 1. How a storm starts

Any machine can ask for a storm. Only the server decides, and it tells every machine the same thing.

```mermaid
sequenceDiagram
    autonumber
    participant A as Any machine<br/>script, Zeus, Eden module, editor
    participant S as Server
    participant C as Every machine<br/>server, clients, headless clients
    participant J as CBA list for late joiners

    A->>S: storm_core_fnc_request [storm, duration, intensity]<br/>server event storm_core_request
    Note over S: before the mission runs, the request waits<br/>in storm_core_early (fn_handleEarly)
    S->>S: fn_handleRequest: check the values,<br/>read the storm, build its slots
    S->>S: fn_sendState: build the state,<br/>revision + 1
    S->>C: global event storm_core_update [state]
    S->>J: the same event, with the fixed ID storm_core_update.<br/>A newer state replaces the older one
    C->>C: fn_handleUpdate: keep a copy of the state,<br/>start the loop
    loop once per second, fn_loop
        C->>C: onApply once per state, then onUpdate,<br/>only for the effects this machine runs
    end
```

- The request and the stop are handled without a break (`CBA_fnc_directCall`), so the loop never runs in the middle of one.
- A request that is not valid changes nothing. The server writes the reason into its log.
- Files: `addons/core/functions/fn_request.sqf`, `fn_handleRequest.sqf`, `fn_sendState.sqf`, `fn_handleUpdate.sqf`, `fn_loop.sqf`. The event handlers are added in `addons/core/XEH/XEH_preInit.sqf`.

## 2. What the server does with a request

```mermaid
flowchart TD
    R["Server event storm_core_request"] --> E{"Does the mission run?<br/>CBA_missionTime > 0"}
    E -->|no| Q["Keep it in storm_core_early.<br/>One frame after the mission starts,<br/>fn_handleEarly handles all of them in order"]
    Q --> V
    E -->|yes| V{"fn_handleRequest:<br/>storm is a string, duration from 0,<br/>intensity 0 to 1, modifiers is an array"}
    V -->|no| X["Log the reason, change nothing"]
    V -->|yes| P{"fn_getPreset:<br/>is the storm known?"}
    P -->|no| X
    P -->|yes| SL["fn_getStormSlots:<br/>storm with its modifiers,<br/>slot -> effect, effect preset, coef.<br/>What can't be used is skipped with a log line"]
    SL --> RUN{"Is a storm running?"}
    RUN -->|yes| CUR["Take the current intensity of every<br/>running slot as its start value"]
    RUN -->|no| M
    CUR --> M["fn_mergeSlots:<br/>slot -> effect, effect preset, from, to.<br/>to = intensity x coef, limited to 0 to 1"]
    M --> N{"No storm and no slot?"}
    N -->|yes| Z["Nothing to do, log it"]
    N -->|no| ST["State: revision, storm, timeStart, timeEnd, slots,<br/>and the values of presets that are in no config"]
    ST --> EV["CBA_fnc_globalEventJIP storm_core_update"]
    EV --> W["fn_logWarnings: warn in the log when the<br/>transition can't look right, the storm starts anyway"]
```

How `fn_mergeSlots` cross-fades two storms:

| The slot is | It goes |
|---|---|
| in the old and the new storm | from the current intensity to the new target, with the new effect preset |
| only in the new storm | from 0 to the new target |
| only in the old storm | from the current intensity to 0 |
| taken over by another effect | from 0 to the new target |

## 3. The loop on every machine

The same code runs on every machine, once per second, while there is a storm. `runOn` of the effect decides who does the work.

```mermaid
flowchart TD
    T["fn_loop, once per second"] --> MT{"Does this machine know the<br/>time of the server?<br/>CBA_missionTime >= 0"}
    MT -->|no| SKIP["Do nothing, try again in the next run"]
    MT -->|yes| REM["Slots of the state, without those<br/>that have reached target 0"]
    REM --> OLD{"For every slot that is active here:<br/>still in the state, with the same effect?"}
    OLD -->|no| ONR["onRemove of the effect,<br/>forget the slot"]
    OLD -->|yes| EACH
    ONR --> EACH{"For every slot of the state:<br/>does this machine run the effect?<br/>fn_canRunEffect"}
    EACH -->|"no, or no player unit yet"| NEXT["Skip it, the next run tries again"]
    EACH -->|yes| INT["Current intensity:<br/>between from and to, by the time<br/>fn_getIntensity, at most what the<br/>signal of the preset allows"]
    INT --> NEW{"Is the state newer than the<br/>last onApply of this slot?"}
    NEW -->|yes| ONA["onApply: slot, effect preset,<br/>intensity, target, seconds left"]
    NEW -->|no| ONU
    ONA --> ONU["onUpdate: slot, effect preset, intensity"]
    ONU --> LEFT{"Any slot left,<br/>or a newer state?"}
    NEXT --> LEFT
    LEFT -->|yes| T
    LEFT -->|no| END["Stop the loop, clear storm_core_state<br/>and storm_core_activeSlots"]
    END --> SRV{"Server?"}
    SRV -->|yes| JIP["Remove the event from the list<br/>for late joiners, log: the storm has ended"]
```

| `runOn` | The effect runs on | Effects |
|---|---|---|
| `server` | the server only | `weather`, `fog`, `lightning`, `debris`, `leafabscission`, `fires`, `blowing`, `plumes`, `avifauna` |
| `client` | every machine with a player, as soon as the player unit exists | `particle`, `sound`, `post`, `exposure`, `blink`, `interference` |
| `all` | every machine | `ai_skill`, for the AI that is local to it |

The current intensity is never sent. Every machine calculates it from `from`, `to`, `timeStart` and `timeEnd` of the state and the time of the server. A preset with a [signal](DESIGN.md#signals), like the leaves with the wind, gets less while the signal is weak.

## 4. How a storm changes and ends

A change is a new request while a storm runs. A stop is the same as a change to a storm without any effect.

```mermaid
sequenceDiagram
    autonumber
    participant A as Any machine
    participant S as Server
    participant C as Every machine
    participant J as CBA list for late joiners

    Note over A,J: Change: another storm, intensity or duration
    A->>S: storm_core_fnc_request
    S->>S: fn_sendState: the current intensity of every<br/>running slot is the new start value
    S->>C: storm_core_update, revision + 1
    S->>J: replaces the older state
    C->>C: fn_loop: onRemove for slots with another effect,<br/>onApply again for every slot, then onUpdate

    Note over A,J: End: storm_core_fnc_stop, or a request with intensity 0
    A->>S: storm_core_fnc_stop [duration]<br/>server event storm_core_stop
    S->>S: fn_handleStop: a state with storm ""<br/>in which every running slot goes to 0
    S->>C: storm_core_update, revision + 1
    S->>J: replaces the older state
    loop until the duration is over
        C->>C: onUpdate with a falling intensity
    end
    C->>C: fn_loop: onRemove for every slot,<br/>stop the loop, clear the state
    S->>J: remove the event: who joins now gets nothing
```

- Every machine ends the storm by itself when the time is over. No second message is needed.
- `storm_core_revision` is the only value that stays after a storm. A state that is not newer than the last one is ignored, so a message that comes late can't bring back a storm that has ended.

## 5. A player joins late

```mermaid
sequenceDiagram
    autonumber
    participant S as Server
    participant J as CBA list for late joiners
    participant N as New client

    Note over S,J: a storm runs, the list holds its newest state
    N->>N: preInit: add the handler of storm_core_update<br/>(XEH_preInit.sqf), before CBA sends the list
    J->>N: storm_core_update [state],<br/>one frame after the postInit of CBA
    N->>N: fn_handleUpdate: keep the state, start the loop
    N->>N: fn_loop waits for the time of the server:<br/>CBA_missionTime is -1 until it arrives
    N->>N: client effects wait for the player unit
    N->>N: onApply with the intensity of this moment,<br/>then onUpdate once per second
    Note over N: the new client is at the same point of the<br/>transition as everyone else
```

- The state holds times of the server (`timeStart`, `timeEnd`), not "seconds from now". So a late joiner calculates the same intensity as the others.
- Effect presets that are in no config (made by a script, an Eden module, or by a storm that changes a single value like `fog_viewDistance`) travel inside the state under `presets`, so a late joiner has their values before the loop starts.
- After the storm has ended, the list is empty and a new client gets nothing.
- Single events are not repeated: a late joiner does not see a lightning strike or a piece of debris that is already in the air, only the next one.
- The places of `core_placement`, the trees with leaves, the fires and the spots of the streamers and plumes, are not in the list of CBA. The server only sends their changes, and a late joiner asks it for the whole lists: `storm_core_placement_request`, answered with `storm_core_placement_lists`.
- Three more events are kept for late joiners with their own fixed ID: `storm_fx_weather_rainParams` (rain or snow), `storm_fx_weather_localValues` (waves, lightning and humidity) and `storm_fx_wind_engineGusts` (the gusts of the game). The game does not send waves, lightning, humidity and gusts to clients.

## 6. The life of one slot

```mermaid
stateDiagram-v2
    [*] --> FadeIn: new state, slot only in the new storm<br/>onApply, from 0
    FadeIn --> Hold: timeEnd reached, intensity = to
    Hold --> Hold: onUpdate once per second
    FadeIn --> CrossFade: new state with this slot
    Hold --> CrossFade: new state with this slot<br/>onApply again, from the current intensity
    CrossFade --> Hold: timeEnd reached
    Hold --> FadeOut: stop, or a new storm without this slot<br/>onApply with target 0
    FadeIn --> FadeOut: the same, in the middle of a transition
    CrossFade --> FadeOut
    FadeOut --> CrossFade: new state with this slot
    FadeOut --> [*]: timeEnd reached, target 0<br/>onRemove
    Hold --> [*]: another effect takes the slot<br/>onRemove, the new effect starts at 0
```

## 7. Which add-on does what

```mermaid
flowchart LR
    subgraph callers["They ask for a storm"]
        modules["modules<br/>Zeus and Eden modules"]
        dev["dev<br/>preset editor, feedback scenario.<br/>Runs nothing by itself"]
        mission["Mission or other mod<br/>scripts, description.ext"]
    end

    subgraph coreBox["The framework"]
        core["core<br/>public functions, checks, state,<br/>events, loop, clean-up"]
        main["main<br/>macros, version, shared texts"]
    end

    subgraph engines["Engines: they show or play something"]
        placement["core_placement<br/>places around the players:<br/>groups, choice, list, showing"]
        core_particle["core_particle<br/>particle"]
        core_sound["core_sound<br/>sound"]
        core_post["core_post<br/>post, exposure"]
    end

    subgraph data["Config"]
        presets["presets<br/>the storms of the mod, and<br/>particles, looks and the hail<br/>for the engines"]
    end

    subgraph server["Effects on the server"]
        fx_weather["fx_weather<br/>weather"]
        fx_wind["fx_wind<br/>wind. Also plays the sound of<br/>the wind on every client"]
        fx_fog["fx_fog<br/>fog"]
        fx_lightning["fx_lightning<br/>lightning"]
        fx_debris["fx_debris<br/>debris"]
        fx_leafabscission["fx_leafabscission<br/>leafabscission"]
        fx_fires["fx_fires<br/>fires"]
        fx_blowing["fx_blowing<br/>blowing: streamers<br/>plumes"]
        fx_avifauna["fx_avifauna<br/>avifauna: birds. They are<br/>there without a storm too"]
    end

    subgraph client["Effects on every client"]
        fx_blink["fx_blink<br/>blink"]
        fx_interference["fx_interference<br/>interference"]
    end

    subgraph everywhere["Effect on every machine"]
        fx_skill["fx_skill<br/>ai_skill"]
    end

    modules -->|storm_core_fnc_request, _stop| core
    dev -->|the same| core
    mission -->|the same| core
    presets -.->|storms| core
    presets -.->|effect presets| engines
    core -->|onApply, onUpdate, onRemove| server
    core -->|onApply, onUpdate, onRemove| client
    core -->|"onApply, onUpdate, onRemove<br/>of particle, sound, post, exposure"| engines
    core -->|onApply, onUpdate, onRemove| everywhere
    fx_leafabscission -->|"its rule for a place,<br/>what to show"| placement
    fx_fires -->|"its rule for a place,<br/>what to show"| placement
    fx_blowing -->|"its rule for a place,<br/>what to show"| placement
    fx_lightning -->|"around whom,<br/>groups"| placement
    fx_debris -->|"around whom,<br/>groups"| placement
    fx_avifauna -->|"its rule for a place,<br/>around whom, groups"| placement
    fx_lightning -.->|"event storm_core_noise"| fx_avifauna
    fx_debris -.->|"event storm_core_noise"| fx_avifauna
    fx_fog -->|"who counts as a player"| placement
    fx_wind -->|"base class of its sounds,<br/>how much a building shields"| core_sound
    fx_blowing -->|"base classes, amount"| core_particle
    fx_lightning -->|"flash in the fog"| core_post
    server -.->|"own events: what every player sees"| client
```

- `core` knows no effect by name. An effect add-on puts a class into `CfgStorm_Effects` with `runOn` and the names of its functions, and its presets into `CfgStorm_EffectPresets`. `core` only calls these functions (`fn_callEffect.sqf`).
- A storm skips the effects that are not loaded, with a line in the log. `presets` needs the add-ons of the effects its storms use, and the effects with a Zeus module need `modules`.
- `core_placement` knows no effect by name either. An effect registers a type with its rule for a place and what to show there. The server then picks the places and sends the changes of the list, and every client shows those near its camera. The leaves, the fires, the streamers and the plumes use all of this. Lightning and debris are single events, so they only ask it around whom they come down, and who can be harmed. The fog only asks who counts as a player.
- The effects on the server that players have to see send their own events: `storm_fx_lightning_show`, `storm_fx_debris_show`, and the events of `fx_weather` and `fx_wind` named in part 5.
- The prefix says what an add-on is: `core_` is an engine, `fx_` an effect, see [Names](DESIGN.md#names). An effect uses engines, never another effect and never `presets`. An engine knows no effect and no preset by name. `tools\check-addons.ps1` checks this.
- `core_particle`, `core_sound` and `core_post` are effects for `core` as well: a storm names their presets in `particles[]`, `sounds[]`, `postProcessing` and `exposure`. They run on every client. They have only base classes, the presets are in `presets`, `fx_wind` and the missions.
- `dev` holds the preset editor and the feedback scenario (#246). Before that, they were the add-ons `editor` and `feedback`.

## 8. Where the data is kept

```mermaid
flowchart TD
    subgraph cfg["Config, the same on every machine"]
        E["CfgStorm_Effects<br/>mods only"]
        EP["CfgStorm_EffectPresets<br/>mods and description.ext"]
        SP["CfgStorms<br/>mods and description.ext"]
    end

    subgraph srv["Server"]
        ADD["storm_core_addedPresets, storm_core_addedStorms<br/>presets and storms made by a script,<br/>an Eden module or a changed value"]
        EARLY["storm_core_early<br/>requests from before the mission runs"]
        BASE["storm_fx_weather_baseline, storm_fx_wind_baseline,<br/>storm_fx_fog_baseline<br/>weather, wind and fog of the mission, for the end of the storm"]
    end

    subgraph net["Network"]
        UPD["Event storm_core_update<br/>payload: the state"]
        JIP["CBA list for late joiners<br/>only the newest state"]
    end

    subgraph each["Every machine, its own copy"]
        STATE["storm_core_state<br/>revision, storm, timeStart, timeEnd, slots, presets"]
        REV["storm_core_revision<br/>number of the newest state, stays after the storm"]
        ACT["storm_core_activeSlots<br/>what is applied on this machine"]
        CACHE["storm_core_classCache<br/>config classes that were read"]
    end

    cfg -->|fn_loadClass| CACHE
    ADD -->|publicVariable| each
    ADD -->|"values of the used ones, inside the state"| UPD
    UPD --> JIP
    UPD -->|fn_handleUpdate| STATE
    JIP -->|"on join"| STATE
    STATE -->|fn_loop| ACT
```

| Data | Where | Who writes it | How long |
|---|---|---|---|
| Effects, effect presets, storms | Config: `CfgStorm_Effects`, `CfgStorm_EffectPresets`, `CfgStorms`. Mods in the config of the game, missions in `description.ext`. Effects only from mods | Mod and mission makers | Fixed |
| Config classes that were read | `storm_core_classCache`, on every machine | `fn_loadClass` | The mission. Not kept in the Eden editor, the mission config can change there |
| Presets made by a script or an Eden module | `storm_core_addedPresets`, `storm_core_addedStorms`: HashMaps, sent with `publicVariable`. The used ones also travel in the state | `fn_addEffectPreset`, `fn_derivePreset`, `fn_addStorm`, on the server | The mission |
| The running storm | `storm_core_state`, on every machine: a copy of the state that the server sent | `fn_handleUpdate` | Until the last slot is gone |
| The newest state for late joiners | The list of CBA for JIP events, ID `storm_core_update` | `fn_sendState`, removed by `fn_loop` on the server | Until the storm has ended |
| Number of the newest state | `storm_core_revision`, on every machine | `fn_handleUpdate` | The mission |
| What is applied on this machine | `storm_core_activeSlots`: slot -> effect, effect preset, revision of the last `onApply` | `fn_loop` | Until the last slot is gone |
| The current intensity | Nowhere. Calculated from the state and the time of the server | `fn_getIntensity` | - |
| Requests from `init.sqf` or `initServer.sqf` | `storm_core_early`, on the server | The event handlers in `XEH_preInit.sqf` | Until one frame after the mission starts |
| The weather before the storm | `storm_fx_weather_baseline`, `storm_fx_wind_baseline` and `storm_fx_fog_baseline`, on the server | `fx_weather`, `fn_takeBaseline`, and `fn_apply` of `fx_wind` and `fx_fog` | Stored when a storm starts. Kept for a while after its end, in case the next storm starts before the weather is back: the wind for a minute, the clouds for up to an hour |
| What an effect needs while it runs | Variables of its own add-on, on the machine that runs it | The effect | Until its `onRemove` |
| Places around the players: the trees with leaves, the fires and the spots of the streamers and plumes | `storm_core_placement_server` on the server, `storm_core_placement_client` on the clients: type -> list and what is active or shown. The definitions are in `storm_core_placement_types` | `core_placement` | Until the list is empty and the effect isn't needed any more. The definitions stay for the mission |
| Settings | CBA settings of each add-on (`XEH/initSettings.inc.sqf`) | Server admin, mission maker, player | Profile or mission |
| Storms of the preset editor | Profile of the player: `storm_dev_editor_presets` | `dev` | Until the player deletes them |
| Ratings of the feedback scenario | Profile of the player: `storm_dev_feedback_ratings`, and the RPT | `dev` | Until the player resets them |

## 9. The birds

The birds of `fx_avifauna` run beside the storm: the server keeps the flocks, and every client works out by itself what it hears and sees of them. The details are in [DESIGN.md](DESIGN.md#birds).

```mermaid
sequenceDiagram
    participant S as Server
    participant N as storm_fx_avifauna_flocks<br/>public namespace, one entry per flock
    participant C as Every client

    Note over S: fn_serverTick, every 2 s, while the birds are on<br/>or a flock is left
    S->>S: core_placement: which groups of players<br/>get a flock, and in which plant (fn_findPlaces)
    S->>N: fn_publish: flock_id = [revision, kind, count,<br/>seed, mood, position, flight]
    N-->>C: the game sends the changed entry,<br/>also to a player who joins later

    loop fn_slot, every 4 s
        C->>C: the calls of every flock from its seed,<br/>its mood and the time (fn_playCall)
    end

    Note over S: something loud: a shot or a vehicle (fn_report of the<br/>machine it is local to), an explosion, storm_core_noise<br/>(lightning, debris, earthquake), or a storm (fn_update)
    S->>S: fn_disturb, fn_addPoints, fn_frighten:<br/>fright of the flock and of its place, level 1 to 4
    S->>S: fn_takeOff: pattern, destination, seconds
    S->>N: the entry with the flight
    S->>C: event storm_fx_avifauna_takeOff [name, entry]
    C->>C: fn_showTakeOff: the call of the sentinel, the wings
    C->>C: fn_showFlight: its own birds, if the flock is near

    loop fn_moveBirds, every frame while a flock is shown
        C->>C: fn_getBirdPosition, fn_getPosition: the same path<br/>on every machine, from the flight and the seed
    end

    Note over C: fn_showTick, every second: flocks that fly and are<br/>not shown yet, and flocks that are gone
    S->>S: later ticks: the flight is over (fn_land), the fright<br/>halves, and the flock flies back when its place is calm
    S->>N: the entry without a flight, or no entry
```

- Nothing is sent for a call or for a bird. A flight is one entry and one event, and the time of the server does the rest.
- A flock is data, not an object: there is nothing a Zeus could select or delete by accident. Only a bird tree of a module or a script gets a helper for Zeus (`fn_updateHelpers`).
- The modules and the script functions (`fn_addTree`, `fn_scare`, `fn_removeFlocks`) send an event to the server, which changes its flocks like the tick does.
