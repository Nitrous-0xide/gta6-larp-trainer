# GTA VI larp trainer

A Linux/Proton build of **ScriptHook VI** and a mod-menu trainer for **GTA VI story
mode** (Xbox Series build `1.0.2.1`, running under the **larp** VIctory fork). It adds a
one-click **CHEATS** page and replaces the unsafe direct-coordinate teleport with the
game's streamed teleport.

Story mode / offline only. The host's online guard still applies.

## Features

**F4** opens the menu.

- `Player` — health, armour/vitals, invincibility, wanted level, abilities, movement,
  **Play as Mandy / Vicky** (spawns the cutscene ped and hands the player over to it)
- `Cheats` — one-click unlock, weapons, ammo, health, cash, damage-proof, wanted
- `Weapons` — 46 listed weapons, ammo types, collections, infinite clip
- `Vehicle` — repair, handling, lights, doors, personal vehicle
- `Spawn` — story characters, peds, vehicles, objects, model lists
- `Teleport` — engine-streamed waypoint/step/slot/X-Y-Z teleports
- `Time`, `Weather`, `World`, `Misc` — clock, weather, density, nearby actions, free camera
  - `World → Protect nearby peds (anti-crash)` — workaround for the pedestrian-death fault

### CHEATS page

| Item | What it does |
|---|---|
| `UNLOCK EVERYTHING` | 46 weapons, full ammo, max health, carried cash, clear wanted |
| Unlock all weapons | requests every listed weapon through the pinned script task |
| Fill all ammo / Infinite ammo | refills every ammo type / no reload |
| Max health (200) | raises the ped maximum and heals |
| Max health + vitals | also restores every `VI_*_PED_VITAL` the ped has |
| Invincible / Damage-proof | `SET_ENTITY_INVINCIBLE` / all proof bits |
| Carried cash | `+$10k`, `+$50k`, custom (capped to the u16 field) |
| Clear wanted level | clears the wanted level |

**Cash is carried cash, not the story wallet.** The 1.0.2.1 native table exposes
`SET_PED_MONEY` only; it writes a 16-bit carried-cash/loot component. There is no
story-wallet native in this build, so the buttons are labelled honestly.

**Armour is one of the six `VI_*_PED_VITAL` pools and is often `-1` in free roam.** If
all six read `-1`, use Invincible or Damage-proof instead.

## Controls

| Key | Action |
|---|---|
| F4 | open / close |
| ↑ ↓ / Numpad 8 2 | move |
| ← → / Numpad 4 6 | change value |
| Enter / Numpad 5 | select |
| Backspace / Numpad 0 | back |

## Install

Build output:

```
dist/shvi_core.dll
dist/trainer.asi
```

Copy them into the larp package:

```
LARP=~/Downloads/larplinux/Larp ./deploy.sh
```

The installed layout is:

```
<Larp>/mods/shvi_core.dll
<Larp>/mods/plugins/trainer.asi
<Larp>/mods/natives/1794606036.json
```

`shvi_core.dll` starts itself from `DllMain` because larp only calls `LoadLibraryW` on
mods. It waits for larp to map `game_scarlett_master.exe`, then loads the plugin and
installs the tick, keyboard hook and D3D12/DXGI overlay. The log is
`<Larp>/mods/shvi.log`.

## Build

Requires `clang++`, `clang` and a MinGW-w64 sysroot (the `x86_64-w64-mingw32` target):

```sh
make -j$(nproc)
```

The Makefile uses the vendored ScriptHook VI core, MinHook and Dear ImGui minimal
source sets. No game files are needed and none are included.

## Pedestrian-death crash (larp/title bug)

The 20:08 crash on 2026-12-07 had the player at full health in a Tailgater S, not using a
teleport or a model change; it faulted at the same `0x108B418` (“read 0x220”) address as
the earlier `Kill nearby pedestrians` crashes. This build crashes in the title's
pedestrian death/ragdoll cleanup whenever **any** pedestrian dies — including one hit by
a car during normal driving.

Workaround: `World → Protect nearby peds (anti-crash)` (experimental). It holds every ped
within 80 m invincible, so they cannot enter the death path. Switch it off for a mission
that requires a particular ped to die. It cannot protect against a death caused by the
game's own mission script, and it won't help if the fault is in ragdoll rather than death.

Every menu activation is now logged as `trainer: feature <id>` before it runs, so the
last line in `shvi.log` before a crash names the feature even after the 60-key keyboard
log stops.

## Skipping the prologue / checkpoints

GTA VI 1.0.2.1 has **no native or flag to skip the prologue or an entire mission**. The
only forward skip the game offers is **Skip Checkpoint**, and only on the mission-failure
screen. The trainer now gives you that screen on demand:

- `Player → Story → Fail mission (then choose Skip Checkpoint)`

It switches off every invincibility/health-hold toggle first, kills the player, and shows
the fail screen. Choose **Skip Checkpoint** there. Repeat per prologue section. This is
faster than replaying the section, but it is not a one-click whole-prologue skip — the
game doesn’t expose one.

## Play as Mandy / Vicky

`Player → Appearance → Play as Mandy (cs_mandy)` and `Play as Vicky (cs_vicki)` now work.
They spawn the requested cutscene ped next to the player and call the title's own
player-becomes function, then the camera/control follow the new ped. This is the
mechanism MandyMenu uses; the old `SET_PLAYER_MODEL` call only queued a change for the
next ped creation and did nothing at runtime.

## Crash fixes

Two separate crashes were found in the 2026-12-07 logs:

1. **Direct teleport.** The upstream trainer moved the player with direct
   `SET_ENTITY_COORDS` calls. Two calls in free roam were followed by an access violation
   inside the title. This build routes every player/vehicle teleport through
   `START_PLAYER_TELEPORT` with the verified `(1,1,1,0,0,1)` flags, adds a 500 ms
   re-entry guard, and marks no-clip **Blocked** by default.
2. **Killing pedestrians.** `World → Kill nearby pedestrians` called
   `SET_ENTITY_HEALTH` on every ped in range. In the intro scene those are mission
   characters, and selecting it crashed the title at once. Skipping mission entities was
   not enough: a later run killed 2 ambient peds, skipped 70 mission/player peds, and the
   title still crashed five seconds later. `SET_ENTITY_HEALTH` on another ped is the
   unstable call in this build, so the action is now **Blocked** with that reason. Use a
   weapon or `Explosion ahead` instead.
   The other nearby actions (stop/delete/explode/launch) skip mission entities and
   players, and log how many they skipped.

## Changes from upstream ScriptHook VI

- `src/larp_entry.cpp`: a `DllMain` that starts `shvi_core_start()` for larp.
- MinGW portability: wide `ifstream` paths use `.c_str()`, `<share.h>` is included for
  `_wfsopen`, and `json.h` stores object members through `unique_ptr` (libstdc++ cannot
  instantiate `pair<string, Value>` inside `Value`).
- `samples/trainer/trainer.hpp`: the `CHEATS` category and actions, checked gates for the
  weapon/ammo path, teleport hardening, no-clip blocked.
- Cross-build Makefile and deploy script.

## Credits

- [ScriptHook VI](https://github.com/modpapi/scripthook-vi) by modpapi and contributors
  (GPL-3.0-or-later), upstream commit `ef2041e`.
- [MinHook](https://github.com/TsudaKageyu/minhook) (MIT).
- [Dear ImGui](https://github.com/ocornut/imgui) (MIT).
- larp / VIctory community builds.

No proprietary game files are included. Rockstar Games and Take-Two Interactive do not
endorse this project.
