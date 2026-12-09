# Godot 4.3 architecture — The Lake Cabin

Target: **Godot 4.3.stable**, GDScript, 2D only. This is the map of what exists in the vertical slice and how the rest of the cabin plugs in.

---

## 1. Folder structure

```
TheLakeCabin/
├── project.godot
├── default_bus_layout.tres
├── icon.svg
├── docs/                          # design (this folder)
├── scenes/
│   ├── main_menu/MainMenu.tscn
│   ├── game/Game.tscn             # play session root
│   ├── rooms/RoomView.tscn
│   ├── closeups/RadioCloseup.tscn
│   ├── closeups/CookingCloseup.tscn
│   └── ui/HUD.tscn, PauseMenu.tscn, InventoryBar.tscn, SubtitleBar.tscn
├── scripts/
│   ├── autoload/                  # singletons — see §2
│   ├── game/game.gd
│   ├── menu/main_menu.gd, pause_menu.gd
│   ├── rooms/room_view.gd, hotspot.gd, pan_controller.gd
│   ├── closeups/radio_closeup.gd, cooking_closeup.gd
│   └── ui/hud.gd, inventory_bar.gd, subtitle_bar.gd, settings_panel.gd
├── data/
│   ├── rooms.json                 # connections, hotspot verbs
│   ├── stations.json
│   ├── speakers.json
│   ├── items.json
│   ├── recipes.json
│   ├── examines.json
│   ├── broadcasts/*.json          # one file per program
│   └── ambience/                  # layers.json + per-room room+slot maps
├── art/
│   ├── rooms/                     # 2781×1152 WebP panoramas
│   ├── closeups/                  # 1920×1080 WebP + radio_needle.png
│   ├── sprites/                   # painted cutouts (source names)
│   ├── items/                     # gameplay aliases of sprites
│   ├── ui/ cursors/ fx/
│   └── hotspots/*.json            # {name:[x,y,w,h]} source pixels
├── docs/art/                      # STYLE_BIBLE.md, ART_MANIFEST.md
├── audio/
│   ├── broadcasts/<id>/<line>.ogg # (optional drop-in)
│   ├── sfx/                       # UI + cooking/*.ogg
│   ├── ambient/loops, oneshots
│   └── CREDITS.md                 # CC0 / in-repo synthesis log
├── tests/SmokeTest.tscn, smoke_test.gd
└── tools/generate_game_audio.py, run_smoke.sh
```

Godot also writes `.godot/` (gitignored) and `<asset>.import` sidecars (committed after first import).

---

## 2. Autoloads (order matters)

Registered in `project.godot` in this order. None of them are scenes with their own cameras; they are scripts.

| Singleton | Script | Attaches to | Job |
| --- | --- | --- | --- |
| `EventBus` | `scripts/autoload/event_bus.gd` | (autoload Node) | Signals only. No state. |
| `GameState` | `scripts/autoload/game_state.gd` | Node | Current room, radio power/freq, object_state dict, new_game() |
| `TimeManager` | `scripts/autoload/time_manager.gd` | Node | `day`, `TimeSlot`, `advance_slot()`, `sleep()` |
| `InventoryManager` | `scripts/autoload/inventory_manager.gd` | Node | 8 slots, add/remove/find |
| `ResourceManager` | `scripts/autoload/resource_manager.gd` | Node | hunger, warmth, morale, clamps, meal application |
| `StoryManager` | `scripts/autoload/story_manager.gd` | Node | flags, hidden vars, `add_hidden()` |
| `BroadcastManager` | `scripts/autoload/broadcast_manager.gd` | Node | Load JSON, pick program for station+day+slot, advance lines |
| `AudioManager` | `scripts/autoload/audio_manager.gd` | Node + child players | Buses, static, cooking layers, placeholder VO, muffled swap, volume settings |
| `AmbienceManager` | `scripts/autoload/ambience_manager.gd` | Node + child players | Data-driven room+slot beds, crossfade, stove/window pan, one-shots |
| `SaveManager` | `scripts/autoload/save_manager.gd` | Node | `user://save.json` |

**EventBus signals (canonical):**

