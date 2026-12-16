# Arma 3 weather engine - Reference

What the weather engine of the game really does, as far as STORM needs it. It explains the numbers behind the Weather section in [DESIGN.md](DESIGN.md) and is meant for anyone who builds or changes a weather effect. Decisions are in DESIGN.md, not here.

Every statement has a source:

| Mark | Meaning |
|---|---|
| **M** | Measured in our test |
| **B** | From the Biki (command page or community note), not tested by us |
| **O** | From the old beta or earlier STORM notes, not tested here |
| **A** | Assumed: follows from the measurements, but not tested directly |

## Short version

1. In singleplayer an overcast change takes at least 60 minutes, even if you ask for 10 seconds.
2. On a dedicated server the server follows the given duration, but **connected clients hardly follow at all**. After a 5 minute change from 0.1 to 0.9, the server was at 0.90 and the client at 0.14, with a blue sky and no rain.
3. `0 setOvercast x; forceWeatherChange;` on the server is the only tested way that brings value and clouds to all connected clients at once. It costs one long frame of 0.3 to 0.5 s.
4. Rain and snow need overcast of 0.5. Above that, the engine also starts rain on its own.
5. A player who joins during a forced storm has the right values but **no clouds**. One short local command repairs it.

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
- `setTimeMultiplier` speeds up the value (0.167 per minute at 10x), but the clouds don't follow. **M**

### Natural change on a dedicated server

`300 setOvercast 0.9` on the server, starting at 0.1. All **M**.

| Time after the command | Server | Client 1 | Client 2, joined after 3.5 min |
|---|---|---|---|
| 0 min | 0.10 | 0.098 | - |
| 3.5 min | 0.66 | 0.115 | 0.654 |
| 5.3 min | 0.90 | 0.138 | 0.658 |
| Rain at 5.3 min | 0.54 | **0** | 0.55 |

- The server follows the given duration. This is different from singleplayer. A second run with `600 setOvercast 1` showed the same.
- The server sends its current value every few seconds. Each client then seems to start a new 60 minute change towards it, over and over.
- The client can be calculated. Every second it moves by `(server - client) / 3600`. Over the 5 minutes this was right to within 0.003 for both clients.
- Two players can therefore have completely different weather for a long time, depending on when they joined.
- After the server has reached the target, a client needs about `60 min * ln((target - start) / (target - 0.5))` until overcast 0.5: about 42 min from 0.1 to 0.9, and about 108 min from 0 to 0.6. **A**, calculated from the formula above, not watched that long.

![A client before and after a force on the server](weather-engine/client-lag.jpg)

Left: the server is at 0.90 after a natural change. Right: the same client, 5 s after `forceWeatherChange` on the server.

### `forceWeatherChange`

