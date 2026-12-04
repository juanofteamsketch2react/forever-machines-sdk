# Forever Games — mini games that invent themselves every week, forever (Godot)

## Context

Forever Machines works because of a small set of ideas, all visible in this SDK repo:

- **A species is one small code file on a shared kit.** Each machine is `FM.define({ title, blurb, thoughts, build(m) })`
  (`Sources/ForeverMachines/Resources/fm/machines/slow-tide.js`) built on `public/kit/kit.js`. The kit does the heavy
  lifting, so a whole machine is ~10 KB.
- **A seed turns one species into endless variations.** `m.range(a, b)` and `m.rng(salt)` are seeded (`kit.js:174-189`),
  so the same file born with another seed is a different machine.
- **A deterministic birth clock.** `public/catalog.js` computes "which machine is No. N" from `registry.json` + the date:
  one birth every Monday 06:00 Europe/Stockholm; a species debuts at its `debut` index, and every other week is a seeded
  variation of an older species (no repeats among the last 4), with a skin (curated or mutant) and a generated name
  ("Velvet Ratchet", "Loom for Insomniacs"). Bonus drops land between births as No. 015½.
- **Claude invents the species.** From No. 008 on, `registry.json` archetypes are `by: "claude"` with a `provocation`
  ("karaoke for houseplants", "an office printer having a bad day"), `born`, `thoughts`, `rev`, and `patches`.
- **Fetched by name, run natively.** The app ships the kit plus a few bundled machines; every other one is fetched live.

Forever Games applies the same five ideas to **one-thumb mini games** in Godot 4, with one twist: **each game is a
level**. No. 001 is Level 1, and every Monday a new level is added at the end of the road, forever. Decisions taken:
**new private repo**, **web first** (Godot web export), **games fetched at runtime** (one GDScript file each),
**Claude drafts each week, you approve by merging**, **clear a level to unlock the next**.

## Direction update: silly microgames + leaderboards

