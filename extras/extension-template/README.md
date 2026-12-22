# Template: your own storms for STORM Framework

This folder is a small, complete Arma 3 mod. It brings one storm of its own, the "Red dust storm". Copy it, give it your name, change the values, and you have your own storm mod. You don't need to know any scripting.

**You only want an own storm in one mission?** Then you don't need a mod. Copy [`extras/examples/description.ext`](https://github.com/CVO-Org/STORM-Framework/blob/main/extras/examples/description.ext) into your mission instead. A mod is better if you want to use a storm in many missions, let Zeus start it on any server, or make own particles, because particles don't work from a mission.

## What you need
- Arma 3, and these mods from the Steam Workshop: [CBA_A3](https://steamcommunity.com/sharedfiles/filedetails/?id=450814997), [ACE3](https://steamcommunity.com/sharedfiles/filedetails/?id=463939057) and [STORM Framework (DEV)](https://steamcommunity.com/sharedfiles/filedetails/?id=3820802190). It has to be **newer than 0.6.0-beta.1**, because some names have changed since then.
- [HEMTT](https://hemtt.dev), the program that builds the mod. Press the Windows key, type `powershell`, press Enter, and run:

  ```powershell
  winget install BrettMayson.HEMTT
  ```
- A text editor that can search in a whole folder. [Visual Studio Code](https://code.visualstudio.com/) is free.

## Step 1: Copy the folder
1. On the [page of STORM Framework](https://github.com/CVO-Org/STORM-Framework), click **Code**, then **Download ZIP**, and unpack it.
2. Copy the folder `extras\extension-template` to a place of your own, for example `Documents\my-storms`. You don't need the rest.

## Step 2: Give it your name
Two mods with the same names break each other, so do this before anything else.

1. Open your folder in Visual Studio Code: **File > Open Folder**.
2. Open **Edit > Replace in Files** and turn on **Match Case** (the button `Aa`).
3. Replace these four texts everywhere. Do the first two exactly as written: only small letters and numbers, no spaces, and start with a letter.

| Search | Replace with | Example |
|---|---|---|
| `mytag` | Your tag: you, your unit or your team | `wolf` |
| `mystorms` | Short name of your mod | `wolfstorms` |
| `My Storms` | Name that people see | `Wolf Storms` |
| `Your Name` | You | `Wolf` |

This also changes the file `$PBOPREFIX$`. That is right: it has to fit to the other files.

## Step 3: Check it
Double-click `check.bat`. It looks for mistakes, for example a missing `;`, and names the file and the line. Do this after every change. It is much faster than starting the game.

## Step 4: See it in the game
1. Double-click `launch.bat`. It builds the mod and starts Arma 3 with the test mission open in the editor.
2. Click **Play Scenario** at the bottom right.
3. Use the mouse wheel and choose **Red dust storm**. After 30 seconds it is there.
4. **Stop the storm** brings back the weather from before.

Your storms are also in the lists of the STORM modules, for Zeus and in the Eden editor.

After a change in a config file, close the game and start `launch.bat` again.

## Step 5: Make it your storm
Open `addons\storms\CfgStorm_Presets.hpp`. A storm is a list of parts, called effect presets. Every part is one file in the folder `effects`, with an explanation next to each value:

| File in `addons\storms` | What it changes |
|---|---|
| `effects\weather.hpp` | Clouds, rain, wind, temperature |
| `effects\fog.hpp` | How far you can see |
| `effects\particle.hpp` | How much dust or snow there is |
| `CfgCloudlets.hpp` | What a dust particle looks like |
| `effects\sound.hpp` | When and where a sound plays |
| `CfgSounds.hpp` | The sound files |
| `effects\post.hpp` | Colours, film grain and blur |
| `effects\ai_skill.hpp` | How much worse the AI sees and shoots |
| `effects\lightning.hpp` | Lightning strikes near the players |
| `effects\blink.hpp` | Blinking without eye protection |

Good to know:
- **Start small.** Change one value, check, look at it in the game, then change the next one.
- **You can leave out values.** Then the value of the base class counts, the one after the `:`.
- **You can use the parts of STORM.** They are in the files `CfgStorm*.hpp` in the [addons of STORM](https://github.com/CVO-Org/STORM-Framework/tree/main/addons), for example `storm_fx_particle_Snow`. The Config Viewer of the game shows them too, under `CfgStorm_EffectPresets`.
- **Intensity:** all values are those of the full storm. At half intensity, the storm is half way between the normal weather and your values.

### Add a second storm
1. In `CfgStorm_Presets.hpp`, copy `mytag_storm_RedDust` with everything between its `{` and `};`, and give the copy a new name.
2. Do the same with the presets in `effects` that should be different, and put their new names into the lists of your new storm.
3. Add a line for the storm in `.hemtt\missions\test.Altis\initPlayerLocal.sqf`, so that you can start it in the test mission.

### Add your own sound
1. Save it as `.ogg` with one channel (mono), for example with [Audacity](https://www.audacityteam.org/), in `addons\storms\data`.
2. Copy the class in `CfgSounds.hpp`, give it a new name and change the file name in it.
3. Add the new name to `sounds[]` in `effects\sound.hpp`.

Only use sounds that you are allowed to publish. `gust_1.ogg` of this template is computer-made noise, you can use it freely.

### Use an effect that is not in this template
STORM gets new effects from time to time. All work the same way:
1. Look for the addon of the effect in the [addons of STORM](https://github.com/CVO-Org/STORM-Framework/tree/main/addons). Its file `CfgStorm.hpp` shows the name of the effect, the base class and all values.
2. In `config.cpp`, add the addon to `requiredAddons[]`, for example `"storm_sfx_lightning"`.
3. Make a new file in `effects`, like the others, and add an `#include` line for it in `config.cpp`.
4. Add a class with the name of the effect to your storm in `CfgStorm_Presets.hpp`.

## Step 6: Start the storm in a mission
With the modules of STORM in Zeus or in the Eden editor, or with a script:

```sqf
["mytag_storm_RedDust", 600, 0.8] call storm_core_fnc_request;  // storm, seconds until it is there, intensity 0 to 1
[600] call storm_core_fnc_stop;                                 // end it within 10 minutes
```

The server and all players need your mod, STORM Framework, CBA and ACE.

## Step 7: Publish it
1. In `.hemtt\project.toml`, raise the version for every release.
2. Double-click `release.bat`. The finished mod is then in `.hemttout\release`, and as a zip file in `releases`.
3. Install **Arma 3 Tools** in Steam (Library > Tools), start **Publisher**, and choose the folder `.hemttout\release`.
4. On the Workshop page, add CBA_A3, ACE3 and STORM Framework as **required items**.

## When something doesn't work

| Problem | What to do |
|---|---|
| `HEMTT was not found` | Install it as shown at the top, then open the `.bat` file again |
| `check.bat` shows an error | Look at the line it names, and the line above it. Often a `;`, a `}` or a `"` is missing |
| `launch.bat` can't find a mod | Subscribe to CBA_A3, ACE3 and STORM Framework, and wait until Steam has downloaded them |
| The game says that an addon needs `storm_...` | STORM isn't loaded, or it is older than the template needs |
| The storm doesn't start, or a part is missing | Open the newest `.rpt` file in `%localappdata%\Arma 3` and search for `storm`. STORM writes there what it didn't find. Most times a name is written differently in two files |
| The game gets slow | Raise `interval` in `effects\particle.hpp` |
| Rain or snow comes late | The clouds of the game change slowly. Start the test mission with more clouds, or give the storm more time |

More help: how STORM works is in the [design document](https://github.com/CVO-Org/STORM-Framework/blob/main/extras/design/DESIGN.md), and you can ask on the [Discord of CVO](https://discord.gg/ag4v6kxYAa).
