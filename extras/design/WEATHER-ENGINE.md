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
2. On a dedicated server, `setOvercast` run **on the server** changes the server in the given time. Its clients follow much more slowly and need up to an hour. After a 5 minute change from 0.1 to 0.9, the server was at 0.90 and the clients at 0.13, with a blue sky and no rain.
3. Running `setOvercast` **on the client as well** changes nothing, not even when repeated every 10 s.
4. `0 setOvercast x; forceWeatherChange;` on the server brings value and clouds to all connected clients at once. It costs one long frame of 0.3 to 0.5 s and is clearly visible. **STORM doesn't use it in normal play** (decided, see DESIGN.md).
5. Many short time skips on a client raise its overcast within about two minutes, without a long frame. Light and rain follow, but **no clouds** appear.
6. Rain and snow need overcast of 0.5 **on the client**. Above that, the engine also starts rain on its own.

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
// on the server, only together with a force, all in one frame (isNil { ... } in a scheduled script)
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

- Without a force, singleplayer needs at least 60 min. **M**
- Clients of a dedicated server need up to an hour as well. **A**, only the way up was watched.
- A force works in both directions, with the same cost. **M**
- In singleplayer, snow and its amount survived a force up and down again, as long as overcast stayed above 0.5. **M**
- If the baseline is below 0.5, the rain ends by itself when overcast gets there. **M**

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

## Practical rules

**Do**

1. Run `setOvercast` on the server. Running it on the clients as well is useless.
2. Expect clients to need up to an hour. Start early, or warn.
3. Check overcast on the **client** if something depends on it, for example whether it can rain there.
4. Set rain again regularly while overcast is 0.5 or higher.
5. Keep overcast at 0.52 or higher if it should rain or snow.
6. Judge clouds with your eyes or a screenshot, not with `overcast`.

**Avoid**

1. `forceWeatherChange` in normal play. At most behind a black screen, if somebody asks for it explicitly.
2. `skipTime` by a day.
3. Expecting that all players of a dedicated server see the same weather during a natural change.
4. Testing clouds on `VR` or with accelerated time.

**If a force is used behind a black screen**

1. Run it on the server, not on clients. Forcing the same value twice has no effect.
2. Set the fog again in the same frame.
3. Repair the clouds of every player who joins afterwards.

## Not tested

- A hosted server (a player as the server).
- What a client does after the first hour of a mission, and a natural change watched until the client arrives.
- Small time skips with snow, with fog, on the way back, in singleplayer, or on more than one client.
- A real network, more than two clients, weaker PCs. The stall may well be longer there.
- Other terrains, other cloud quality settings, night.
- The snow mission with a way back on a dedicated server.
- Wind on a server with ACE.
- Other mods that change the weather.
