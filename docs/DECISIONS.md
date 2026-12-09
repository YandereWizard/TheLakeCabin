# Decision log — The Lake Cabin

Running record. Newest at the bottom. If it is not in this file, argue it into this file before it hits production.

---

## 2026-12-09 — Vertical slice foundation

### D001 — Engine and language
**Godot 4.3 + GDScript**, fully 2D native nodes (`Sprite2D`, `Area2D`, `TextureRect`, `AnimationPlayer`, `AudioStreamPlayer`, `Control`, `CanvasLayer`). No C#, no 3D nodes “just for lighting.”

### D002 — Camera language
Fixed illustrated viewpoints. Subtle **mouse panoramic pan** (smoothed, clamped, edge-zone). Click doors to change rooms. Close-ups are their own paintings. **No** WASD walk, **no** side-scroll, **no** pixel art, **no** low-poly 3D.

### D003 — Viewport and panorama
Game viewport **1280×720**. Room paintings **2781×1152** WebP. Close-ups **1920×1080**. Hotspots in **source-image pixels**, scaled to the displayed texture.

### D004 — Place
Fictional **Holt, Minnesota** and **Black Spruce Lake**. Prepper cabin, late November freeze-up. Player is an unnamed practical prepper from the Cities.

### D005 — Price and length
**$14.99**, **5–8 hours**, **~18 in-game days**. Premium boxed-ish narrative, not Early Access by default.

### D006 — Time
Four slots: Morning, Afternoon, Evening, Night. Most activities cost one slot. Room travel is free. Radio is free and concurrent. Sleep advances the calendar day.

### D007 — Minigames
**Cooking only** for v1 / slice. Generator/repair explicitly out. Fishing, wood, etc. become optional slot actions later, not toys.

### D008 — Cooking design
Drag ingredients onto **skillet or pot**, analog **heat**, real **doneness** (raw / cooking / cooked / burnt), **plate** to finish. Not a progress-bar QTE. Four recipes: eggs & bacon, beans & potatoes, fried walleye, coffee. Outcome writes hunger / morale / (coffee) warmth.

### D009 — Radio
Believable station programming with recurring talent (Mike, Diane, Chip, Roy, callers Jan/Tom/Ruth). Scripts are **data** with `speaker` IDs and `voice_note`s. Playback: **subtitles + placeholder audio**. Drop-in path: `audio/broadcasts/<broadcast_id>/<line_id>.ogg`. Tuning dial with **static between stations**. Radio **keeps playing muffled** after leaving the close-up.

### D010 — Stations (lock frequencies)
| Freq | Call | Role |
| --- | --- | --- |
| 92.3 | WXMN The Pine | Mike, music, ads |
| 94.7 | WLKE Northland News | Diane |
| 97.1 | NOAA Weather | Chip / robot weather |
| 101.5 | KWLT The Holt | Country, ads, community |
| 103.9 | Late Line | Roy, evenings |
| 88.5 | National / EAS | Later deterioration |
| 107.1 | Skip / unidentified | Suspicious transmission (not in slice audio, data stub OK) |

Clarity window ≈ ±0.15 MHz.

### D011 — Resources
Visible: **hunger, warmth, morale** (0–100). Hidden: preparation, trust, humanity, awareness, isolation. HUD never shows hidden vars.

### D012 — Inventory
**8 slots**, max stack 4. Food + a few supplies. Not a loot RPG.

### D013 — Save
Single slot, **JSON** at `user://save.json`. Main menu Continue / New / Quit. Pause: resume / save / load / menu / quit.

### D014 — Art pipeline contract
Replace PNGs in `art/rooms/`, `art/closeups/`, `art/items/` without code changes. Hotspot rects in `art/hotspots/<id>.json`. Missing night art may `CanvasModulate`.

### D015 — Virus
Never fully explained in game or marketing. No lab reveal level. Secret ending is an **image and a wrong place-name**, not an essay.

### D016 — Endings
No final choice menu. Seven outcomes from hidden variables (see GDD §9). Slice does not implement the finale.

### D017 — Bedroom in the slice
Bedroom is **not a loaded room**. Living-room `door_bedroom` sleeps (evening/night) or examines (day).

### D018 — TV
Out of slice. When added: still image + subtitle news, same broadcast manager, not video files.

### D019 — VO plan
Human direction first. Capture later likely **OpenRouter TTS** per `voice_note`. Code looks for ogg, then wav, then procedural placeholder. Do not block content on VO.

### D020 — Audio buses
**Player-facing:** Master, Music, Ambience, SFX, Radio, Voice — each has a Settings slider saved to `user://settings.json`.  
**Internal:** RadioMuffled and VoiceMuffled (LPF, send to Radio/Voice), Stove and Window (panners, send to Ambience). Ambience has a compressor sidechained from Voice, plus a light code duck while subtitles are up. Close-up radio uses Radio+Voice; in-world uses the muffled sends.

### D021 — Headless proof
`godot --headless --path . res://tests/SmokeTest.tscn` must exit 0 after: start, pan, kitchen, cook, radio, sleep, save/load.

### D022 — Tone
Ordinary programming first. Horror is omission. Do not parody COVID headlines. Do not use jump scares as a campaign.

### D023 — Monetization
Paid 1.0 only. Soundtrack later. No cosmetics, no chapter DLC at launch.

### D024 — Sleep and burnt food
Sleeping from afternoon: allowed, morale −8. Burnt meal: small hunger, morale penalty, still consumes the slot and ingredients.

### D025 — Art pack (2026-12-09)
Painted WebP rooms/close-ups replace placeholders. Paths: `art/rooms/*.webp`, `art/closeups/*.webp`. Sprites stay PNG. Hotspots from `art/hotspots/<image>.json`, scaled to the displayed texture. Style bible lives in `docs/art/`.

### D026 — Panorama size
2781×1152 (2.41:1). Viewport 1280×720. Scale = view_height / 1152; pan the horizontal overflow. Close-ups 1920×1080, aspect-fit.

### D027 — Floor plan follows the paintings
Kitchen arch is the **left** of the living room; front door **right**; lake window **center**. Docs updated to match. Bedroom is unpainted; sleep via armchair + HUD.

### D028 — Radio needle
Slides along `needle_track` (not a rotating clock hand). 14×118 sprite, pivot center-x.

### D029 — Late pass
`living_room_late` / `kitchen_late` from **Day 8**. Night still uses `_night` before that.

### D030 — Kitchen night stove glow
Painted night range has no burner glow. Slice adds a cheap pulsing orange `Polygon2D` on the `range_stove` box (not a new painting).

### D031 — Art caveats (do not hide)
Panoramas upscaled from 1280px (soft). Late boards are procedural; clutter not in yet. No generator close-up.

### D032 — Ambience and cooking audio (playtest pass)
Beds and cooking layers are **synthesized in-repo** (`tools/generate_game_audio.py` → `.ogg`, CC0). No third-party samples in this pass; provenance in `audio/CREDITS.md`. Data: `data/ambience/*.json` maps room+slot (and `late`) to loop layers + randomized one-shot timers. Crossfade ~1.2s on room/slot change. Wood-stove and window layers pan by hotspot screen position. Cooking sizzle/simmer/burn scale with heat and food; proximity: close-up full, kitchen pan quieter, other rooms almost silent. Food **stays on the burner** if you step back.

### D033 — Settings
Volume sliders live on the title screen and in Pause. Changing a slider writes `user://settings.json` immediately. Not part of the game save.
