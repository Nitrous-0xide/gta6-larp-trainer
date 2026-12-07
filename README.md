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

## Freeze on “Enter nearest vehicle” — fixed

`Vehicle → Enter nearest vehicle` used to call `SET_PED_INTO_VEHICLE` on a vehicle up to 80 m
away. If that vehicle was still streaming, the title stopped producing frames (20:36 run:
no frame for 60 s, 108 threads, zero GPU lists). It now issues `TASK_ENTER_VEHICLE`, so the
ped walks to the vehicle and the game handles entry; it no longer warps into an unready
entity.

`Spawn → Spawn vehicle: copy nearest non-mission vehicle` also no longer copies the car
the player is sitting in. The 21:18 run had a duplicate of Jason's personal Carbonizzare
(the log showed “2 entities of model carbonizzare, was 1”) and stalled shortly after; the
action now skips the player's current vehicle and mission vehicles.

## Pedestrian-death crash — fixed in the core

The 20:08 crash had the player at full health in a Tailgater S; it was the title's
pedestrian death path, not a menu feature. The root cause was a **null global lookup
table** at RVA `0x99A2F70`. The death code dereferences it at two sites:

- `0x108B418` — `movzx edx, word [rax+0x220]`, `rax = 0`
- `0x2D7F777` — `mov esi, [r12+rax*4+0x228]`, `r12 = 0`

Guarding one function just moved the crash to the other site. The core now:

- installs a zeroed lookup table at `0x99A2F70` when the pointer is null, so every lookup
  reads as “not found” instead of faulting;
- keeps a MinHook null guard on the first lookup as a second line of defence.

Verified in game on 2026-12-07: `Kill nearby pedestrians` killed 13 ambient peds and the
game kept running. `World → Protect nearby peds (anti-crash)` is still there as an
optional extra, but it is no longer needed for normal play.

Every menu activation is logged as `trainer: feature <id>` before it runs, so any future
crash log names the feature even after the 60-key keyboard log stops.

## Skipping the prologue / checkpoints

GTA VI 1.0.2.1 has **no native or flag to skip the prologue or an entire mission**. The
only forward skip the game offers is **Skip Checkpoint**, and only on the mission-failure
screen. The trainer now gives you that screen on demand:

- `Player → Story → Fail mission (then choose Skip Checkpoint)`

It switches off every invincibility/health-hold toggle first, kills the player, and shows
the fail screen. Choose **Skip Checkpoint** there. Repeat per prologue section. This is
faster than replaying the section, but it is not a one-click whole-prologue skip — the
game doesn’t expose one.

## Shirtless / upper-body clothing

`Player → Appearance → Shirtless (remove upper-body clothing)` is a toggle. It uses the
title's persistent-character outfit native:

- **Jason** gets his own `Gone Fishing 02` outfit (`0x88E30CA0`), which is the game's
  shirtless look with cargo cutoffs.
- **Lucia** gets the `Nudist` outfit (`0xE251A9C6`), because this build has no
  upper-body-only female outfit; that one undresses her fully (anatomy stays covered).
- Toggling off restores the outfit that was worn before.

The outfit native is a guide name, so the action is experimental. Story/mission scripts
can re-dress the player after it runs; use it in free roam. The outfit IDs come from the
game's own outfit data in Save Garage.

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
