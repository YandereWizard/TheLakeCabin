# Systems and assets — The Lake Cabin

Everything the game *is*, and every file it still needs. Status: **slice** = in this PR. **1.0** = required to ship. **stretch** = after.

---

## 1. Gameplay systems

| System | Status | Notes |
| --- | --- | --- |
| Room / viewpoint manager | **slice** | Load art + hotspots, lighting pass |
| Panoramic pan | **slice** | Edge-zone + follow, smoothed, clamped |
| Interaction / hotspots | **slice** | Data-driven JSON rects |
| Room fade transition | **slice** | Preserves `GameState` |
| Day / time slots | **slice** | 4 slots, sleep |
| Broadcast manager | **slice** | Day+slot+station scripts |
| Radio close-up + tuner | **slice** | Static, lock-on, muffled persist |
| Inventory (8) | **slice** | |
| Resources hunger/warmth/morale | **slice** | |
| Hidden variables | **slice (silent)** | Move on actions; no HUD; endings later |
| Cooking minigame | **slice** | Only minigame |
| Story flags | **slice** | |
| Save / load JSON | **slice** | `user://save.json` |
| Audio manager | **slice** | Buses, cooking layers, settings |
| Ambience manager | **slice** | Room+slot JSON, crossfade, spatial stove/window |
| Main menu + pause | **slice** | |
| Journal | stub examine in slice | Full pages M2 |
| Weather flag | stub string in slice | Drives copy/warmth M2 |
| Examine database | **slice** | `data/examines.json` |
| TV | cut from slice | M3, reuse broadcasts |
| Visitors / porch talk | cut | M4 |
| Ending resolver | data only | M5 |
| Optional slot activities (fish, wood, walk) | cut as toys | M3 text actions |
| Steam Cloud / achievements | 1.0 | |
| Options / accessibility | **slice** (volumes) | Settings sliders; fullscreen later |

---

## 2. Minigames

| Minigame | Role | Status |
| --- | --- | --- |
| Cooking | **core** | Slice. Drag, heat, doneness, plate. 4 recipes |
| Radio tuning | **core toy** (not a “minigame” in the ten-list) | Slice. Stays forever |
| Fishing | optional | **cut** as minigame → slot action later |
| Chop wood | optional | **cut** as minigame |
| Generator repair | optional | **cut** |
| Lockpick / board-up | optional | **cut** as minigame |
| Radio repair puzzle | optional | **cut** / merged into tuning |
| First aid | optional | **cut** |
| Hunting | optional | **cut** |
| Driving escape | optional | **cut** |
| Visitor interrogation | optional | **cut** from 1.0 |

See `SCOPE_CUTS.md`.

### Cooking recipes (locked)

| ID | Station | Ingredients | Ideal heat | Notes |
| --- | --- | --- | --- | --- |
| `eggs_and_bacon` | skillet | eggs, bacon | medium | Day-1 default |
| `beans_and_potatoes` | pot | beans, potato | low-medium | Slow, hard to burn if patient |
| `fried_walleye` | skillet | walleye | medium | High morale |
| `coffee` | pot | coffee_grounds | low | Water implicit; high heat scorches |

---

## 3. Art assets

Paths are final. Placeholders in repo are the right size and hotspot layout.

### Rooms (2781×1152 WebP)

| File | Pass | Slice |
| --- | --- | --- |
| `art/rooms/living_room_day.webp` | day | yes |
| `art/rooms/living_room_night.webp` | night | yes |
| `art/rooms/living_room_late.webp` | late-game (Day 8+) | yes |
| `art/rooms/kitchen_day.webp` | day | yes |
| `art/rooms/kitchen_night.webp` | night | yes (+ engine stove glow) |
| `art/rooms/kitchen_late.webp` | late | yes |
| `art/rooms/bedroom_day.png` / `_night.png` | | 1.0 |
| `art/rooms/workshop_day.png` / `_night.png` | | 1.0 |
| `art/rooms/porch_day.png` / `_night.png` | | 1.0 |
| `art/rooms/yard_day.png` / `_night.png` | | 1.0 |
| `art/rooms/dock_day.png` / `_night.png` | | 1.0 |
| `art/rooms/woods_day.png` / `_night.png` | | 1.0 |

### Close-ups (1280×720 unless noted)

| File | Slice |
| --- | --- |
| `art/closeups/radio_closeup.webp` | yes |
| `art/closeups/radio_needle.png` | yes (14×118, slides on `needle_track`) |
| `art/closeups/cooking_closeup.webp` | yes |
| `art/closeups/journal_page.png` | 1.0 |
| `art/closeups/window_lake.png` | stretch |

### Hotspot JSON

| File | Slice |
| --- | --- |
| `art/hotspots/living_room_{day,night,late}.json` | yes |
| `art/hotspots/kitchen_{day,night,late}.json` | yes |
| `art/hotspots/radio_closeup.json` | yes (`needle_track`) |
| `art/hotspots/cooking_closeup.json` | yes |
| `art/hotspots/<room>.json` | with each room |

Format: `{ "name": [x, y, w, h] }` in image pixels.

### Items (64×64 or 128×128 icons)

`art/items/<id>.png` for: `eggs`, `bacon`, `beans`, `potato`, `walleye`, `coffee_grounds`, `matches`, `wood`, `canned_soup`, `meal_eggs_bacon`, `meal_beans`, `meal_walleye`, `meal_coffee`, plus burnt variants optional.

### UI / cursors

