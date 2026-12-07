# Third-party code

This repository is a Linux/Proton (larp) build of **ScriptHook VI** plus a modified copy
of its sample trainer.

- **ScriptHook VI** — GPL-3.0-or-later, upstream commit `ef2041e`
  (`https://github.com/modpapi/scripthook-vi`). The vendored files under `vendor/shvi/`
  are that project's core, SDK and trainer, with the changes listed in `README.md`.
- **MandyMenu** — GPL-3.0-or-later (`https://github.com/tsuremen2/MandyMenu`). The
  `PLAYER_BECOMES` / `PLAYER_INFO` RVAs and the spawn-then-take-over sequence for
  Mandy/Vicky come from its `crates/victory-hle/src/modules/spawn.rs`.
- **MinHook** — MIT, v1.3.4 (`vendor/minhook/`).
- **Dear ImGui** — MIT, v1.93.0 (`vendor/imgui/`).

The GPL-3.0 text is in `LICENSE`. MinHook and ImGui keep their own license files in
their folders. No game files are included; this project only contains source code.