- `time_changed(day, slot)`
- `room_changed(room_id)`
- `broadcast_line(text, speaker_id, broadcast_id, line_id)`
- `broadcast_ended(broadcast_id)`
- `radio_clarity_changed(clarity, station_id)`
- `resources_changed`
- `inventory_changed`
- `closeup_opened(id)` / `closeup_closed(id)`
- `hotspot_hovered(id, on)`
- `request_save` / `game_saved`

Managers emit through EventBus rather than connecting a web of autoload-to-autoload signals.

---

## 3. Scene graph (play session)

```
Game (Node)                          scripts/game/game.gd
├── World (Node2D)
│   └── RoomHost (Node2D)            instances RoomView.tscn
├── CloseupLayer (CanvasLayer, 50)
│   ├── RadioCloseup
│   └── CookingCloseup
├── HUDLayer (CanvasLayer, 100)
│   ├── HUD
│   ├── InventoryBar
│   └── SubtitleBar
├── PauseLayer (CanvasLayer, 150)
│   └── PauseMenu
└── FadeLayer (CanvasLayer, 200)
    └── ColorRect (black)
```

### RoomView.tscn — `scripts/rooms/room_view.gd` on root `Node2D`

```
RoomView (Node2D)
├── PanController (Node2D)           pan_controller.gd
│   ├── Background (Sprite2D)        centered = false
│   └── HotspotRoot (Node2D)         spawned Area2Ds from JSON
├── Modulate (CanvasModulate)        night/late fallback
└── CursorHint (optional Label)
```

**PanController** reads mouse x, applies edge-zone velocity + slight look-follow, lerps `position.x` in `[-overflow, 0]`.

**Hotspot** (`scripts/rooms/hotspot.gd` on each `Area2D`):

- `CollisionShape2D` + `RectangleShape2D` in panorama pixels
- Hover: modulate + cursor `pointing_hand`
- Click → `RoomView` maps name → verb from `data/rooms.json`

### RadioCloseup.tscn — `scripts/closeups/radio_closeup.gd` on root `Control`

```
RadioCloseup (Control, full rect)
├── Art (TextureRect)                radio_closeup.png
├── Needle (TextureRect)             radio_needle.png, pivot at base
├── TuneHit (ColorRect / mouse)
├── PowerButton (Button)
├── FreqLabel (Label)
└── BackButton (Button)              “step back”
```

Tune: drag or mouse wheel. Writes `GameState.radio_freq`. Clarity computed vs `data/stations.json`.

### CookingCloseup.tscn — `scripts/closeups/cooking_closeup.gd`

```
CookingCloseup (Control)
├── Art (TextureRect)
├── SkilletZone (Area2D / Control)
├── PotZone
├── PlateZone
├── HeatSkillet (HSlider or custom knob)
├── HeatPot
├── FoodLayer (spawned ingredient sprites)
├── InventoryStrip (mirrors inventory food)
└── BackButton
```

### UI

| Scene | Root node | Script | Notes |
| --- | --- | --- | --- |
| MainMenu.tscn | `Control` | main_menu.gd | Continue enabled if save exists |
| HUD.tscn | `Control` | hud.gd | Day, slot, three meters, weather word |
| InventoryBar.tscn | `Control` | inventory_bar.gd | 8 slots; starts a drag |
| SubtitleBar.tscn | `Control` | subtitle_bar.gd | Speaker name + line |
| PauseMenu.tscn | `Control` | pause_menu.gd | ESC, Settings sliders |
| SettingsPanel.tscn | `VBoxContainer` | settings_panel.gd | Master/Music/Ambience/SFX/Radio/Voice |

---

## 4. How systems connect (slice flow)

```mermaid
flowchart TD
  MM[MainMenu] -->|New Game| GS[GameState.new_game]
  MM -->|Continue| SV[SaveManager.load]
  GS --> Game
  Game --> RV[RoomView.setup]
  RV -->|hotspot door| GameFade[Game.goto_room]
  RV -->|hotspot radio| RadioCU
  RV -->|hotspot stove| CookCU
  RV -->|hotspot sleep| TM[TimeManager.sleep]
  RadioCU -->|freq/power| BM[BroadcastManager]
  BM -->|line| AM[AudioManager] --> Sub[SubtitleBar]
  Game -->|closeup closed| AMMuffle[AudioManager.set_radio_muffled]
  CookCU -->|plated meal| RM[ResourceManager.apply_meal]
  CookCU --> IM[InventoryManager.remove]
  TM -->|slot/day| BM
  TM --> RVTint[RoomView lighting]
  Pause --> SV
```