```sqf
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

## Rain and snow

Snow is rain with other parameters. The engine treats both the same.

| Fact | |
|---|---|
| No rain at overcast 0.48 and below, whatever `setRain` says | **M** |
| At exactly 0.5 it rains, but unsteadily (0.83 to 0.97 instead of 1) | **M** |
| From 0.52 it is steady (0.995) | **M** |
| `0 setRain 1` below 0.5 isn't lost: the rain starts by itself once overcast passes 0.5 | **M** |
| Going below 0.5 fades the rain out over about 15 s | **M** |
| Above 0.5 **the engine starts its own rain** after `0 setRain 0`: once after 30 s (up to 0.84), once after about 6 min (0.28) | **M** |
| `3600 setRain 0` doesn't stop rain, it only fades it out over the hour | **M** |
| A value set once drifts: rain 0.6 on the server was at 0.51 after about 4 min | **M** |
| Rain parameters are local to each client | **B** |
| `rainParams` on a dedicated server returned 17 values, not an empty array | **M** |
| `setRain` with parameters is ignored on a dedicated server | **B** |
| Going 0.7 -> 0.95 -> 0.7 in a mission with snow keeps the snow and its amount | **M**, singleplayer |

So rain has to be set again and again during a storm, also if the storm should be dry.

The content of the 17 values on the server was not checked. They are probably the defaults of the terrain (**A**), so the server still can't know what a mission has set on its clients.

## Fog

| Fact | |
|---|---|
| `setFog` and `setOvercast` changes run at the same time | **B** |
| When a `setFog` change ends, the engine picks a new random forecast | **B**, Zorn's note for 2.22 |
| `forceWeatherChange` ends a running fog change at its target | **M** |
| Setting the fog again in the same frame avoids that jump, see below | **M**, dedicated server |
| A fog change with a duration is limited to `1 - windStr` | **B**, with a value set through `setWindStr` |
| The limit does **not** apply if `windStr` comes from overcast: fog reached 0.6 at `windStr` 0.6 | **M** |
| Clients follow the fog of the server within seconds, not exactly | **M** |

```sqf
// on the server, all in one frame (isNil { ... } in a scheduled script)
private _fog = fogParams;
0 setOvercast 0.8;
forceWeatherChange;
0 setFog _fog;
_remainingTime setFog _target;
```

On the server the fog continued without a jump. Clients jumped a little, from 0.17 to 0.24, because their fog lags behind the server and a force brings it up to date.

## Wind, gusts, waves and lightning

| Fact | |
|---|---|
| `windStr` is always equal to overcast, `gusts` to 0.7 x `windStr`, without manual override | **M**, singleplayer |
| `60 setGusts 1` had no effect, with or without a force | **M**, singleplayer without manual override |
| `setWind` doesn't change `windStr` | **B** |
| `setWind` has no duration, so a smooth change has to be calculated | **B** |
| ACE writes the wind itself while its wind simulation runs. That is why wind was not measured on the server | **O** |
| `setWaves` and `setLightnings` change their values without "Manual Override" | **M** |
| `setLightnings` has no visible effect without "Manual Override" in the Eden intel settings | **B** |
| `setWaves` needs the override as well | **O** |

## Multiplayer

Dedicated server with two clients, all **M**. A hosted server was not tested.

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

A player who joins during a forced storm gets the right overcast, fog and rain, but a **clear sky**. This happened in both rounds. All **M**.

| Attempt | Result |
|---|---|
| Wait | Still clear after 18 s |
| `simulWeatherSync` on the clients | No effect |
| Force the **same** value again on the server | No effect |
| Force a **different** value on the server | Works, but every client has the stall |
| Local repair on the new client | **Works**, only this client has a stall (0.32 s) |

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

## The way back

- A force works in both directions, with the same cost. **M**
- Without a force, singleplayer needs at least 60 min. Clients of a dedicated server approach the old value more and more slowly, and without another force they practically don't reach it. **A**
- In singleplayer, snow and its amount survived a force up and down again, as long as overcast stayed above 0.5. **M**
- If the baseline is below 0.5, the rain ends by itself when overcast gets there. **M**

## Where the Biki is wrong or incomplete

| Biki | Our test in 2.22 |
|---|---|
| `setOvercast`: "Zero time means immediate change" | Takes 60 min in singleplayer without a force |
| `setOvercast`: the duration isn't respected | True in singleplayer. A dedicated server does respect it, only its clients don't |
| `setOvercast`: weather is "periodically synchronised with the server" | The client gets the value, but only moves towards it very slowly |
| `setOvercast`, notes from 2013: `skipTime` by a day gives instant clouds | The value changes, the clouds don't |
| `setRain`: rain isn't possible below 0.7. A note on the same page says 0.5 | 0.5 is right |
| `skipTime`: server only | It also works locally on a client, long enough to repair the clouds |
| `forceWeatherChange`: skips smooth transitions | Only for overcast and fog. Rain, waves and lightning continue |
| `setFog`, note: fog is limited to `1 - windStr` | Not if `windStr` comes from overcast |
| `rainParams`: empty array on a dedicated server | 17 values |

## Practical rules

**Do**

1. Change overcast on the server, with `0 setOvercast x; forceWeatherChange;`.
2. Split a large change into small steps. Choose as few as look good, because each one costs the same stall.
3. Set the fog again in the same frame as every force.
4. Set rain again regularly while overcast is 0.5 or higher.
5. Repair the clouds of every player who joins while a storm is active.
6. Keep overcast at 0.52 or higher if it should rain or snow.
7. Judge clouds with your eyes or a screenshot, not with `overcast`.

**Avoid**

1. A natural change on a dedicated server. The players see different weather.
2. `skipTime` by a day.
3. `forceWeatherChange` on clients, or forcing the same value twice.
4. Many tiny steps: 40 steps are 40 stalls.
5. Testing clouds on `VR` or with accelerated time.

## Not tested

- A hosted server (a player as the server).
- A real network, more than two clients, weaker PCs. The stall may well be longer there.
- Other terrains, other cloud quality settings, night.
- A client that stays connected for hours without a force.
- The snow mission with a way back on a dedicated server.
- Wind on a server with ACE.
- Other mods that change the weather.
