# Playtest — vertical slice

Godot 4.3. About **15–25 minutes** if you listen. Five minutes if you rush.

Start **New Game**. Do not skip the radio on purpose the first time.

---

## 1. Living room (Day 1, morning)

- Confirm you are looking at a **painted log cabin**, lake in the picture window, kitchen arch on the **left**, front door on the **right**.
- Nudge the mouse into the left and right **edges**. Panning should feel smooth, stop at the walls, not wrap.
- Hover hotspots: a faint gold wash + a name. Cursor becomes a hand.
- Click the **lake window**. You should get a line about Black Spruce Lake.
- Click **TV**, **wood stove**, **bookshelf**. Examine only. No menus replacing the room.
- Click the **radio**.

**Fail if:** WASD movement, pixel art, a 3D viewport, or the room is a static 16:9 with no pan.

---

## 2. Radio close-up

- You should see the wood tabletop radio painting (1920×1080, letterboxed if needed).
- Drag in the **dial window** / **needle**. A red needle slides on the track (does not spin like a clock hand).
- Off-station: **static**. Near **92.3**: a station name and subtitles (Mornin' Mike).
- Scroll wheel also nudges frequency.
- Volume knob / ON button toggles power.
- **Step back**. You are in the living room. Mike should still be talking, **muffled**.

Tune 94.7 (Diane) and 97.1 (Chip) if you want. 103.9 is thin in the morning.

**Fail if:** leaving the close-up kills the radio, or there is no static between stations.

---

## 3. Kitchen

- Click the **kitchen arch** (left). Fade. Object state (radio on, inventory) stays.
- Pan. Stove is left-of-center, pantry right, living-room arch far right.
- If you sleep to **night** later: kitchen should be dark; a **subtle orange pulse** on the range (painted night has no stove glow).
- Click **porch door**: examine, do not load a new map.
- Click the **stove** (or the skillet hotspot).

---

## 4. Cooking

- Front-left burner = **skillet**. Front-right = **pot**. Cutting board = **plate**.
- Drag **eggs** and **bacon** onto the skillet. Heat **medium**. Wait until the sprites go golden. **Plate up**.
- Hunger and morale on the HUD should tick up. A time slot should advance (morning → afternoon).
- Optional: coffee in the pot (low heat), or walleye in the skillet, or beans + potato in the pot.
- Burn something once on purpose. It should taste like a mistake (morale down), not a game-over.

**Fail if:** cooking is a single progress bar with no doneness, or plating raw food succeeds.

---

## 5. Sleep, Day 2, save

- Afternoon or later: **Go to bed** (HUD) or the **armchair**.
- Morning. Lighting may still be day. Radio scripts should be **Friday / pancake supper**, not Thursday leftover if you were on The Pine.
- Esc → **Save**. Quit to menu → **Continue**. Same room, same day, same inventory.

Night lighting: sleep isn't required; advance slots until Evening and walk the rooms.

---

## 6. What we are not testing yet

Bedroom, porch, dock, woods, visitors, endings, real VO, fishing, generator. See `docs/SCOPE_CUTS.md`.

---

## Notes for the testers

Write down:

1. Any radio line you remember without looking.
2. Whether the cabin felt like one place.
3. Anything that felt like a menu instead of a room.
4. Bugs with pan, fade, or drag-drop on the stove.

Known gaps: placeholder VO (tones), HUD is functional not pretty, late-outbreak paintings from Day 8, no TV news, one save slot.

---

## 7. Audio (ambience + cooking)

Do this on **headphones**. Volumes: Esc → **Settings** (also on the title screen). Sliders are Master, Music, Ambience, SFX, Radio, Voice. Quit and reopen — they should stick (`user://settings.json`).

### Living room bed

- Quiet cabin hum. Occasional wood **creak / settle** (not a loop you can hum).
- **Wood stove** crackle. Pan toward the stove (right): it gets louder and sits more in the center/right. Pan toward the kitchen arch (left): quieter, pulled right.
- Day: lake lapping and a few **birds** through the window; a **loon** now and then, far away.
- Advance to **Night** (sleep, or wait slots): wind is stronger, insects/frogs, birds gone, loon rare. Once in a long while a very quiet **wrong** sound (do not expect it every minute).
- Day 8+ **late** paintings: windier, no birds, boards rattle. (Skip if you are only doing Day 1.)

**Fail if:** one obvious loop with no one-shots, stove volume ignores pan, or night still has daytime birds.

### Room / time crossfade

- Click into the **kitchen**. Cabin tone stays; stove crackle fades down; kitchen is a little thinner.
- Come back. Stove returns without a hard cut.
- Change a time slot (cook a meal, or sleep). Beds should **crossfade**, not click.

Radio on, tuned to Mike: ambience should **duck a little** under the voice / subtitles, then come back.

**Fail if:** hard cuts on room change, or ambience fights the radio.

### Cooking

- Open the stove close-up. Turn a burner from **off → on**: **knob click** + **gas whoosh**.
- Drop **eggs** (crack), **bacon** (slap), anything else (plop).
- Heat **low / medium / high** with food in the skillet: sizzle grows. High heat adds **crackles/pops**. Let it **burn**: harsher sizzle + smoke hiss.
- Pot: low = simmer, high = boil.
- **Plate up**: ceramic clink.
- Step back to the **kitchen pan**: cooking is still there if you left food on a hot burner, but quieter. Walk to the **living room**: almost gone.

**Fail if:** one generic sizzle at every heat, cooking is as loud from the couch as at the stove, or walking away dumps the ingredients back into inventory (food stays on the pan).

### Spatial / mute check

- Cooking close-up: loudest.
- Kitchen viewpoint: present, not in your lap.
- Living room: inaudible-ish.
- Title screen: night-ish cabin bed, no cooking.

---

## 8. Smoke test (before you play)

From the repo root, Godot 4.3 on `PATH`:

```bash
bash tools/run_smoke.sh
```

Expect `SMOKE PASS` and exit code 0. The script now also checks buses, ambience profiles, cooking proximity, and settings write.