**Object state:** `GameState.object_state["kitchen/fridge"] = "open"`. RoomView reads this on `setup()`; close-ups write it. Scenes are disposable; state is not.

**Broadcasts:** JSON in `data/broadcasts/`. `BroadcastManager` indexes by `station`, `day`, `slots[]`. Missing ogg → wav → generated tone from speaker pitch.

**Save payload:** version, day, slot, room, pan, inventory, resources, flags, hidden, object_state, radio `{on, freq}`, story extras. See `SaveManager`.

**Settings payload** (`user://settings.json`, not the game save): `{ "version": 1, "buses": { Master, Music, Ambience, SFX, Radio, Voice } }` linear 0–1.

### Ambience data (`data/ambience/`)

`layers.json` defines loop streams, buses, optional hotspot spatial (`near_db` / `far_db` / `offscreen_db`), and one-shot pools with `min_s` / `max_s` / `chance`. Each `living_room.json` / `kitchen.json` maps `slots.morning|afternoon|evening|night|late` → `{ loops[], oneshots[] }`. `AmbienceManager` crossfades ~1.2s when room, slot, or late pass changes. Stove/Window internal buses carry `AudioEffectPanner` updated from hotspot screen X.

---

## 5. Data contracts

### `art/hotspots/<room>.json`

```json
{
  "radio": [520, 390, 210, 150],
  "door_kitchen": [2050, 140, 280, 540]
}
```

Rect is `[x, y, w, h]` in **source-image pixels** (2781×1152 rooms, 1920×1080 close-ups). Origin top-left. `RoomView` multiplies by `viewport_height / texture_height`.

### Broadcast file

```json
{
  "id": "d1_morning_wxmn",
  "station": "WXMN",
  "day": 1,
  "slots": ["morning"],
  "lines": [
    {
      "id": "01",
      "speaker": "mike",
      "text": "...",
      "voice_note": "Warm baritone, coffee, not a caricature.",
      "duration": 4.8
    }
  ]
}
```

Audio path: `res://audio/broadcasts/d1_morning_wxmn/01.ogg`.

### Room verb table (`data/rooms.json`)

Each room: `display_name`, `art_id`, `hotspots` path, `panorama` `[w,h]`, `actions` map: hotspot name → `{ "type": "goto"|"closeup"|"sleep"|"examine"|"toggle", "target": "..." }`.

---

## 6. Input

| Input | Map | Action |
| --- | --- | --- |
| LMB | `interact` | Hotspot / UI |
| RMB or Esc in close-up | `back` | Leave close-up |
| Esc in world | `pause` | Pause menu |
| Wheel on radio | — | Frequency ±0.1 |
| F5 / F9 | debug | Quick save / load (slice convenience) |

Mouse cursor textures: `art/cursors/arrow.png`, `hand.png`, `grab.png`.

---

## 7. Headless / smoke

`tests/SmokeTest.tscn` root script `smoke_test.gd`:

1. `GameState.new_game()`
2. Instance `Game.tscn`
3. Pan living room
4. `goto_room("kitchen")`
5. Open cooking, `smoke_cook("eggs_and_bacon")`
6. Return, open radio, tune 92.3, wait one line
7. Sleep → day 2
8. Save, mutate, load, assert
9. Audio buses, ambience profile, cooking proximity, settings.json

Exit code 0, no stderr errors. Launch:

```
godot --headless --path . res://tests/SmokeTest.tscn
```

---

## 8. Conventions

- Snake_case files, `class_name` only for Hotspot, if at all — prefer explicit preloads.
- No `load()` in `_process`. Broadcast index built once.
- Placeholder art is **valid art** at the contract resolution. Do not special-case “is_placeholder” in gameplay code.
- Prefer composing Nodes over a 2,000-line Game.gd. Game.gd is the director, not the radio.
