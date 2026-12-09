# Cabin layout, viewpoints, and art bible

Black Spruce Lake cabin is **one building plus immediate land**. Players should be able to sketch it from memory after an hour.

**Painted source of truth:** [`docs/art/STYLE_BIBLE.md`](art/STYLE_BIBLE.md) (architecture, palette, lighting) and [`docs/art/ART_MANIFEST.md`](art/ART_MANIFEST.md) (filenames, hotspot JSON, sprite list). If this document and a painting disagree, **the painting wins** — then update this file.

**Art caveats (current pack):** panoramas are 2781×1152 WebP, upscaled from 1280px, slightly soft. Late variants use procedural boards and still lack clutter. Kitchen night has lanterns but **no stove-burner glow**; the slice adds a cheap pulsing overlay on the range hotspot.

Grid: interiors share a **consistent architecture**. Doors stay on the same walls. Windows look at the same lake. Furniture does not teleport between lighting passes.

---

## 1. Floor plan (design, not to scale)

```
                         lake / dock (through living-room picture window)
    woods (kitchen window)
         ┌──────────────────────────────────────────────────────────┐
         │ KITCHEN (west)     │     LIVING ROOM                     │
         │ porch door         │ kitchen arch  window  stove  front  │
         │ range, sink, pantry│ couch / TV    radio          door   │
         └──────────────────────────────────────────────────────────┘
              back porch / generator (unbuilt)         yard (unbuilt)
```

This matches the shipped paintings (style bible):

- **Living room** pan, eye-level: **LEFT** open arch into the kitchen; **CENTER** leather couch, CRT, huge lake window, radio on the side table; **RIGHT** wood stove, armchair, heavy front door, coats, gun rack.
- **Kitchen** pan: **LEFT** back-porch door; **CENTER** white range + sink window to pines; **RIGHT** pantry, arch back to the living room.
- Lake is on the living-room window wall; forest on the kitchen window wall. Open arch, no swinging door between them — the radio must remain audible.

Vertical slice **loads** living room + kitchen only. Sleep is the **armchair** (when the slot allows) plus a HUD **Go to bed** control. Front door examines; yard is not a map yet.

---

## 2. Connections

```mermaid
flowchart LR
  subgraph slice [Vertical slice]
    K[Kitchen]
    LR[Living Room]
    K -- "arch, east" --> LR
    LR -- "arch, west" --> K
  end

  subgraph built_later [Full game]
    PR[Back porch]
    BR[Bedroom]
    YD[Yard]
    DK[Dock]
    WD[Nearby woods]
    K -- "porch door" --> PR
    LR -- "front door" --> YD
    YD -- "path" --> DK
    YD -- "trail" --> WD
    LR -. "unpainted" .-> BR
  end
```

Travel between **connected loaded rooms** is a 0.35s fade. No load hallway. No map gadget.

---

## 3. Viewpoints per room

Each **room** has one **primary panoramic viewpoint** (wide painting, **2781×1152** WebP, viewport 1280×720). Close-ups are separate 1920×1080 paintings, not cameras.

| Room | Viewpoint ID | What you see | Pan notes |
| --- | --- | --- | --- |
| Living room | `living_room` | Kitchen arch left; couch/TV; lake window + **radio**; wood stove; front door right | Strong horizontal pan; window is the postcard |
| Kitchen | `kitchen` | Porch door left; range; sink/pines window; pantry; arch to living right | Same pan language |
| Bedroom | `bedroom` | Bed, window to side pines, closet, journal desk | Later |
| Workshop | `workshop` | Workbench, canned wall, tools, generator-that-we-are-not-minigaming | Later |
| Porch | `porch` | Rocking chair, woodpile, lake glare | Later |
| Yard | `yard` | Cabin behind you implied, path split dock/woods | Later |
| Dock | `dock` | Looking out over water / ice | Later; no fishing minigame in v1 |
| Woods | `woods_edge` | Path, dark trunks, maybe a neighbor’s light miles off | Later |

**Close-up viewpoints (slice):**

| ID | Parent room | Purpose |
| --- | --- | --- |
| `radio` | living room | Tuning dial, needle, speaker cloth, power |
| `cooking` | kitchen | Skillet, pot/kettle, heat, plate, ingredient drop zones |

**Future close-ups (not slice):** journal page, window binoculars, workshop shelf, TV (text + static, never video).

---

## 4. Interactables (vertical slice)

Coordinates live in `art/hotspots/<room>.json` as `{ "name": [x, y, w, h] }` in **image pixels** of the panoramic painting. Code must not hardcode rects.

### Living room (`art/hotspots/living_room_day.json` and night/late copies)

| Hotspot | Verb | Notes |
| --- | --- | --- |
| `kitchen_doorway` | Go to kitchen | Left arch |
| `radio` | Radio close-up | Side table under the lake window |
| `window` | Examine; day-keyed | Awareness crumbs |
| `armchair` | Sleep if Afternoon/Evening/Night | Stands in for the unbuilt bedroom |
| `wood_stove` / `firewood` | Examine | Warmth flavor |
| `front_door` | Examine (yard unbuilt) | Right |
| `tv`, `couch`, `bookshelf`, … | Examine | Full list in the JSON |