- **Microgames, not mini games.** Each game is a 4–8 second burst with a one-word command shouted on screen
  ("FLUSH!", "SNIFF!", "BURP!"), one verb, an instant win or lose. Crude, silly, cartoon gross-out humour (snot, farts,
  burps, pimples, toilets), drawn procedurally in big wobbly shapes. Genre, not copy: no names, characters, look or
  signature microgames from existing games (e.g. no nose-picking, which is that genre's most famous one).
- **A level = a stage of one microgame.** Level N plays its microgame 4 times in a row, faster each time (1.0× → 1.6×),
  with 2 lives; clear it to unlock N+1. Stars = lives kept. Variations later on the road come back faster and meaner.
- **Forever Mode (the competitive core).** Every unlocked microgame shuffled, endless, 4 lives, speeding up every 5
  games; score = microgames survived. A **Daily Gauntlet** uses a date seed, so everyone plays the same sequence:
  daily, weekly and all-time leaderboards. Each new level also gets a "fastest clear" board.
- **Leaderboard backend.** A small hosted DB with an insert-only RPC (rate-limited, validated) the Godot client calls
  over HTTPS. Players get a silly generated nickname ("Damp Kettle 42"), editable, filtered. **Anti-cheat for free:**
  the sim is fixed-step and seeded, so a submission carries seed + compact input log; a nightly GitHub Action
  replays the top entries in headless Godot and removes any that don't reproduce.
- **Sound:** the procedural synth gains fart, burp, squelch, boing, slap, honk voices (noise + pitched buzz).
- **Launch: 20 levels = 20 distinct microgames** (they're tiny, ~80–150 lines each), across tap, hold, drag and swipe.
  Then +1 microgame every week, forever, plus bonus drops as secret levels.

## Direction update 2: the player is a 3D 80s arcade

The web player is a place, not a menu: a night-time 80s arcade in the house style of the Forever Machines retreat
stills (`Examples/SleepDemo/SleepDemo/Retreat/*.webp`): stylized low-poly Blender models, warm practical light against
a cool dark room, haze, glossy reflections, portrait framing for phones.

- **Every level is a cabinet.** Cabinets stand in rows along a carpeted aisle (cosmic carpet, neon trim), in road
  order. Each wears its level's skin (side art colours, marquee with the level name) and its screen shows the
  microgame's attract mode live (a SubViewport running the bot). Cleared cabinets show stars on the marquee; locked ones
  are dark with an "OUT OF ORDER" card; the newest spot is a cabinet under a sheet: "ARRIVES MONDAY 2d 4h".
- **Moving around on a phone:** camera on rails. Swipe left/right glides down the aisle; tap a cabinet and the camera
  dollies into its screen, which becomes the fullscreen 2D microgame. Back out the same way.
- **Forever Mode** is a big glowing cabinet at the entrance; **the leaderboards** are a wall of CRT high-score screens
  (daily / week / all-time) above the token machine. Secret levels are cabinets hidden in a back room.
- **Built in Blender, baked, light at runtime.** `art/build_arcade.py` (bpy) models the room, cabinet, sheet-covered
  cabinet, token machine and props, bakes Cycles lighting into textures, and exports `.glb`. Godot adds only what
  must move: emissive screens and marquees, neon flicker, glow, fog. That keeps phones fast in the web export.

## Levels: the experience (original version, superseded where the updates above differ)

- **The Road.** The shell is a path of numbered levels (not a shelf): cleared ones show their stars, the next one glows,
  the end of the road is the *frontier* with a countdown to Monday's new level (`nextArrival()`). New players start at
  Level 1 and climb through the whole history; veterans wait at the frontier.
- **Every game has a goal, not just a score.** The contract becomes `GOAL` ("Fill 5 cups before the whistle") +
  `g.win()` / `g.lose()`. The kit turns time/accuracy into 1–3 stars; retry is instant (one tap, no menus).
- **Secret levels.** Bonus drops (FM's 015½) sit off the path and open when you clear the level before them.
- **A difficulty curve that can last forever.** A straight ramp would end in impossible levels, so difficulty is a
  pure function of the catalog: a species' *debut* level is a gentle teaching level; each later recurrence of the same
  species (a seeded variation) is a little harder (`k`-th appearance → higher difficulty, capped), so a mechanic is
  introduced, then deepened. `g.dial("Speed", easy, hard)` interpolates by this difficulty plus seed jitter. Since the
  catalog is deterministic, every player meets the same Level N.
- **No dead ends.** After a few fails on one level, the kit offers *Assist* (dials slide toward easy; the level counts
  as cleared with one star), so nobody is stuck forever behind one game.
- Progress, stars and best times live in `user://` (IndexedDB on the web).

## The shape of it

```
forever-games/                     (new private repo, created with gh api, attached with add_repo)
  project.godot                    Godot 4.x (latest stable, pinned), gl_compatibility renderer, single-threaded web export
  kit/
    forever_game.gd                class ForeverGame extends Node2D: the base every game extends
    kit.gd                         `g`, the only API a game sees (seed, dials, input, draw, sound, juice, score)
    sfx.gd                         procedural synth rendered to AudioStreamWAV (works in web "samples" mode)
    skins.gd                       port of themes.js: curated palettes + mutant(rand), same colour roles
    catalog.gd                     port of catalog.js: mulberry32, hash32, clock, build(), bonuses()
    names.gd                       the name generator (FM's ADJ list + game nouns: Gauntlet, Pinball, Kite, Relay …)
    validator.gd                   static checks on a game's source (shared by CI and the loader)
    loader.gd                      fetch → verify signature → validate → compile (GDScript.new().source_code; reload())
  kit/difficulty.gd                difficulty(N) from the catalog: debut = teaching level, k-th recurrence = harder, capped
  kit/progress.gd                  cleared levels, stars, best times, fail counts (for Assist)
  shell/
    main.tscn                      the Road: Level 1 … frontier (countdown to Monday), secret levels off the path
    level.tscn                     hosts one game in a SubViewport (logical 540×960, letterboxed in skin colours)
    card.tscn                      level card (Level N, name, goal, thought) → 3-2-1 → play → win/lose, stars, retry
  games/
    registry.json                  same schema as FM's (epoch, birth, genesis, archetypes, bonus)
    <id>.gd                        one file per species
  tools/
    validate.gd                    godot --headless -s tools/validate.gd games/x.gd
    playtest.gd                    headless bot playtests (below)
    contact_sheet.gd               screenshots of 6 seeds × 3 moments + a short GIF, for the PR
    BRIEF.md                       the constitution Claude follows when inventing a game
    provocations.md                the pool of provocations; you can add your own ("asked for by Juan")
  .github/workflows/
    ci.yml                         validate + playtest + registry-invariants on every PR
    deploy.yml                     on main: export web, sign every games/*.gd, publish to GitHub Pages
```

### A game file (the unit Claude writes each week)

```gdscript
extends ForeverGame
const TITLE = "Kettle"
const VERB = "hold"                    # tap | hold | drag | swipe — one verb per game
const GOAL = "Pour 5 cups. Let go at the whistle."
const BLURB = "Hold to heat. Let go at the whistle. Too early is tea, too late is steam."
const THOUGHTS = ["A watched pot keeps its own time.", "Every whistle is a deadline."]

var heat; var p := 0.0; var cups := 0
func _build(g):            heat = g.dial("Heat", 0.6, 1.4)        # easy→hard by the level's difficulty, + seed jitter
func _tick(g, dt):         if g.held: p += heat * dt  ...  cups += 1; if cups == 5: g.win()  ...  g.lose()
func _draw_game(g):        g.circle(Vector2(270, 600), 80 + p * 40, g.skin.accent)
func _autoplay(g):         return p < g.memo("target")             # attract mode + playtest's "skilled" bot
```

Rules the kit enforces: one verb (keyboard/gamepad mapped to it on desktop), a round of ≤ 90 s, drawn only with the
kit's primitives in the skin's colours (no imported assets), sound only through `g.sfx` (scale-locked to the variation's
key), win/lose only through the kit. The kit owns the level card (Level N, name, goal, thought), countdown, pause,
stars, retry, Assist, progress (`user://`), share line ("Level 17 · Velvet Kettle · ★★★ in 0:41 · forevergames…/#17"),
screen shake, flashes, particles, easing.

**Two kinds of randomness, like FM:** the variation seed (`g.dial`, `g.variant([...])`, `g.rng(salt)`) fixes *what this
game is*; a separate per-run rng (`g.chance`, `g.roll`) makes each round different.

### Catalog and clock (port, not reinvention)

`catalog.gd` is a line-for-line port of `catalog.js` `build()` / `bonuses()` with its own salt (`'forever-games:' + i`),
so No. N is a pure function of the registry and the date. One change: the clock runs in UTC (Monday 05:00 UTC) because
Godot has no IANA time zones; this keeps it deterministic in every export. `nextArrival()` comes from the same code.

**Registry invariants** (CI-enforced, the thing that makes "forever" safe): entries already born are never removed or
re-indexed; a new species' `debut` must be ≥ the number of machines born at merge time; `rev` = hash of the file, so a
`patches` entry with a fix busts caches. If no PR is merged before Monday, the clock simply births a seeded variation of
an older species: the schedule never misses.

### Loading fetched code safely

Godot has no script sandbox, so trust comes from three layers:
1. **Signature (the real boundary).** `deploy.yml` signs each published `games/*.gd` (RSA/SHA-256, private key in an
   Actions secret); the shell embeds the public key and checks with `Crypto.verify` before compiling. Only code you
   merged ever runs. Unsigned/dev loading exists only in debug builds.
2. **Validator (defence in depth + keeps games on the kit).** Tokenise (strip strings/comments), then: first line
   `extends ForeverGame`; no `class_name`, `@tool`, `load`/`preload`, `$`/`get_node`/`get_tree`/`get_parent`/`owner`;
   deny-list `OS`, `FileAccess`, `DirAccess`, `ResourceLoader`, `ProjectSettings`, `Engine`, `ClassDB`, `Expression`,
   `JavaScriptBridge`, `HTTP*`, `StreamPeer*`, `TCP*`, `UDP*`, `Thread`, `GDScript`, `set_script`, `Callable(`/`.call(`
   with strings; size ≤ 32 KB.
3. **Runtime watchdog.** The kit times `_tick`/`_draw_game`; a game that keeps blowing the frame budget or throws is
   stopped with a polite card, and the shelf moves on.

Fetched games are cached in `user://` by `rev`; three founding species are bundled so the Arcade works offline.

### The weekly birth pipeline

A **scheduled task** (fresh Claude Code session on the forever-games repo, e.g. Wednesday, giving you days to review):
1. Read `tools/BRIEF.md`; pick a provocation from `provocations.md` not used recently (yours first if you added one).
2. Invent one verb + one twist; write `games/<id>.gd` (≤ ~400 lines) and its registry entry (`by: "claude"`,
   `provocation`, `born`, `title`, `blurb`, `thoughts`, `theme`, `debut` = next index).
3. Iterate until green: `validate.gd`, then `playtest.gd`, which runs 8 seeds × 3 bots at a fixed timestep, headless:
   - no errors, no frame-budget breaches, round ends within 90 s;
   - **it is a real level:** `idle` always loses, `random` mostly loses, `_autoplay` wins (proves it is winnable, has a
     skill gradient, and that attract mode works);
   - **the whole curve is fair:** autoplay still wins at maximum difficulty on every seed, and the debut (teaching)
     difficulty is won by a deliberately sloppy bot (autoplay with jittered timing).
4. `contact_sheet.gd` renders screenshots + a GIF (xvfb, gl_compatibility); open a PR with them, the provocation, and the
   playtest numbers. CI deploys a playable preview to `previews/pr-N/` on Pages.
5. You play it, comment, merge. Claude can be re-run on the PR for fixes. Merged before Monday 05:00 UTC → it debuts.

Patches to older species follow FM's `patches: [{date, note}]` convention, through the same PR flow.

## Implementation phases

1. **Repo + kit + shell.** Create the private repo, Godot project, `kit/*`, `shell/*`, catalog/skins/names ports
   (reusing the algorithms in `Resources/fm/public/catalog.js` and `themes.js`), loader with validator; dev-mode loading
   from `games/` directly.
2. **Launch with 20 levels (genesis = 20).** 10 founding species, all original designs, covering all four verbs
   (tap ×3, hold ×2, drag ×3, swipe ×2). Debuts are spread along the road (levels 1, 2, 3, 5, 7, 9, 12, 14, 17, 19) and
   the other 10 levels are seeded variations, so a new mechanic arrives every 2–3 levels and each one returns once,
   harder (teach, then deepen). The first 3 are built by hand to settle the kit and set the quality bar. The other 7 are
   written with the same brief and bot playtests as the weekly pipeline, which also tests the pipeline before launch.
   After launch: +1 level every Monday, plus secret levels as bonus drops.
3. **Tooling:** `validate.gd`, `playtest.gd`, `contact_sheet.gd`, registry-invariant check; `ci.yml`.
4. **Deploy:** web export (single-threaded, no COOP/COEP needed, works on GitHub Pages), signing, `#N` deep links,
   `deploy.yml`, PR previews.
5. **The engine of forever:** `BRIEF.md`, `provocations.md`, the weekly scheduled task; first Claude-born species via a
   real PR.
6. Later: mobile exports from the same project, weekly leaderboards, and the Forever Machines tie-in (the web shell
   playing this week's machine through `@forevermachines/sdk` as the Arcade's ambience).

## Environment note

This container's proxy blocks GitHub release downloads (checked: 403), so getting a Godot binary here needs the network
allowlist widened for the Godot download host; I'll propose that when phase 1 starts. CI on GitHub Actions is unaffected.

## Verification

- `godot --headless -s tools/validate.gd games/*.gd` passes for founding games; a planted `OS.execute` / `load()` /
  `JavaScriptBridge` sample is rejected.
- `godot --headless -s tools/playtest.gd` → all founding species: idle loses, autoplay wins at every difficulty on 8 seeds.
- Difficulty: a test over a fixed registry checks debut levels are easiest and recurrences rise to the cap, never past it.
- Progress: clearing Level N unlocks N+1; failing 3× offers Assist; a bonus level opens after the level before it.
- Catalog parity: a test feeding a fixed registry + dates checks No. N, names, seeds, skins and `nextArrival` against
  expectations (including a bonus drop, and registry changes that must fail the invariant check).
- Loader: a correctly signed game loads; a byte-flipped file or wrong signature is refused.
- Web export opened in headless Chromium (Playwright): the Road loads, `#2` opens Level 2 (if unlocked), a tap/hold plays
  it to the win/lose card, no console errors; screenshot reviewed.
- End-to-end dry run of the weekly task producing a PR with contact sheet and playtest numbers.

## Direction update 3 (latest)

- **Home:** forevermachines.net/games (the web export is served from that path; `#N` deep links per level).
- **No accounts, ever.** Each player gets a random silly name ("Damp Kettle 42") and a random silly avatar, both
  seeded from an anonymous player id kept on the device: a procedural blob face with random hat, eyes, nose,
  moustache, colours. A re-roll button, no typing. Leaderboards show name + avatar.
- **All music and sound comes from the Forever Machines SDK.** On the web, the Godot page drives
  `@forevermachines/sdk` through the kit (games never touch JavaScript): each level's cabinet plays a machine as its
  music (drift on, wind down between games), and sound effects are `machine.note(...)` calls into a dedicated
  crude-foley machine (farts, burps, slaps, boings) authored for the collection. `kit/fg_sfx.gd` stays only as the
  silent/offline fallback for the headless playtest. Native exports later use the iOS/Android SDK through plugins.
- **Visual references to study:** Temperamento Studios' visual style, the lighting of the whenemma.com 3D world,
  Patchbay, and the Forever Machines retreat stills. Not yet looked at from here (those sites aren't reachable from
  this container's network).
