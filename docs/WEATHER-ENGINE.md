# Arma 3 weather engine - Reference

What the weather engine of the game really does, as far as STORM needs it. It explains the numbers behind the Weather section in [DESIGN.md](DESIGN.md) and is meant for anyone who builds or changes a weather effect. Decisions are in DESIGN.md, not here.

Every statement has a source:

| Mark | Meaning |
|---|---|
| **M** | Measured in our test |
| **Z** | Measured by Zorn in Arma 3 2.22 and noted on the Biki on 2026-10-17, not repeated in our test |
| **B** | From the Biki (command page or community note), not tested by us |
| **C** | Read in the source code of ACE 3.21.4, not tested in game |
| **O** | From the old beta or earlier STORM notes, not tested here |
| **A** | Assumed: follows from the measurements, but not tested directly |

Contents: [Short version](#short-version) - [How it was tested](#how-it-was-tested) - [Overcast](#overcast) - [Forecast and timer](#forecast-and-timer) - [Rain and snow](#rain-and-snow) - [Fog](#fog) - [Wind and gusts](#wind-and-gusts) - [Waves and lightning](#waves-and-lightning) - [Temperature](#temperature-ace) - [Multiplayer](#multiplayer) - [The way back](#the-way-back) - [Small oddities](#small-oddities) - [Where the Biki is wrong](#where-the-biki-is-wrong-or-incomplete) - [Practical rules](#practical-rules) - [Not tested](#not-tested)

## Short version

1. In singleplayer an overcast change takes at least 60 minutes, even if you ask for 10 seconds.
2. On a dedicated server, `setOvercast` run **on the server** changes the server in the given time. Its clients follow much more slowly and need up to an hour. After a 5 minute change from 0.1 to 0.9, the server was at 0.90 and the clients at 0.13, with a blue sky and no rain.
3. Running `setOvercast` **on the client as well** changes nothing, not even when repeated every 10 s.
4. `0 setOvercast x; forceWeatherChange;` on the server brings value and clouds to all connected clients at once. It costs one long frame of 0.3 to 0.5 s and is clearly visible. **STORM doesn't use it in normal play** (decided, see DESIGN.md).
5. Many short time skips on a client raise its overcast within about two minutes, without a long frame. Light and rain follow, but **no clouds** appear. **STORM doesn't use `skipTime` in any form**, because it can interfere with the mission and other mods (decided, see DESIGN.md).
6. Rain and snow need overcast of 0.5 **on the client**. Above that, the engine also starts rain on its own.
7. Whenever a weather change runs out, the engine rolls a new random forecast. Values that should stay have to be set again.
8. ACE writes the wind every second, and adds its own temperature on top. Both have to be handled separately.

## How it was tested

| | Singleplayer | Dedicated server |
|---|---|---|
| Date of the test | 2026-12-16 | 2026-12-16 |
| Game | Arma 3 2.22.154089, no mods | Same version, CBA and ACE |
| Terrain | Stratis, 2035-06-21, 12:00 | Same |
| Machines | One game | Server and two clients, all on one PC |
| Cloud quality | Very high, 1600x900 | `cloudsQuality = 3`, 960x540 |
| Weather settings in Eden | No manual override | No manual override |

- The values (`overcast`, `rain`, `fog`, `windStr` and so on) were written to the RPT before the command, in the same frame, 3 frames later, and after 1, 5 and 10 s. On the server round, every machine wrote them twice a second.
- "Stall" is the longest single frame around the command.
- Clouds were judged by **screenshots with a fixed camera**. `simulCloudDensity` and `simulCloudOcclusion` showed clouds for clients with a clear sky, so don't use them as proof. **M**
- The long singleplayer rates ran at `setAccTime 4`. A control run at normal speed gave the same rate per minute of game time (0.01668 and 0.01667). **M**
- Don't judge clouds with accelerated time: the value moves, but the sky stays clear. **M**
- `VR` has no clouds, so cloud tests need a real terrain. **M**

How often each test was run:

| Test | Runs |
|---|---|
| Natural change in singleplayer | Once per row of the table |
| Single force in singleplayer, from 0.1 to 0.9 | Once without fog, and once each with fog 0.3, 0.5 and 0.7 |
| `skipTime` variants in singleplayer | Once per row, the day variants several times with different values |
| Dedicated server | Three rounds: 1 = forces, steps, late joiner. 2 = natural change on the server only, late joiner and repair. 3 = natural change on the server and one client, small skips |

The test missions and runners are on the branch `overcast-test-mission`. It exists only locally and is not part of the repository. To repeat a test, the description above and the commands below are enough.

## Overcast

### Natural change in singleplayer

Plain `time setOvercast value`, rate per minute of game time. All **M**.

| From -> to | Duration given | Rate per minute | Whole change takes |
|---|---|---|---|
| 0 -> 1 | 0, 60 or 600 s | 0.0167 | 60 min |
| 0.5 -> 1 | 600 s | 0.0083 | 60 min |
| 0 -> 0.5 | 600 s | 0.0083 | 60 min |
| 0.4 -> 0.6 | 600 s | 0.0033 | 60 min |
| 1 -> 0 | 600 s | -0.0167 | 60 min |
| 0 -> 1 | 3600 s | 0.0111 | 90 min |
| 0 -> 1 | 7200 s | 0.0067 | 150 min |
| 0.6 -> 0.2 | 7200 s | -0.0027 | 150 min |
| 0 -> 1 | 14400 s | 0.0037 | 270 min |

- The **total time** is fixed, not the rate. A small change takes as long as a large one.
- All measurements fit `total = max(60 min, duration + 30 min)`. Durations between 10 and 60 minutes were not measured. **A**
- The change is linear. The totals come from the measured rate, the changes were not watched to the end.
- Time until a value in between: `total * (value - start) / (target - start)`. From 0 to overcast 0.5 that is 30 min with target 1, but 50 min with target 0.6.
- The clouds follow the value with a delay and look thinner than the value suggests. `simulWeatherSync` brings them up to the value (stall 0.36 s). The value, fog, rain and the running change stay as they are. **M**
- Seen later on VR, in three runs, during a storm with STORM setting rain, gusts, waves and wind every second: from 0.704 towards 1, overcast rose by 0.0058 per minute over 4 minutes (`setAccTime 4`). That would take about 51 minutes, so the 60 minutes aren't exact in every case. The reason is unknown. Setting the other values every second doesn't slow the clouds down. **M**
- `setTimeMultiplier` speeds up the value (0.167 per minute at 10x), but the clouds don't follow. **M**

### Natural change on a dedicated server

Always starting at 0.1, with `300 setOvercast 0.9`. All **M**.

| Round | Run on the server | Run on client 1 | Run on client 2 | Server after 5 min | Client 1 | Client 2 |
|---|---|---|---|---|---|---|
| 2 | Yes | No | No, joined after 3.5 min | 0.90 | 0.13 | 0.66 |
| 3 | Yes | No | Yes, in the same moment | 0.90 | 0.13 | 0.13 |

Round 3 in detail. Both clients were connected before it started, and nothing was forced, not even at the start:

| Time after the command | Server | Client 1, no command | Client 2, same command | Rain on the server | Rain on the clients |
|---|---|---|---|---|---|
| 0 min | 0.100 | 0.098 | 0.098 | 0 | 0 |
| 2 min | 0.43 | 0.104 | 0.105 | 0 | 0 |
| 5 min | 0.90 | 0.134 | 0.134 | 0.55 | **0** |
| 9 min | 0.90 | 0.191 | 0.191 | 0.47 | **0** |
| 12 min, client 2 repeated the command every 10 s for the last 3 min | 0.90 | 0.233 | 0.233 | 0.41 | **0** |

- **The server** follows the given duration. This is different from singleplayer. Seen in all three rounds.
- **The command on a client has no effect.** Both clients stayed within 0.0002 of each other, with a single call and with repeated ones. The server sends its value every few seconds and overwrites the client's own target. Tested in one round, on one client.
- **How the client follows:** it moves in a straight line towards the latest value from the server, and would arrive one hour after the mission start. After a force, the hour seems to start again (round 2). As a formula, per second: `(server - client) / (3600 - seconds since the mission start or the last force)`.
- This formula was within 0.0003 of the logs over 14 minutes (round 3, both clients) and 5 minutes (round 2). It replaces the one in the first version of this document, which was only right for the first minutes.
- What happens after the hour was not tested. Probably the next hour starts (**A**). A change late in such an hour would then reach the clients sooner.
- The worst case for a client is therefore close to singleplayer: `60 min * (0.5 - start) / (target - start)`, plus up to half of the duration, until it can rain. From 0.1 to 0.9 that is about 33 min. **A**, calculated. The longest observation was 14 minutes.
- A client that joins later starts with the server's current value. Two players can have completely different weather, depending on when they joined.
- The sky stayed clear on both clients in all pictures of round 3, which went up to overcast 0.26.
- After the change, the server kept 0.90 for the remaining 9 minutes, although its forecast had moved to random values (0.81 and 0.70). Its rain fell slowly, from 0.60 to 0.37.

![A client before and after a force on the server](weather-engine/client-lag.jpg)

Round 2. Left: the server is at 0.90 after a natural change run on the server only. Right: the same client, 5 s after `forceWeatherChange` on the server.

### Small time skips on a client

Not used by STORM. `skipTime` can interfere with mechanics of the mission or of other mods that depend on the time (decided, see DESIGN.md). The results are kept here for reference.

Run on client 1 only, at the end of round 3. The server was at 0.90, the client at 0.28. One run, all **M**.

```sqf
// on the client, scheduled. 50 times, every 2 s
isNil { 0 setOvercast 0.9; skipTime 0.05 };     // 3 minutes ahead
private _frame = diag_frameNo;
waitUntil { diag_frameNo > _frame + 1 };
skipTime -0.05;                                 // and back
```

| What | Result |
|---|---|
| Overcast on this client | 0.28 -> 0.51 after 14 s, 0.80 after 54 s, 0.88 after 100 s |
| Longest frame | 0.06 s, the same as on the client without skips. No stall |
| Rain | Started by itself when the client passed 0.5, up to 0.40. It jumps a little with each skip (0.35 to 0.40) |
| Light | Gets darker and greyer |
| Clouds | **None**, also 20 s after the last skip |
| Time of day | 3 minutes ahead for about two frames each time, correct afterwards |
| The other client | Not affected |

- Each skip covers `180 s / remaining seconds of the hour` of the gap, about 6 % here. This is the same rule as above, only with skipped time.
- `setOvercast` in this code is probably not needed, because the server's value is the target anyway. **A**
- A long skip of one hour does create clouds, but with a stall (see below). So the stall seems to be the price of clouds that appear at once, whatever the command. **A**
- Not tested: whether fog hides the missing clouds well enough, whether snow works the same, the way back, singleplayer, and other scripts that read the time during a skip.

![A client without and with small time skips](weather-engine/small-skips.jpg)

Both pictures are from the same moment.

### `forceWeatherChange`

Not used by STORM in normal play. This section shows what it would do, for example behind a black screen.

```sqf
// singleplayer, or on the server
0 setOvercast 0.9;
forceWeatherChange;
```

Singleplayer, all **M**:

| What | Result |
|---|---|
| Overcast and clouds | At the target at once, in both directions |
| Stall | One frame of 0.27 to 0.34 s |
| Date and time | Unchanged |
| `windStr` | Same value as overcast, at once |
| `gusts` | 0.7 x `windStr`, at once |
| Wind vector | Moves smoothly |
| Waves, lightning | Unchanged, a running change continues |
| Fog without a running change | Unchanged |
| Running `setFog` change | **Ends at once at its target** (0.18 -> 0.6) |
| Running `setRain` change | Continues |
| Snow or rain parameters | Unchanged |

- The jump from 0.1 to 0.9 is obvious: blue sky turns grey and the landscape gets darker.
- **Small steps** hide it well. With 40 steps of 0.02, one per second, the same clouds grow denser and a single step is hardly visible. But every step costs the full stall of about 0.3 s, no matter how small it is.
- **Fog** hides the sky from about 0.5. The change of light and colour is still visible.
- `0 setOvercast x` without a force isn't immediate. It is a natural change.

![Overcast raised in small forced steps](weather-engine/force-steps.jpg)

### `skipTime`

Not used by STORM. `skipTime` can interfere with mechanics of the mission or of other mods that depend on the time (decided, see DESIGN.md).

Singleplayer, all **M**. The target was 0.9, starting at 0.1.

| Commands | Overcast | Clouds | Side effects |
|---|---|---|---|
| `86400 setOvercast 0.9; skipTime 24`, then `skipTime -24` a frame later | 0.884 | **No change** | No stall, date kept. Fog gets a random value (-0.10 to 1.06), rain jumps to 0 or 1 |
| `skipTime 24` and `skipTime -24` in the same frame | No change | No change | Date ends a day early |
| `skipTime -24`, `setOvercast`, `skipTime 24` in the same frame | 0.884 | No change | Date ends a day late |
| `3600 setOvercast 0.9; skipTime 1`, then `skipTime -1` a frame later | 0.634 | Follow | Stall 0.28 s, fog and date kept |
| `0 setOvercast 0.9; simulWeatherSync` | No change | - | Stall 0.15 s |

- A skip moves overcast by `skipped time / (duration + 30 min)` of the way. This is why an hour reaches two thirds, and a day doesn't quite reach the target.
- The day trick gives a value without clouds and ruins fog and rain. Don't use it.
- The Biki also suggests `simulWeatherSync` after the day trick. That combination was not tested.

## Forecast and timer

`overcastForecast`, `fogForecast` and `nextWeatherChange` show what the engine plans next. They behave differently on each kind of machine.

| | Singleplayer | Dedicated server | Client |
|---|---|---|---|
| `overcastForecast` after `setOvercast` | The target, at once (**M**, **Z**) | The target, at once (**M**) | The **current** value of the server, not the target (**M**) |
| `nextWeatherChange` after `setOvercast` | Usually unchanged (**M**, **Z**) | Set to the duration, 300 after `300 setOvercast 0.9` (**M**, all rounds) | Always 4 to 5 s, because the server keeps sending new values (**M**) |
| `nextWeatherChange` after `setFog` | Set to the duration (**M**, **Z**) | Set to the duration (**M**) | Always 4 to 5 s (**M**) |

- A client can't see the target of a change, and not how long it takes. If clients need that, STORM has to send it. **M**
- When the timer runs out, the engine rolls a new random forecast. **Z**, and **M** on the dedicated server: after changes to 0.9, the forecast went to 0.48, 0.81 and 0.70.
- The new timer varies a lot. We saw about 24, 24, 19 and 238 min, Zorn saw 55 min. The Biki says at least 90 min.
- On the dedicated server, overcast **didn't move** towards the new random forecast. It stayed at 0.90 for the 4 minutes we watched, twice. **M**. What it does later in that time is unknown.
- In singleplayer, `nextWeatherChange` often stood still, for example at 3596 while overcast rose for 26 minutes of game time. Don't use it as a clock. **M**
- `fogForecast` already shows the limit described in [Fog](#behaviour). **Z**

## Rain and snow

Snow is rain with other parameters. The engine treats both the same.

| Fact | |
|---|---|
| No rain at overcast 0.48 and below, whatever `setRain` says | **M** |
| In multiplayer, the overcast **of the client** counts. With rain 0.55 on the server, clients below 0.5 had none | **M**, two rounds |
| At exactly 0.5 it rains, but unsteadily (0.83 to 0.97 instead of 1) | **M** |
| From 0.52 it is steady (0.995) | **M** |
| `0 setRain 1` below 0.5 isn't lost: the rain starts by itself once overcast passes 0.5 | **M** |
| Going below 0.5 fades the rain out over about 15 s | **M** |
| Above 0.5 **the engine starts its own rain** after `0 setRain 0`: once after 30 s (up to 0.84), once after about 6 min (0.28) | **M** |
| `3600 setRain 0` doesn't stop rain, it only fades it out over the hour | **M** |
| A value set once drifts: rain 0.6 on the server was at 0.51 after about 4 min | **M** |
| Rain parameters are local to each client | **B** |
| `rainParams` on a dedicated server returned 17 values, not an empty array | **M** |
| `setRain` with parameters is ignored on a dedicated server | **B**. But after `BIS_fnc_setRain` on the server, `rainParams` there returned the new values (**M**) |
| The rain of the clients is behind the server. In a fade from 0.4 to 0 within 20 s, the server was at 0.03 after 19 s and a client at 0.13. 7 s later the client was at 0.03 | **M** |
| Going 0.7 -> 0.95 -> 0.7 in a mission with snow keeps the snow and its amount | **M**, singleplayer |

So rain has to be set again and again during a storm, also if the storm should be dry. Once per second with `1 setRain value` or `0 setRain value` works: it stayed dry for 4 minutes at overcast 0.7, and `nextWeatherChange` went on counting down undisturbed. **M**, singleplayer, three runs.

The content of the 17 values on the server was not checked. They are probably the defaults of the terrain (**A**), so the server still can't know what a mission has set on its clients.

### Rain parameters

They describe how a drop looks and moves, and whether it is snow. There are three ways to set them:

| Command | Where | Note |
|---|---|---|
| `setRain [...]` with 17 values | Local | Since 2.08. **B** |
| `setRain (config path)` | Local | The class must contain a class `RainParticles`. **B** |
| `[...] call BIS_fnc_setRain` | Run on the server, effect everywhere | Since 2.10, also takes care of late joiners. The old beta used it. **B** |

- An empty array `[]` or `configNull` goes back to the default of the terrain. **B**
- `time setRain value` changes only the amount, never the parameters. The two are independent.
- `setTimeMultiplier` doesn't speed up `setRain`. **B**
- The parameters have no duration. They can't be blended, the look switches at once. **B**
- For a clean switch, the old beta faded the rain to 0 in the first third of a transition, switched at half time and faded in during the last third. **O**
- In config, `snow` and `dropColorStrong` are written as 0 or 1. `setRain` with an array needs real booleans, so values read from config have to be converted. **O**
- Order of the 17 values: texture, drops in the texture, minimum density, radius, wind coefficient, fall speed, random speed, random direction, width, height, colour, light in front, light behind, refraction, refraction saturation, snow, strong colour. **B**
- `texDropCount` has to match the texture, for example 16 for `snowflake16_ca.paa`. **B**
- The old beta's snow used a larger radius (25 instead of 15 m), slower flakes (6 instead of 25 m/s) and more wind influence (0.1 instead of 0.05). **O**

The `snow` value does more than change the look. If it is true, the engine plays the snow sound instead of the rain sound, switches thunder and lightning off, and stops updating `humidity`. **B**

### Humidity and wet footsteps

| Fact | |
|---|---|
| `humidity` decides whether footsteps sound dry or wet. `setHumidity` is local | **B** |
| When rain starts, `humidity` rises to 1 within about half a minute | **M** |
| When rain stops, it falls slowly | **B** |
| With snow it stays where it was. In our snow test it stayed at 1 the whole time, because it had rained before | **M** |

A storm of snow, sand or ash that starts after rain therefore keeps the sound of wet footsteps for a long time. The old beta set `setHumidity 0.25` on every client to avoid that in the snow (**O**). STORM now has a value for it in each weather preset, see "Wet ground" in [DESIGN.md](DESIGN.md#wet-ground).

ACE has its own humidity value, which has nothing to do with this one. It is 100 % when it rains and overcast is above 0.7. **C**

## Fog

### Parameters

`time setFog [value, decay, base]`, and `fogParams` returns the same three values.

| Value | Range | Effect |
|---|---|---|
| `value` | 0 to 1 | Density at the base altitude |
| `decay` | -1 to 1 | How fast the fog gets thinner with altitude. 0 = the same everywhere. Negative = the fog is above the base, like a ceiling |
| `base` | -5000 to 5000 m | Altitude above sea level where `value` applies |

All **B**. With a positive decay, the fog **below** the base is denser than `value`. How dense it is at an altitude, measured in pictures from Livonia and Altis on 2026-12-23 (**M**):

```
density = fogBeta0Max * (e^(4 * value) - 1) / (e^4 - 1) * e^(decay * (base - altitude))
```

- `fogBeta0Max` is a value of the terrain, see [Terrain and altitude](#terrain-and-altitude).
- It fits 21 fogs with an average error of 2 %. The fit gave 4.02 instead of 4, and 1.00 for the decay.
- It is a formula that fits the pictures, not one from the code of the game.
- Between Altis and Livonia the fit gave a factor of 13.7, not the 10 of `fogBeta0Max`. Light and exposure are different there, so this number is less certain. STORM uses 10, and counts with a quarter more sight there, see [DESIGN.md](DESIGN.md#fog).
- `value` isn't even: from 0.5 to 1 the fog gets 8 times as dense.

| Decay | Density halves every | Ten times as dense per |
|---|---|---|
| 0.0079 | 88 m | 291 m |
| 0.0157 (what clients got from 0.013 in multiplayer) | 44 m | 147 m |
| 0.0236 | 29 m | 98 m |
| 0.0393 (STORM's ground fog), calculated | 18 m | 58 m |
| 0.05 | 14 m | 46 m |

The Biki gives a decay of 0.0049333 for half the density every 500 m (**B**). That is 3.5 times too slow in our pictures.

**How it was measured:** `tools\pictures.ps1 visibility` puts black and grey plates 10 to 1300 m from a camera and reads their brightness from the pictures. Distance at which the black plate had a brightness of 63 of 255 on Livonia:

| Fog | Measured | Formula |
|---|---|---|
| 0.3, no decay | 546 m | 548 m |
| 0.5, no decay | 251 m | 255 m |
| 0.7, no decay | 115 m | 116 m |
| 1, no decay | 35 m | 35 m |
| 0.4, decay 0.0157, at the base | 382 m | 375 m |
| Same, 150 m below the base | 45 m | 45 m |
| 0.5, decay 0.0079, 300 m below the base | 27 m | 28 m |

### Behaviour

| Fact | |
|---|---|
| `setFog` and `setOvercast` changes run at the same time, in either order. Older notes say the opposite | **Z** |
| When a `setFog` change ends, the engine picks a new random forecast, for example from 0.4 to 0.36 | **Z** |
| `forceWeatherChange` ends a running fog change at its target | **M** |
| Setting the fog again in the same frame avoids that jump, see below | **M**, dedicated server |
| After `setWindStr`, a fog change with a duration is limited to `1 - windStr`. With `0 setWindStr 0.6; 30 setFog 1`, `fogForecast` shows 0.4 at once and the fog stops there | **Z** |
| A fog change with duration 0 isn't limited | **B** |
| The limit does **not** apply if `windStr` comes from overcast: fog reached 0.6 at `windStr` 0.6 | **M** |
| From about 0.5, fog (without decay) hides the sky | **M** |
| `setTimeMultiplier` speeds up a fog change | **B** |
| Set again every 7 to 8 s with `15 setFog`, fog stayed within 0.01 of its value for 5 minutes, and the engine never picked its own forecast | **M**, singleplayer, one run |
| `0 setFog x` and `3600 setFog x` in the same frame: the fog is at `x` within 2 s and stays there for at least 2 minutes. `overcastForecast` doesn't change either | **M**, singleplayer, one run |
| While fog is set every few seconds, overcast still moves to its target, and even a bit faster: 0.0083 and 0.0073 per minute instead of 0.0058 without fog. The reason is unknown | **M**, singleplayer, two runs |

```sqf
// on the server, only together with a force, all in one frame (isNil { ... } in a scheduled script)
private _fog = fogParams;
0 setOvercast 0.8;
forceWeatherChange;
0 setFog _fog;
_remainingTime setFog _target;
```

On the server the fog continued without a jump. Clients jumped a little, from 0.17 to 0.24, because their fog lags behind the server and a force brings it up to date.

### Fog in multiplayer

| Fact | |
|---|---|
| Fog is the weather value that is synchronised best, also for late joiners | **B**, and right for late joiners in our test (**M**) |
| Clients follow within seconds, not exactly. In a 30 s change from 0.1 to 0.5 they were up to 0.06 behind | **M** |
| `0 setFog` on the server isn't immediate on clients. They take about 10 to 15 s, slower towards the end | **B** |
| **Clients only get multiples of 1/127 for the decay.** 0.013 on the server was 0.0157 on every client, 0.02 was 0.0236. Density and base altitude were right, within 0.002 and 0.3 m. So the same fog looks different in singleplayer, unless the decay is such a multiple | **M**, dedicated server, one round |
| Values above 1 work where the command runs, but are cut to 1 for everyone else | **B** |

### Terrain and altitude

- The same parameters look different on different terrains. On Livonia, fog is **much thinner**: with fog 0.7 the trees at the edge of a field were still clear, while on Altis they were nearly gone (#63). **M**, pictures from 2026-12-16
- The reason is `fogBeta0Max` in `CfgWorlds`. It says how dense fog 1 really is (**B**), and on Livonia it is ten times lower:

| Terrain | `fogBeta0Min` | `fogBeta0Max` | `fogHeight` |
|---|---|---|---|
| Altis | 0 | 0.05 | 0 |
| Stratis, Malden, VR | 0 | 0.05 | 0 |
| Lythium | 0 | 0.05 | 0 |
| Tanoa | 0 | 0.05 | 2000 |
| Livonia | 0 | **0.005** | 2000 |

All **M**, read in game.

Livonia is not the only one. The configs of 122 terrains (game and Workshop, read on 2026-12-23) have only two values: 95 have 0.05 and 27 have 0.005. **B**

- 0.005 for example: Livonia, Chernarus 2020 (CUP), Virolahti, Rosche, Sumava, Yulakia, Vereskovo, Korsac and Lybor (also winter), Hue, Mehland, Fjord, Arctic-Expanse.
- The terrains of Western Sahara, Global Mobilization, S.O.G. Prairie Fire, Spearhead 1944 and CSLA are not in this list, their files are encrypted. The value can only be read in game.
- A mod can change the value. Fluffys Enhanced Lighting 2.0 sets 0.05 for Livonia. STORM reads the value in game, so it then corrects nothing.

The other values from the configs of both terrains (`map_altis.pbo` and `map_enoch.pbo`, read on 2026-12-23):

| Value | Altis | Livonia | What it does |
|---|---|---|---|
| `fogBeta0Max` | 0.05 | 0.005 | Density of fog 1. The big difference |
| `fogColor` in the brightest daylight | {0.3, 0.44, 0.74}, 15 | {0.105, 0.145, 0.2}, 11.5 | Brightness of the fog. It is darker and greyer on Livonia, so it may cover things less at the same density (**A**) |
| `hazeBaseBeta0` | 0.00008 | 0.00012 | Haze in clear weather. Tiny against a storm |
| `hazeDensityDecay` | 0.00036 | 0.0006 | How fast the haze gets thinner with altitude |
| `startFogBase`, `forecastFogBase` | 0 | 250 | Only for the fog of the terrain at the start. `setFog` replaces it |
| `startFogDecay`, `forecastFogDecay` | 0.014 | 0.018 | Same |
| `fogBeta0Min`, `startFog`, `forecastFog`, `hazeDistCoef`, `hazeFogCoef`, `skyColorInfluencesFogColor` | 0, 0, 0, 0.1, 0.98, 0 | Same | |

- **A denser fog is possible on every terrain.** A higher value is the first way, up to 1. After that only a base further above the players helps, and that needs a decay. With 0.4, decay 0.0157 and a base 300 m above the camera, Livonia showed nothing beyond 60 m, and with 500 m nothing at all. **M**
- What this can't do: with a decay the fog is thinner far above the players, so aircraft on Livonia see more than on Altis.
- STORM does this, see "Fog" in [DESIGN.md](DESIGN.md#fog). Distance at which the contrast between a black and a grey plate falls to 10 % of what it is in clear air at 10 m. **M**, one picture each, the camera 30 m above the players:

| Preset | Altis | Livonia without the correction | Livonia with it |
|---|---|---|---|
| `Static_30` | 405 m | More than 1300 m | 674 m |
| `Static_50` | 155 m | More than 1300 m | 321 m |
| `Static_70` | 63 m | 973 m | 117 m |
| `Static_90` | 27 m | 419 m | 44 m |
| `Dynamic_20` | 124 m | 1299 m | 130 m |
| `Dynamic_40` | 23 m | 423 m | 30 m |

![The same fog on Altis, and on Livonia before and with the correction](fog_altis_livonia.jpg)

- The same at four places of each terrain (runway, low, middle, high: Altis 9 to 220 m, Livonia 12 to 319 m above sea level). **M**, `tools\pictures.ps1 visibility -Places`:

| Preset | Altis | Livonia without the correction | Livonia with it |
|---|---|---|---|
| `Static_30` | 234 to 468 m | Not measured | 429 to 663 m |
| `Static_70` | 53 to 68 m | 584 to 991 m | 100 to 124 m |
| `Dynamic_20` | 71 to 125 m | Not measured | 100 to 129 m |
| `Dynamic_40` | 18 to 23 m | 281 to 438 m | 28 to 33 m |

- So the correction works the same everywhere on Livonia, also at high altitude.
- The presets in these tables have names that are gone: `Static_30`, `_50`, `_70`, `_90` had a view distance of 350, 130, 55 and 25 m, `Dynamic_20` and `_40` were layers with 45 and 13 m.
- STORM uses a decay of 0.0078 for the static presets. The samples in [Fog in multiplayer](#fog-in-multiplayer) don't show if the game rounds the decay up or to the nearest step. 0.0079 is a bit more than 1/127, so clients could get 0.0157 from it.
- With the static presets, one still sees 1.6 to 2.1 times as far as on Altis over the runway, and 1.3 to 1.9 times at the other places. A part of it is the decay: from `Static_50` on, the fog is about 20 % thinner at the camera than at the players. The rest is unknown. Light and exposure are different on the two terrains, so small differences don't say much (**A**).

- Other values of the terrain: `fogHeight`, `hazeFogCoef`, `horizonFogColorationStart`, `skyColorInfluencesFogColor`, and the start and forecast values for fog, base and decay. **B**
- The old beta has a function that writes these values for all loaded terrains to the RPT (`addons/based/functions/fn_getCfgWorld_fog_data.sqf`, tag `v0.5.0.8.beta`). **O**
- On terrains far above sea level, fog that was tuned near sea level looked too thin. The old beta raised the base a little more there, up to 230 m extra at 900 m. Its own comment calls this a temporary solution. **O**. **We couldn't confirm it:** on Lythium, the same dynamic fog looked just as dense at 1294 m as at 32 m, with a base 180 m above the ground at both places. With the base 115 m higher, nearly nothing was visible, and with 230 m nothing at all. **M**, pictures. A fog whose base doesn't follow the players is thinner up there, so that may have been the reason (**A**)
- For fog with a decay, the base has to follow the players, otherwise they leave it by going uphill. The old beta used the ground altitude of the largest group of players (in steps of 25 m, without Zeus) and set the fog again every 15 s. **O**
- That altitude has to be limited at sea level, otherwise it can go below it (#81). **O**

## Wind and gusts

| Fact | |
|---|---|
| `windStr` is always equal to overcast, `gusts` to 0.7 x `windStr` | **M**, singleplayer without manual override, Stratis, no mods. **Not reproduced on 2026-12-22**: on VR with CBA, ACE and ZEN, `windStr` was 0.1 and `gusts` 0 at overcast 0.7, with and without the override, see below |
| `60 setGusts 1` and `0 setGusts 0.3` had no effect, with or without a force | **M**, singleplayer without manual override, Stratis, no mods. **Not reproduced on 2026-12-22**: `setGusts` worked with and without the override, see below |
| With "Manual Override" for wind and waves in the Eden intel settings, `setGusts` works and `gusts` no longer follows overcast: 1 at overcast 0.7. `setWaves` was at 0.9993 after being set to 1 | **M**, singleplayer, three runs. On 2026-12-22 `setGusts` worked the same way without the override, so the override isn't what makes it work |
| `gusts` is local: after `setGusts` on a dedicated server, the clients stayed at 0 | **M** |
| `setGusts` acts one or two frames later, so two calls in a row overwrite each other | **B** |
| `setWind` doesn't change `windStr` | **Z** |
| `setWind` has no duration. `setWind [x, y, true]` locks the wind | **B** |
| `setWind` is global on the server. On a client it is overwritten again | **B** |
| `setWind` is **not immediate** and not exact, see below | **M**, singleplayer |
| Server and clients had the same wind, within 0.2 m/s (with ACE) | **M**, round 3 |

After `setWind [3, 4, true]` (5 m/s) in singleplayer, `wind` rose from 0 by about 0.25 m/s per second, so it was still below 5 m/s after 15 s. At overcast 0.9 the rest came within 5 s. After that, `wind` stayed between 6.1 and 6.8 m/s, with a slightly changing direction, and didn't go back to 5 at low overcast either. The reason is unknown, gusts are a guess (**A**). In a later run with gusts 1 and a wind of 10 m/s set every second, `wind` was between 11.5 and 13.8 m/s (**M**). After the storm, ACE's wind simulation took over again from the wind of before the storm without a jump (**M**, one run). So don't compare `wind` with the value that was set, and don't expect a small wind to be there at once.

**Gusts are added to the wind, and they can get stuck.** Measured in singleplayer on VR, with "Manual Override" for the wind, ACE's wind simulation paused and no storm (**M**, two runs):

- With gusts 0 from the start, `wind` was exactly the value that was set.
- With gusts 1 and a wind of 5 m/s, `wind` was 1.0 to 1.9 m/s above it, also slightly from the side. The game draws a new gust after 30 to 60 seconds, sometimes later, and holds it until then.
- **`setGusts` with 0 or 0.01 doesn't end a gust.** It stopped at 1.5 m/s for the whole 3.5 minutes with 0, also after `setWind` with 0 m/s, and at 1.7 m/s for 2 minutes with 0.01.
- An earlier note here said that going from 0 or 0.01 up to 1 draws a new gust at once. **That is wrong**, see the next measurement.

**A script can't remove a gust or make the engine draw a new one.** Measured on 2026-12-17 in singleplayer on VR, with "Manual Override" for the wind and ACE's wind simulation paused (**M**, the autotest mission):

- A gust drawn during a hurricane of 30 m/s was 9 to 10 m/s. It stayed for at least 60 s after the storm, so a wind of 5 m/s that was set became about 14 m/s.
- None of these removed it: `setGusts 0`; `setGusts` from 0 to 1 and back to 0; a wind of 0 m/s for 0.4 s; all of it within one frame; waiting for a new gust with a wind of 5 m/s.
- So the engine alone decides when a gust ends. Its size seems to come from the wind at the moment the engine draws it (**A**). On 2026-12-22 three gusts drawn at 30 m/s were 7.2, 11.8 and 6.1 m/s, so at least part of it is random (**M**).

**With and without "Manual Override" it is the same.** Measured on 2026-12-22 in singleplayer on VR with CBA, ACE and ZEN, ACE's wind simulation paused, the same probe once with `windForced=1` and once with `windForced=0` in the autotest mission (**M**, one run each):

| | Override on | Override off |
|---|---|---|
| At the start, overcast 0.7 | `windStr` 0.1, `gusts` 0 | `windStr` 0.1, `gusts` 0 |
| `setGusts 0` and `setGusts 1` | `gusts` is 0 or 1 | `gusts` is 0 or 1 |
| Gust drawn at 30 m/s with gusts 1 | +7.2 m/s | +11.8 m/s |
| After `setGusts 0` and a wind of 5 m/s | `wind` 12.2, for at least 60 s | `wind` 16.7, for at least 60 s |
| No wind for 0.4 s | Down to 2.2 for a moment, then back | Down to 6.9 for a moment, then back |
| One frame of everything, a new gust at 5 m/s | No change | No change |
| A new wind of 30 m/s with gusts 1 | Draws a new size | Draws a new size (11.8 -> 6.1) |
| The same gust at a wind of 5, 10, 20 and 30 m/s | 7.27 to 7.29 | 1.51 |

- `setGusts` works with and without the override.
- Once drawn, a gust is a fixed amount added to the wind. It doesn't grow or shrink with the wind that is set.
- `setGusts 0`, no wind for 0.4 s, all of it within one frame and waiting at 5 m/s don't remove it. Only a new strong wind with gusts above 0 draws a new size.
- `windStr` stayed at the intel value 0.1 in both runs. So either the override flag doesn't matter in an Eden preview with these mods, or the old rows from Stratis don't hold here. The two weren't separated.

That is why STORM switches the engine's gusts off during a storm with wind and makes its own, see "Gusts" in [DESIGN.md](DESIGN.md#gusts). A gust that the engine drew before the storm stays, but at the small wind from before the storm.

During storms, `wind` was 0.7 to 5.4 m/s above the value that was set, about 70 measurements. The part was the same for a weak and a strong storm: 8 m/s became 10.23 and 18 m/s became 20.23. Two things follow from that:

- A storm without wind, like `IceFog`, isn't calm if it starts after a storm with gusts.
- After a storm, a gust can stay in a mission without gusts. This hasn't been looked at with ACE's wind simulation, which sets the wind again every second.

Steps of one second are visible in the vegetation, so a smooth change should be set every frame. **O** On a client of a dedicated server, the wind arrives about 3 times per second anyway, also when the server sets it every frame. See [Traffic of `setWind`](#traffic-of-setwind).

### ACE wind simulation

All **C**, server only.

- If the setting "Wind Simulation" is on, ACE calls `setWind` with lock **every second**. Every other wind is overwritten within a second.
- It draws a new speed and direction every few minutes (update interval x 2 to 6, divided by `1 + overcast`) from monthly data of the terrain, and moves there in a straight line. High overcast makes the wind turn more and change more often.
- `ace_weather_disableWindSimulation = true` on the server pauses it. `false` or `nil` resumes it. This is the official way.
- A paused simulation keeps its old plan. When it resumes, it sets **its own** wind again within a second, not the current one. There is no transition from the storm's wind to ACE's wind.
- So a storm has to pause ACE until the end, and bring the wind back to a sensible value before it resumes.

The wind in our server rounds was ACE's. It replaced the value of our reset, as expected from the code.

## Waves and lightning

| Fact | |
|---|---|
| `setWaves` and `setLightnings` change their values without "Manual Override" | **M** |
| Without "Manual Override" in the Eden intel settings, the changed values have no visible effect | **B**, both commands |
| A force doesn't change them and doesn't stop a running change | **M** |
| With snow parameters, there is no thunder and lightning at all | **B** |
| `waves` is local: after `setWaves` on a dedicated server, the clients stayed at 0 | **M** |
| On a client, one `setWaves` or `setLightnings` for a whole transition isn't reliable. `60 setWaves 0.5` ended at 0.494 and `60 setLightnings 0.5` at 0.43. After two commands back to 0, one client stayed at 0.48 and the other reached 0. Set once per second, each time for one second, both reached the target and went back to 0 | **M**, dedicated server, one round each |

## Temperature (ACE)

The engine has no temperature. This is ACE's, calculated on the server once per update interval (default 60 s) and sent to all clients. All **C**, unless marked otherwise.

```
temperature = day and night value of the month
            + ace_weather_temperatureShift        random, once per mission, around 0 (spread 4)
            - bad weather shift * overcast        random, around 4 degrees at overcast 1
            + ace_weather_temperatureShiftAPI     for scripts, since 3.21.3
```

- `ace_weather_temperatureShift` is ACE's own random value. Reading it and writing it back through the API counts it twice.
- Overcast already makes it colder. ACE uses the overcast of the **server**, so it gets colder while the clients still have a blue sky.
- `[shift, duration, id] call ace_weather_fnc_setTemperatureShift` (server, since 3.21.3) stores one shift **per id**. `ace_weather_temperatureShiftAPI` is the sum of all of them.
- Without an id, every call gets a new one, so the shifts **add up**. `[0] call ...` without an id, as shown in the ACE documentation, doesn't reset an earlier shift: after `[-5]` and `[0]` the shift was still -5 (**M**). Use a fixed id, or keep the returned one.
- After the first call of the function, a value written directly to `ace_weather_temperatureShiftAPI` is replaced at the next update.
- A change becomes visible with the next update, so up to 60 s later, and a transition moves in such steps.
- If the ACE setting "Weather" (`ace_weather_enabled`) is off, nothing is calculated and a shift has no effect. ACE's wind simulation doesn't run either (**C**). It is on by default.
- Maps and missions can bring their own data (`ACE_TempDay`, `ACE_TempNight`, `ACE_Humidity`, `ACE_Wind...` in `CfgWorlds`, also in `description.ext`). Terrains with snow in their rain parameters, or "winter" in the name, get winter temperatures if nothing else is defined.

### Bug in ACE's temperature shift

`ace_weather_fnc_setTemperatureShift` is broken in ACE 3.21.3 and 3.21.4, the only releases that have it so far. It was confirmed in game with 3.21.4 on 2026-12-16 (**M**). 3.21.3 has the same code (**C**).

| Call, always with the same id | Result in 3.21.4 (**M**) |
|---|---|
| Change to -5 over some seconds, while it runs | Right, 17.7 to 12.6 degrees |
| After it has finished | One more right update, then broken |
| Instant change to -5 | Broken from the next update |
| New change to -10 after a finished one | Broken, also after it has finished |
| Change back to 0 after a finished one | Broken while it runs, right again at the end |

"Broken" means: `ace_weather_currentTemperature`, `ace_weather_currentHumidity` and `ace_weather_temperatureShiftAPI` are undefined on the server, and every update writes a script error to the RPT.

- **Cause:** an instant change and a finished one are stored as a plain number. The update only accepts the number 0 and reads everything else as a list of four values.
- **Way around it:** set `ace_weather_temperatureShiftAPI = -5` directly on the server. This worked (**M**), but only as long as nothing in the mission, other mods included, has called the function. A smooth change then has to be done by our own code.
- **Other way around it:** never let a change finish. This is what STORM does, see [DESIGN.md](DESIGN.md#temperature). The temperature was never lost, with changes, a hold of 30 s, several storms in a row and the way back to 0 (**M**, ACE 3.21.4, two runs in singleplayer and one round on a dedicated server). From reading the code it only works as long as no other change finishes at a value other than 0 (**C**).
- **Fix:** [acemod/ACE3#11588](https://github.com/acemod/ACE3/pull/11588), open and not released (2026-12-16). The same calls worked with it.
- **How it was tested:** one run in singleplayer on VR with ACE 3.21.4 from the Workshop. The test mission called ACE's update itself once per second, because ACE's weather was switched off in the profile. The fix was tested with copies of the two functions, not with a built ACE. No dedicated server.

## Multiplayer

Dedicated server with two clients, all **M**. A hosted server was not tested. This table is about forces. For a change without a force, see [above](#natural-change-on-a-dedicated-server).

| Question | Answer |
|---|---|
| Who runs the force? | The server, and only the server |
| Connected clients | Right value and clouds within about a second. Stall of 0.35 to 0.55 s on each client, none on the server |
| Force on a client only | No effect |
| `simulWeatherSync` on the clients in addition | No benefit |
| Same sky for everyone? | Same cover, but the clouds have different shapes and positions |
| Rain after a force | Rises over about 10 to 20 s on the clients |
| Precision | Clients get rounded values, 0.9016 instead of 0.9. Don't compare with `==` |
| Steps of 0.05 every 3 s | Work, with about 0.5 s stall per step |
| Way back to 0.1 | Works the same |

### Players who join later

A player who joins during a forced storm gets the right overcast, fog and rain, but a **clear sky**. This happened in rounds 1 and 2. All **M**.

| Attempt | Result |
|---|---|
| Wait | Still clear after 18 s |
| `simulWeatherSync` on the clients | No effect |
| Force the **same** value again on the server | No effect |
| Force a **different** value on the server | Works, but every client has the stall |
| Local repair on the new client, with `skipTime` | **Works**, only this client has a stall (0.32 s). **Not used by STORM** |

The repair, for reference only. STORM doesn't use it, for the same reason as every other `skipTime`.

```sqf
// on the new client, scheduled, after the mission is running
3600 setOvercast overcast;
skipTime 1;
private _frame = diag_frameNo;
waitUntil { diag_frameNo > _frame + 1 };
skipTime -1;
```

The test used the storm's value (0.9) instead of `overcast`, which is nearly the same number on the client. Date, time and fog stayed right. Rain drops to 0 for a moment and is back to about 85 % after 8 s.

![A late joiner before and after the local repair](weather-engine/late-joiner.jpg)

### Traffic of `setWind`

STORM's own gusts call `setWind` on the server every frame for the whole storm. Does that cost network traffic? All **M**, 2026-12-22, one round of the multiplayer test (`tools\mptest-local.ps1 -Options windnet,only`, part `fn_scenarioWindNet.sqf`):

- Dedicated server (`arma3_x64.exe -server`) and one client with Steam, on one PC, VR, CBA and ACE. Arma 3 2.22.
- Four cases of 40 s each, in turns, three times. The storm: wind 10 m/s, gusts 1, gust pause 12 s.
- Traffic: the server's own numbers from `#monitords 1` (one line per second in the server's console log, in whole Kbps), averaged over the 40 s.
- The client recorded its `wind` every frame for 12 s after each window.
- The server ran at about 338 FPS for the first five windows, then at about 64 FPS for the rest, and the client at about 335 and later 32. The cause is unknown, nothing in the test changed. So each case was measured at both frame rates, and cases are compared at the same rate (table below the first one).

| Case | `setWind` calls per s | Server out, Kbps: mean (3 runs) | Client: seconds between two changes of `wind` | Client: mean / largest step |
|---|---|---|---|---|
| No storm (ACE's wind simulation runs) | 0 | 2.65 (2.55 to 2.71) | 1.0 to 1.3 | 0.9 to 1.6 / up to 2.5 m/s |
| Storm, "Advanced", every frame (as in the mod) | 338, later 64 | 2.91 (2.79 to 3.10) | 0.29 to 0.34 | 0.13 to 0.17 / up to 0.26 m/s |
| Storm, "Advanced", at most 10 per s (test only) | 10 | 2.70 (2.61 to 2.85) | 0.43 to 0.48 | 0.13 to 0.23 / up to 0.34 m/s |
| Storm, "Normal": every frame, but the value doesn't change | 338, later 64 | 2.10 (2.00 to 2.23) | 0 or 1 change in 12 s | the one change: 0.9 and 3.0 m/s, probably a gust of the engine (**A**) |

The same numbers by frame rate of the server, Kbps out. At 64 FPS every case was lower, also the one without any `setWind`, so the drop didn't come from the calls. Compare within a row:

| Server FPS | No storm | Every frame | At most 10 per s | "Normal" |
|---|---|---|---|---|
| about 338 (before the drop, clean) | 2.70, 2.71 | 3.10 | 2.85 | 2.23 |
| about 64 | 2.55 | 2.79, 2.85 | 2.61, 2.65 | 2.07, 2.00 |

What follows:

- **The engine doesn't send every call.** With 338 calls per second, the client's `wind` changed only about 3 times per second. With 64 calls per second it was the same. The traffic didn't grow with the number of calls either: 3.10 Kbps at 338 calls per second, 2.79 and 2.85 at 64.
- **The traffic follows the changes, not the calls.** A wind that doesn't change cost nothing extra, even when set every frame ("Normal" was the lowest of all, lower than ACE's wind simulation, which changes the wind about once per second). The gusts cost about 0.3 to 0.4 Kbps (40 to 50 bytes per second) for one client, compared to no storm at the same frame rate. That is close to the resolution of `#monitords` (whole Kbps per second).
- **10 calls per second save about 0.2 Kbps per client** (about 25 bytes per second), at both frame rates: 2.85 instead of 3.10, and 2.61 and 2.65 instead of 2.79 and 2.85. That is about half of what the gusts cost. The client then got fewer and slightly larger steps (0.45 s instead of 0.3 s, up to 0.34 m/s). Whether that is visible in the vegetation hasn't been looked at.
- ACE's own wind simulation makes larger steps than the gusts (up to 2.5 m/s, about once per second).
- The `NG` and `G` numbers of `#monitords` stayed at 0 all the time, so the number of messages couldn't be read.

What one client doesn't tell:

- The wind is the same for everyone, so the server probably sends the same updates to every client. Then the extra traffic grows with the number of players: about 0.4 Kbps each, 24 Kbps for 60 players. **A**, only one client was measured.
- A real network, packet loss, a full server with many objects and players, and a server that has to share its bandwidth limit with other traffic were not tested. The server's frame time with many scripts wasn't measured either: the frame rate was the same with and without the gusts, within 1 %.

## The way back

- Without a force, singleplayer needs at least 60 min. **M**
- Clients of a dedicated server need up to an hour as well. **A**, only the way up was watched.
- A force works in both directions, with the same cost. **M**
- In singleplayer, snow and its amount survived a force up and down again, as long as overcast stayed above 0.5. **M**
- If the baseline is below 0.5, the rain ends by itself when overcast gets there. **M**

## Small oddities

Things that surprised us and don't fit elsewhere. All **M**.

- Clients get overcast, fog and their forecasts in steps of about 1/254: 0.1 becomes 0.0984, 0.9 becomes 0.9016.
- A mission that starts with overcast 0.1 from its settings had a completely empty sky. After a force to the same 0.1, there were a few small clouds.
- The overcast value alone changes light and colours: at 0.9 without clouds, the sky is pale and the landscape dark. So a wrong sky is easy to miss in the values and easy to see in a picture.
- `skipTime 24` and `setDate` back to the old date in the same frame ends a day late. The skip seems to be applied after the script.
- A time skip on a client is only local and corrected within seconds, but for a moment `date` and `dayTime` are wrong for every script on that client.
- Rain on a client jumps a little after each local time skip, also if the server's rain is constant.
- At 60 times time acceleration (`setTimeMultiplier 60`), overcast needs about one real minute from 0 to 1. The sky stays clear anyway.

Known from the old beta and the issues, not tested again (**O**):

- The old beta froze all weather values with a force at the first storm. Today that isn't wanted any more.
- Issue #76 asks whether a force followed by a very long change (`9999 setRain x`) keeps the engine from changing values. Our answer for rain is no: the value drifts over the whole time, see [Rain and snow](#rain-and-snow). For overcast and fog it wasn't tested.

## Where the Biki is wrong or incomplete

| Biki | Our test in 2.22 |
|---|---|
| `setOvercast`: "Zero time means immediate change" | Takes 60 min in singleplayer without a force |
| `setOvercast`: the duration isn't respected | True in singleplayer and for clients. The dedicated server itself does respect it |
| `setOvercast`: weather is "periodically synchronised with the server" | The client gets the value, but only moves towards it very slowly |
| `setOvercast`: local effect | On a client of a dedicated server it has no effect, because the server's value overwrites the target |
| `setOvercast`, notes from 2013: `skipTime` by a day gives instant clouds | The value changes, the clouds don't |
| `setRain`: rain isn't possible below 0.7. A note on the same page says 0.5 | 0.5 is right |
| `skipTime`: server only | It also works locally on a client, long enough to repair the clouds |
| `forceWeatherChange`: skips smooth transitions | Only for overcast and fog. Rain, waves and lightning continue |
| `setFog`, note: fog is limited to `1 - windStr` | Not if `windStr` comes from overcast |
| `rainParams`: empty array on a dedicated server | 17 values |
| `nextWeatherChange`: at least 90 min for the next random change | 19 and 24 min on a dedicated server |
| `nextWeatherChange`, Zorn's note: `setOvercast` doesn't change it | True in singleplayer. On a dedicated server it is set to the duration |
| `setWind`: sets the current wind vector | `wind` gets there over many seconds, and ends up to about a third stronger |
| `setGusts`: changes the gusts | It changes how strong the next gust will be, not the one that blows now. That one stays until the engine draws a new one |

## Practical rules

**Do**

1. Run `setOvercast` on the server. Running it on the clients as well is useless.
2. Expect clients to need up to an hour. Start early, or warn.
3. Check overcast on the **client** if something depends on it, for example whether it can rain there.
4. Set rain again regularly while overcast is 0.5 or higher.
5. Keep overcast at 0.52 or higher if it should rain or snow.
6. Judge clouds with your eyes or a screenshot, not with `overcast`.
7. Set the fog again before its timer runs out, and limit a base that follows the players at sea level.
8. Switch rain parameters while it doesn't rain, and set `humidity` for snow, sand and ash.
9. Pause ACE's wind simulation for the whole storm, and bring the wind back before it resumes.
10. Set the engine's gusts to 0 before a strong wind, and make gusts with `setWind` instead. A gust of the engine from a strong wind stays for minutes.
11. Always use the same id for ACE's temperature shift, and mind [the bug](#bug-in-aces-temperature-shift) in 3.21.3 and 3.21.4.

**Avoid**

1. `forceWeatherChange` in normal play. At most behind a black screen, if somebody asks for it explicitly.
2. `skipTime` in any form, also locally on one client. Other scripts and mods see the wrong time, and a day also ruins fog and rain.
3. Expecting that all players of a dedicated server see the same weather during a natural change.
4. Testing clouds on `VR` or with accelerated time.
5. `setWindStr`, because it limits the fog.
6. Reading the target of a change from `overcastForecast` on a client, or using `nextWeatherChange` as a clock.

**If a force is used behind a black screen**

1. Run it on the server, not on clients. Forcing the same value twice has no effect.
2. Set the fog again in the same frame.
3. Players who join afterwards have a clear sky until overcast is forced to a different value again. The local repair uses `skipTime`, so STORM doesn't do it.

## Not tested

- A hosted server (a player as the server).
- What a client does after the first hour of a mission, and a natural change watched until the client arrives.
- Small time skips with snow, with fog, on the way back, in singleplayer, or on more than one client. No test is planned, because STORM doesn't use them.
- How much a time skip really disturbs other scripts and mods.
- A real network, more than two clients, weaker PCs. The stall may well be longer there.
- The traffic of `setWind` with more than one client, and whether steps of 0.45 s instead of 0.3 s are visible in the vegetation.
- Other terrains, other cloud quality settings, night.
- Everything marked **C**, and ACE's temperature shift on a dedicated server without our way around the bug.
- What `setWaves` and `setLightnings` look like with "Manual Override". Only the values were read. For `setGusts` see "Wind and gusts".
- Why `windStr` didn't follow overcast on VR with mods on 2026-12-22, unlike on Stratis without mods.
- Other mods that change the weather.
