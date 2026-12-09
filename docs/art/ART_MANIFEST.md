# ART MANIFEST — The Lake Cabin (vertical slice)

All art is AI-generated 2D painted illustration (see STYLE_BIBLE.md). Panoramas are 2781x1152 (2.41:1) for mouse panning; all 3 variants of a room share identical layout, so one hotspot file applies to all (copies provided per variant).

**Engine paths (this repo):** rooms and close-ups are **WebP** at `art/rooms/` and `art/closeups/` (same basenames as `final/*.png` in the generator). Sprites are PNG. Hotspot JSON is unchanged.

**Engine caveats to keep honest:** panoramas were upscaled from 1280px and read slightly soft; late variants have procedural boards and little clutter; kitchen night has no painted stove glow (the game adds a cheap pulsing overlay on `range_stove`).

## Backgrounds & close-ups (final/)

| File | Size | Purpose |
|---|---|---|
| final/cooking_closeup.png | 1920x1080 | Top-down stovetop, 4 empty burners, empty counters |
| final/kitchen_day.png | 2781x1152 | Kitchen panorama, warm morning (master) |
| final/kitchen_late.png | 2781x1152 | Kitchen, late outbreak, boarded window (relit from day) |
| final/kitchen_night.png | 2781x1152 | Kitchen, night (relit from day) |
| final/living_room_day.png | 2781x1152 | Living room panorama, warm morning (master painting; layout reference) |
| final/living_room_late.png | 2781x1152 | Living room, late outbreak: cold, dim, boarded window (relit from day) |
| final/living_room_night.png | 2781x1152 | Living room, night: lamp/stove glow, dark blue window (relit from day, same pixels) |
| final/radio_closeup.png | 1920x1080 | Radio close-up 1920x1080, dial needle OFF, dial numbers painted out |

## Sprites (sprites/, transparent PNG, tightly cropped, native size)

| File | Size | Purpose |
|---|---|---|
| sprites/bacon.png | 358x278 | cooking ingredient |
| sprites/bowl.png | 317x245 | cooking tool |
| sprites/canned_beans.png | 236x278 | cooking ingredient |
| sprites/cast_iron_skillet.png | 370x263 | cooking tool |
| sprites/coffee_pot.png | 288x299 | cooking tool |
| sprites/eggs.png | 284x252 | cooking ingredient |
| sprites/icon_batteries.png | 214x247 | inventory icon (batteries) |
| sprites/icon_canned_food.png | 202x253 | inventory icon (canned_food) |
| sprites/icon_firewood.png | 295x242 | inventory icon (firewood) |
| sprites/icon_first_aid.png | 251x227 | inventory icon (first_aid) |
| sprites/icon_flashlight.png | 265x183 | inventory icon (flashlight) |
| sprites/icon_fuel_can.png | 215x268 | inventory icon (fuel_can) |
| sprites/icon_matches.png | 276x205 | inventory icon (matches) |
| sprites/icon_water_jug.png | 190x293 | inventory icon (water_jug) |
| sprites/onion.png | 228x259 | cooking ingredient |
| sprites/plate.png | 363x228 | cooking tool (serving) |
| sprites/pot.png | 355x266 | cooking tool |
| sprites/potato.png | 276x231 | cooking ingredient |
| sprites/radio_needle.png | 14x118 | Dial needle (pivot: center-x; slide across needle_track in radio_closeup.json) |
| sprites/utensils.png | 323x277 | spatula + spoon (extra) |
| sprites/walleye_fillet.png | 359x254 | cooking ingredient (fish) |

## Hotspots (hotspots/*.json): {name: [x,y,w,h]} in final-image pixels. radio_closeup.needle_track = needle center-x travels x..x+w, needle sprite top y.

- hotspots/cooking_closeup.json
- hotspots/kitchen_day.json
- hotspots/kitchen_late.json
- hotspots/kitchen_night.json
- hotspots/living_room_day.json
- hotspots/living_room_late.json
- hotspots/living_room_night.json
- hotspots/radio_closeup.json

## Debug (debug/): hotspot overlay PNGs, sprites_contact.png (all sprites on dark bg).
## previews/: downscaled JPGs and ALL_rooms_montage.jpg.
## raw/: original generations (16:9, 1280x720) and sprite sheets. src/: Python for relighting, outpainting prep, cutouts, hotspots.

## Method notes
- Generator is capped at 16:9 / 1280x720. Panoramas: generate 16:9, squeeze into a gray-banded canvas, AI-outpaint the bands, un-squeeze (2.41:1), Lanczos upscale to 1152px tall. Night/late made by relighting (src/relight.py, make_variants.py).
- Sprites: generated on flat magenta sheets, color-keyed with scipy.
- Not included (descoped): generator close-up and parts.