### Kitchen (`art/hotspots/kitchen_day.json` and night/late copies)

| Hotspot | Verb | Notes |
| --- | --- | --- |
| `living_room_doorway` | Return to living room | Right arch |
| `range_stove` / `skillet` | Cooking close-up | Core |
| `sink` | Examine; water implicit for coffee | |
| `window` | Examine | Pines; birds, then no birds |
| `pantry` | Examine supplies | Preparation flavor |
| `porch_door` | Examine | Generator country; not a map |

Examine lines are in `data/examines.json`, keyed by `room/hotspot` + optional day.

---

## 5. Panorama spec (art pipeline)

| Property | Value |
| --- | --- |
| Pixel size | **2781 × 1152** (≈2.41:1) WebP |
| Viewport | 1280 × 720; engine **scales to viewport height** and pans the overflow |
| Close-ups | **1920 × 1080** WebP |
| Eye height | Standing adult, graphic-novel straight-on |
| Filenames | `art/rooms/<id>_{day,night,late}.webp` |

`_late` is the outbreak lighting pass (colder, boarded corner, same furniture). Used from **Day 8**.

**Hotspot JSON:** `art/hotspots/<image>.json` with `{name:[x,y,w,h]}` in **source-image pixels**. Variants share boxes; copies exist per variant. Loader scales rects by `displayed / native`. `radio_closeup.json` includes `needle_track` (needle center-x travels x..x+w, sprite top at y).

---

## 6. Art-consistency bible

### Architecture (lock these)

- **Structure:** Small log cabin, **horizontal honey round pine logs with chinking**, dark exposed beams (see `docs/art/STYLE_BIBLE.md`). Not 4" knotty paneling — the paintings are round logs.
- **Floor:** Worn wide plank, dull varnish, rag rugs (living: rust; kitchen: faded stripe). Same plank direction per room in every lighting pass.
- **Windows:** White **double-hung**, 2-over-2 lights on the lake wall. Storm windows. Condensation on cold days, frost on late days — paint it, do not shader-ice unless we must.
- **Ceiling:** Low, exposed beams, tungsten bulbs (living), a cheap fluorescent later in workshop. Night interiors: one lamp pool, not global fill.
- **Doors:** Bedroom is a **solid six-panel** painted putty. Kitchen is an **open oak frame** (cased opening). Exterior door (unbuilt in slice) is a storm door + wood door with a small window.
- **Scale:** Radio is a physical object on a side table, not a HUD widget. Skillet is large in close-up because hands are implied.

### Lighting passes (same drawing, three grades)

| Pass | Sky / lake | Interior |
| --- | --- | --- |
| Day | Bright overcast or hard winter sun; lake steel-blue | Tungsten + daylight mix; readable props |
| Night | Moon strip on ice, black pines | One table lamp, fire glow, radio dial amber |
| Late | Dirty salmon or dead grey, fewer birds | Blue-cold, lamp still on, windows more reflective (you see interior, not lake) |

**Do not** move furniture between passes. **Do not** “board up” windows except as a player-triggered object state later.

### Object placement rules

1. Every object sits on a surface with a **contact shadow**. No floating kettles.
2. The **radio** is always the same unit: 1960s–80s wood tabletop, analog needle, two knobs (power, tune). It lives on the **left of the couch** as seen in the living-room pan, never relocates.
3. **Journal** lives on the low table under the lake windows.
4. Kitchen **stove is a gas range with a wood-stove-adjacent oven aesthetic** — practical, enamel, coffee pot lives on the back burner even when cold.
5. Keep a **clear click corridor**: no decorative clutter overlapping hotspot AABBs. Painters: leave 16px padding around interactables.
6. Recurring props (mug, boots, coat) persist; if the player “uses” them, state flags swap a small overlay rather than a new full room painting when possible.
7. **No text baked into paintings** except what would exist in the world (a calendar, a soup can label). UI labels are engine-side.

### Color and line

- Line: ink where edges need graphic-novel read; wash elsewhere.
- Saturation: day is still winter-muted. Night is not neon.
- Blood: none in slice. If later, brown-black, small.
- Reference: *No, I'm Not a Human* stills, *NORCO* flats, 1970s *National Geographic* cabin interiors, Minnesota lake postcards with the cheer subtracted.

### Character art

No walking actor. Optional **hands** in close-ups: wool sweater cuffs, no fingerless-gamer gloves. Radio personalities are **never shown** except maybe a photocopied Holt parade flyer on the fridge (Diane at a mic, 2019).

### Placeholder → final drop-in

Placeholders are labeled painted flats of the same resolution and hotspot layout. Final art **replaces the PNG, not the JSON**, unless composition changes. See `SYSTEMS_AND_ASSETS.md`.
