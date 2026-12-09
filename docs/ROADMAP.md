# Roadmap — The Lake Cabin

Priority is top-to-bottom. Do not start a lower band while the band above still fails its exit test.

---

## M0 — Vertical slice (this PR)

**Exit:** A stranger can boot the game, pan the living room, cook in the kitchen, tune Mike on 92.3, sleep to Day 2, quit and continue. Headless smoke test green.

- Project architecture, autoloads, 1280×720 window
- Living room + kitchen panoramas (placeholders OK)
- Data-driven hotspots
- Radio close-up + broadcast manager + muffled persist
- Cooking close-up, 4 recipes
- Inventory, hunger/warmth/morale, 4 time slots
- Day 1–2 scripts in data
- Main menu + pause + JSON save
- README, PLAYTEST, design docs

**Art:** labeled placeholders, filenames final.  
**Audio:** synthesized CC0 ambience + cooking layers, buses + Settings sliders, placeholder VO.

---

## M1 — Slice feels like a place

**Exit:** Playtesters do not mention “engine demo” first.

- Final (or first-pass painted) living room day/night + kitchen day/night
- Radio and cooking close-up paintings, needle, item icons
- Ambient beds: lake, fridge hum, wood tick
- Examine text for every hotspot, day-aware window copy
- Journal stub with Day 1–2 entries
- Cursor + hover polish, fade tuning, pan feel pass
- Steam-like screenshot set from real art

---

## M2 — Seven days of radio

**Exit:** Day 1–7 playable as a quiet short. Voices have names in playtest notes.

- Bedroom + porch as viewpoints (even if yard/dock still locked)
- Remaining Day 3–7 broadcasts fully wired (scripts already authored)
- Weather flag drives window copy + warmth drain
- Optional slot actions as **text results**: rest, listen, take stock (fish/wood still stubs)
- Resource failure is possible but Day 1–7 is generous
- Three save slots if it stays small

---

## M3 — The cabin complete

**Exit:** All eight spaces exist as paintings and connections.

- Workshop, yard, dock, woods edge
- Night `_late` lighting pass on living room
- Object-state overlays (boarded window, fridge open, fire lit)
- TV as second radio (snow + Diane at 6)
- Optional slot: walk dock / woods (awareness, isolation, maybe a walleye)

---

## M4 — The middle (Day 8–14)

**Exit:** Deterioration is felt in programming, not in a quest log.

- Stations thin out; KWLT automation; Mike late; a caller gone
- Hidden vars start to matter (sharing food still a stub if no visitor)
- First **porch still** visitor *or* a note on the door — one, authored, skippable
- Suspicious 107.1 skip: 2–3 lines, not the whole plot
- Hunger/warmth can kill on Night if neglected (quiet game over)

---

## M5 — Endings (Day 15–18)

**Exit:** Four directed endings + death + isolation + secret threshold, all reachable on a spreadsheet of flags.

- Ending still sequences (no gameplay toys)
- Journal recap that does not dump hidden numbers
- New Game from ending card

---

## M6 — Voice and sound as product

**Exit:** Placeholder lines replaced on Day 1–7 at minimum.

- TTS or recorded VO per `audio/broadcasts/<id>/<line>.ogg`
- Music beds licensed or original, diegetic
- Mix pass on top of the slice beds (real VO sitting in the existing buses)
- Accessibility: subtitle size, reduce flash, hold-to-pan option

---

## M7 — Ship box

**Exit:** Steam page truthful; no blocker bugs; 6h median first run.

- Options: fullscreen / accessibility (volume per bus is in the slice)
- Localization architecture (EN first; strings already in JSON)
- Achievements mapped to hidden vars without spoiling
- Trailer from in-engine + painted stills
- Rating, store copy, capsules
- Linux + Windows exports (mac if a machine exists)

---

## Explicitly not on the roadmap until 1.0 ships

Controller rebind perfection, Twitch integration, co-op, combat, procedural news, a basement, Early Access live-ops.

---

## Art production order (parallel to M1–M3)

1. Living room day  
2. Living room night  
3. Kitchen day / night  
4. Radio close-up + needle  
5. Cooking close-up + plated meals  
6. Item icons  
7. Porch day/night  
8. Bedroom  
9. Dock  
10. Workshop, yard, woods, `_late` passes  

Writers can stay a full milestone ahead of paint. Engineers stay a full milestone ahead of VO.