`art/ui/meter_fill.png` (optional; HUD can be ColorRects).  
`art/cursors/arrow.png`, `hand.png`, `grab.png`.  
`icon.svg` app icon.

### Hands (stretch)

`art/closeups/hand_knob.png`, `hand_spatula.png`.

**Painter notes:** same architecture across lighting; see `CABIN_LAYOUT.md`. Do not bake HUD. Leave 16px around hotspot boxes.

---

## 4. Audio assets

### Radio VO (drop-in later)

`audio/broadcasts/<broadcast_id>/<line_id>.ogg`

- One file per line in the JSON (`id` field).
- Speaker and performance notes are in the JSON (`voice_note`).
- If missing: manager plays wav sibling, then a pitched placeholder tone.

Slice generates short wav stand-ins under the same tree so the pipeline is proven.

### SFX

| File | Use |
| --- | --- |
| `audio/sfx/static_loop.wav` | Off-station |
| `audio/sfx/radio_click.wav` | Power / detent |
| `audio/sfx/ui_click.wav` | UI |
| `audio/sfx/ui_hover.wav` | Hotspot hover |
| `audio/sfx/fade_soft.wav` | Room fade |
| `audio/sfx/sleep.wav` | Day advance |
| `audio/sfx/fridge.wav` | Toggle |
| `audio/sfx/cooking/sizzle.ogg` | Occupied skillet, scaled by heat |
| `audio/sfx/cooking/sizzle_burn.ogg` | Burnt skillet |
| `audio/sfx/cooking/crackle_pops.ogg` | High-heat crackle layer |
| `audio/sfx/cooking/smoke_hiss.ogg` | Burning / smoke |
| `audio/sfx/cooking/pot_simmer.ogg` | Low pot |
| `audio/sfx/cooking/pot_boil.ogg` | Rolling boil |
| `audio/sfx/cooking/knob_click.ogg` | Burner detent |
| `audio/sfx/cooking/gas_whoosh.ogg` | Ignite |
| `audio/sfx/cooking/drop_egg.ogg` | Eggs onto pan |
| `audio/sfx/cooking/drop_bacon.ogg` | Bacon slap |
| `audio/sfx/cooking/drop_plop.ogg` | Other ingredients |
| `audio/sfx/cooking/plate_clink.ogg` | Plate up |

### Ambient (synthesized CC0 oggs)

| File | Use |
| --- | --- |
| `audio/ambient/loops/cabin_tone.ogg` | Quiet cabin hum |
| `audio/ambient/loops/stove_crackle.ogg` | Living-room wood stove, spatially panned |
| `audio/ambient/loops/wind_day.ogg` / `wind_night.ogg` | Window wind (night louder) |
| `audio/ambient/loops/lake_lapping.ogg` | Day lake |
| `audio/ambient/loops/night_insects.ogg` | Crickets / frogs |
| `audio/ambient/oneshots/*.ogg` | Creaks, birds, loons, rattles, sparse unsettling |

Provenance: `audio/CREDITS.md`. Maps: `data/ambience/*.json`.

### Music

Diegetic beds described in broadcast scripts as subtitle `[instrumental: …]` until licensed/composed. Do not temp-in copyrighted country hits. Music bus exists and has a slider; no bed yet.

### Buses

Player: Master, Music, Ambience, SFX, Radio, Voice. Internal: RadioMuffled, VoiceMuffled, Stove, Window.

---

## 5. Voice talent sheet (for TTS / recording)

| speaker id | Role | Voice note (direction) |
| --- | --- | --- |
| `mike` | Mornin’ Mike Callahan, 92.3 | Warm baritone, slight gravel, smile in the vowels, northern MN, never a “hick” bit |
| `lina` | Board-op, off-mic bleed | Close, dry, younger, one-word cues |
| `diane` | Diane Hart, 94.7 | Mid alto, news but county-fair precise, rarely jokes |
| `chip` | Chip Novak, weather | Even, NOAA-adjacent, likes lake-effect more than people |
| `roy` | Roy Kessler, Late Line | Tired tenor, lets silence sit, night coffee |
| `jan` | Caller, Two Harbors | 60s, bright, church calendar brain |
| `tom` | Caller, retired DNR | Slow, amused, knows ice |
| `ruth` | Caller, Ely | Tight, worried, sister in the Cities |
| `ad_spot` | Local ads | Slightly too cheerful |
| `eas` | Emergency tones / voice | Legal dead, not Hollywood |
| `national` | Network insert | Generic coastal polish, wrong for Holt |
| `announcer` | Legal IDs | |

Full scripts: `docs/FIRST_7_DAYS.md` and `data/broadcasts/`.

---

## 6. Data files

| Path | Slice |
| --- | --- |
| `data/rooms.json` | yes |
| `data/stations.json` | yes |
| `data/speakers.json` | yes |
| `data/items.json` | yes |
| `data/recipes.json` | yes |
| `data/examines.json` | yes |
| `data/broadcasts/*.json` | Day 1–2 full; Day 3–7 sampled |

---

## 7. Production counts (honest)

| Bucket | Slice | 1.0 estimate |
| --- | --- | --- |
| Full room paintings (day+night) | 4 (+1 late) | ~18 |
| Close-ups | 3 | ~8 |
| Item icons | ~12 | ~25 |
| Authored broadcast lines | ~80 | ~400–550 |
| Unique VO minutes | placeholders | ~90–120 |
| Recipes | 4 | 4–6 (do not explode) |
