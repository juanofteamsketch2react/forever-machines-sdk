# Forever Games (work in progress)

Silly microgames that invent themselves: a new one is born every Monday, forever, and each one is a level.
Godot 4 project, web first, played inside a 3D 80s arcade. No accounts: every player gets a random silly name and
avatar. All music and sound comes from the Forever Machines SDK. Full design: [docs/PLAN.md](docs/PLAN.md).

This folder is parked here until the project gets its own repository.

## State

- `kit/`: written, not yet run in Godot. Seeded RNG (bit-for-bit with Forever Machines' catalog.js), skins ported from
  themes.js, variation names and nicknames, the weekly catalog clock with difficulty and speed, the source validator,
  the microgame runner `FGKit` (fixed 60 Hz step, bots, input log for replays, drawing helpers, fuse and command
  overlay), player progress. `fg_sfx.gd` is a stand-in synth, to be replaced by the Forever Machines SDK.
- `games/`: 20 launch microgames (6 tap, 5 hold, 5 drag, 4 swipe) plus `registry.json` (the launch order).
- To do: Forever Machines audio, avatars, loader and signatures, leaderboard client and Supabase schema, the 3D arcade
  (Blender build script, then the Godot scene), playtest and replay tools, CI and deploy, the weekly brief.
- Nothing has been run in Godot yet (this container couldn't download it), so expect a first round of fixes.
