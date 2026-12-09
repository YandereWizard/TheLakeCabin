# THE LAKE CABIN

Atmospheric psychological horror. Fully 2D, first-person point-and-click. A prepper cabin on Black Spruce Lake, Minnesota. The radio still works.

**Engine:** Godot **4.3** · **GDScript** · no 3D  
**Vertical slice:** living room + kitchen, cooking minigame, radio tuner, Day 1–2 broadcasts, save/load.

Design lives in [`docs/`](docs/). Art bible: [`docs/art/STYLE_BIBLE.md`](docs/art/STYLE_BIBLE.md). Playtest script: [`PLAYTEST.md`](PLAYTEST.md).

---

## Run

1. Install [Godot 4.3](https://godotengine.org/download/archive/4.3-stable/) (standard build, not .NET).
2. Open this folder as a project, or from a terminal:

```bash
godot --path . 
```

The main scene is the title screen: **New Game**, **Continue**, **Quit**.

### Controls

| Input | Action |
| --- | --- |
| Move mouse to the left/right **edge** | Pan the room |
| Left click | Hotspots, UI |
| Right click / Esc in a close-up | Step back |
| Esc in the cabin | Pause (save / load / menu) |
| F5 / F9 | Quick save / quick load |

Click the **kitchen arch** (left in the living room) to change rooms. Click the **radio** on the side table. Click the **stove** (or skillet) in the kitchen to cook. **Go to bed** (button, or the armchair when it's late) advances the day.

### Cooking

Drag ingredients from the strip onto the **front-left burner** (skillet) or **front-right** (pot). Set heat. Watch color: pale → golden → gone. **Plate up** when cooked.

Recipes: eggs & bacon, beans & potatoes, fried walleye, coffee.

### Radio

Drag the **needle** (or scroll on the dial). Static between stations. 92.3 The Pine should come in clear. Leave the close-up — it keeps talking, muffled.

VO is placeholder tones until files drop in at:

```
audio/broadcasts/<broadcast_id>/<line_id>.ogg
```

Scripts and voice notes: `data/broadcasts/` and `docs/FIRST_7_DAYS.md`.

### Audio

Ambience is data-driven (`data/ambience/*.json`): cabin tone, wood-stove crackle (panned toward the stove), window wind, day lake/birds, night insects, sparse late-night rattles. Cooking layers follow heat and food, and fall off when you leave the close-up. All new beds are in-repo CC0 Ogg files — see `audio/CREDITS.md`. Title screen and Pause have **Settings** volume sliders per bus.

---

## Headless smoke test

Requires Godot 4.3 on `PATH` (or set `GODOT`).

```bash
bash tools/run_smoke.sh
# or
godot --headless --path . res://tests/SmokeTest.tscn
```

Expected: `SMOKE PASS`, exit code 0. The script: starts a new game, pans, goes to the kitchen, cooks eggs & bacon, tunes the radio, sleeps to Day 2, save/load, plus audio bus/ambience/cooking/settings checks.

Screenshots (when the renderer can write frames) land in `screenshots/`.

---

## Drop-in art

Final paintings are already wired (WebP):

| Path | Size |
| --- | --- |
| `art/rooms/<room>_{day,night,late}.webp` | 2781×1152 |
| `art/closeups/radio_closeup.webp`, `cooking_closeup.webp` | 1920×1080 |
| `art/closeups/radio_needle.png` | 14×118 |
| `art/sprites/*.png` | inventory / ingredients |
| `art/hotspots/<image>.json` | `{name:[x,y,w,h]}` in **source pixels** |

Replace a file, keep the name. Hotspot JSON is scaled to the displayed texture; no code change if composition stays the same.

Known art caveats (also in `docs/art/ART_MANIFEST.md`): panoramas were upscaled from 1280px and are slightly soft; late variants have procedural boards and little clutter; kitchen night has no painted stove glow (the slice adds a cheap pulsing overlay).

---

## Project map

```
docs/           GDD, layout, 7-day radio, systems, architecture, roadmap, cuts, decisions
scenes/         Main menu, game director, room view, close-ups, HUD
scripts/        Autoloads + gameplay
data/           rooms, items, recipes, stations, speakers, broadcasts, ambience
art/            paintings, sprites, hotspot JSON
audio/          CC0 synthesized beds + cooking; optional per-line VO (`CREDITS.md`)
tests/          headless smoke
```

Save file: `user://save.json` (one slot). Volume: `user://settings.json`.
