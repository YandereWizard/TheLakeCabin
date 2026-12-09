# THE LAKE CABIN — Game Design Document

**Working title:** The Lake Cabin  
**Engine:** Godot 4.3 (GDScript, fully 2D)  
**Genre:** Atmospheric psychological horror · first-person point-and-click · light survival  
**Platforms:** PC (Steam first). Controller is a later stretch; mouse is canonical.  
**Single player · narrative-driven · no multiplayer**  
**Vertical slice:** living room + kitchen, Day 1–2, cooking minigame, radio, save/load.

This document is the commercial north star. If a feature is not in here, it is not in the game unless it earns a dated entry in `DECISIONS.md`.

---

## 1. Pitch

You are alone in a prepper cabin on Black Spruce Lake, fourteen miles outside the fictional town of Holt, Minnesota. Pine forest, a dock, a radio that still plays ads for bait shops and church bake sales. Overseas, a virus is becoming a story. Then a bulletin. Then a voice you know does not come back from a commercial break.

**The Lake Cabin** is a fully 2D, illustrated, first-person point-and-click game about the week the world remains ordinary for slightly too long. You cook, keep the stove warm, tune the dial, and decide — not in a climax menu, but in a hundred small allocations of time, food, trust, and attention — whether to stay, to open the door, or to leave the lake behind.

Horror is not a monster in the hallway. Horror is the weather forecast still running after the cities have stopped answering.

---

## 2. Design pillars

1. **One physical place.** Rooms are connected viewpoints of a real cabin, not a menu graph. Returning to a room restores object state. The radio keeps talking in the next room, muffled through the wall.
2. **The radio is a character.** Believable programming first: weather, farm report, callers, ads, banter, music beds. Deterioration is the subtraction of familiar voices, not a genre-shift to “horror radio.”
3. **Time is the scarce resource.** Four slots a day. Optional activities. No chore simulator. What you skip is a choice.
4. **Uncertainty over lore dumps.** The outbreak is never fully explained. Information arrives through fallible humans, failing institutions, and silence.
5. **Endings are a ledger, not a dialogue wheel.** Hidden variables (preparation, trust, humanity, awareness, isolation) resolve the finale. There is no single “choose your ending” prompt.
6. **Illustrated stillness.** Hand-painted graphic-novel frames. Mouse-look pan, click to move, close-ups for interaction. No 3D, no pixel art, no side-scrolling.

---

## 3. Target audience

| Segment | Why they buy |
| --- | --- |
| 25–45 narrative-horror players | Slow dread, radios, isolation, “I lived in that mood for a week” |
| Fans of illustrated / graphic-novel games | Distinct look; screenshot-friendly Steam page |
| Streamers who talk over quiet games | Radio gives them a second performer in the room; chat argues about whether to stay |
| Midwest / rural players | Specific place, not generic cabin; weather and work talk that sounds right |
| Short-premium buyers | One evening, one weekend replay for another ending |

**Content rating target:** T / PEGI 16. Isolation, implied mass death, psychological distress, mild language. No gore spectacle, no jump-scare campaign.

**Not for:** action-horror fans, management-sim min-maxers, players who need a combat loop.

---

## 4. Comparable titles (comps)

| Title | Steal | Do not steal |
| --- | --- | --- |
| *No, I'm Not a Human* | Illustrated stills, door as moral device, waiting as tension | Visitor-at-the-door as the whole game (ours is the cabin *before* that pressure peaks) |
| *NORCO* | Graphic-novel 2D, regional voice, melancholy |
| *Kentucky Route Zero* | Radio as place, ordinary talk as poetry | Magical realism as the default register |
| *The Stillness of the Wind* | Daily loop, aging of a place | Farming chores |
| *Papers, Please* | Systems as morality (hidden vars) | Arcade rigidity |
| *Pentiment* | Painterly 2D, text as craft | Historical mystery plot engine |
| *Signalis* / *Silent Hill* (tone only) | Dread in domestic space | Combat, puzzles-for-puzzles |
| *Oxenfree* | Radio as supernatural channel | Teen dialogue cadence |

**Positioning line (Steam):** *A painted Minnesota cabin. A radio that still plays the farm report. A country that is getting quieter.*

---

## 5. Price, length, commercial shape

| Knob | Decision |
| --- | --- |
| Price | **$14.99** launch. $12.99 intro week optional. No Early Access unless art pipeline slips past vertical-slice plus full Day 1–7. |
| Length | **5–8 hours** first playthrough (about **18 in-game days**, not a 40-day sim). Replay **2–3 hours** once you know the radio beats. |
| Endings | 4 fully directed endings + 3 threshold variants (see §9). |
| Monetization | Premium one-time purchase. **No DLC planned at launch.** Soundtrack / radio-play album is the only honest add-on later. |
| Deluxe | Not at 1.0. Do not ship a $25 bundle with nothing in it. |

**Why $14.99:** Matches short premium narrative horror (*Immortal Life*-adjacent length, *NINAH*-adjacent intensity). Under $20 reduces review-bomb risk on “too short.” Over $10 signals this is not an asset-flip cabin walker.

---

## 6. Player fantasy and protagonist

Second-person UI (“the kettle clicks”). First-person journal.

The player character is unnamed in UI, referred to in notes as **you**. Backstory, locked:

- Bought the Holt cabin two winters ago after leaving a logistics job in the Twin Cities.
- Prepper in the practical sense: canned food, a woodstove, a decent radio, not a bunker manifesto.
- Came up “for a few weeks” when the overseas news got ugly. Told one person in the Cities they’d check in.
- Not a conspiracy believer. That makes the later transmissions more dangerous — you *want* an official voice to be right.

We never show a walking sprite of the player. Hands may appear in close-ups (radio knob, skillet).

---

## 7. Setting

**Place:** Cabin on **Black Spruce Lake**, 14 miles of dirt and county road from **Holt, MN** (fictional; St. Louis County-ish, north of Duluth, south of the Boundary Waters feeling).

**Spaces (full game):** living room, kitchen, bedroom, workshop/storage, front porch, yard, dock, nearby woods. Vertical slice ships living room + kitchen; other rooms exist in data as locked/unbuilt with door copy.

**Time of year:** Late November into December. Freeze-up. The lake is the clock.

**The virus:** Overseas origin, never named in design docs that could leak into VO. Symptoms hinted, never listed as a Wikipedia box: fever, confusion, people walking toward lights and crowds, cold making it worse *or* better depending on which liar you believe. **Do not explain it.** Do not add a lab level.

---

## 8. Core loop

### Day structure (4 slots)

`Morning → Afternoon → Evening → Night`

| Slot | Default texture of the day |
| --- | --- |
| Morning | Wake, weather, **morning radio**, coffee/breakfast, take stock |
| Afternoon | One optional activity (cook, fish, wood, walk, help, scavenge later) **or** rest / listen / journal |
| Evening | Broadcasts, TV-as-radio (later), inventory, cabin security |
| Night | Secure, journal, sleep. Sleep **always** advances the calendar day. |

**Action economy:** Most verbs cost **one slot**. Walking between rooms does **not**. Listening to the radio does **not** (it layers under other actions). Sleep from Evening or Night; sleeping from Afternoon is allowed (skip remaining slots, slight morale hit: “You lost the day”).

**The loop in one sentence:** Hear the world on the radio, spend a slot keeping yourself human, watch the cabin get colder, go to bed not knowing who will still be on the air tomorrow.

---

## 9. Systems (summary)

Full technical list lives in `SYSTEMS_AND_ASSETS.md`. Design intent:

| System | Player-facing job |
| --- | --- |
| Room / viewpoint | Feel like a cabin, not a UI |
| Interaction hotspots | Click what a person would touch |
| Time | Make choices expensive |
| Broadcasts | Story + attachment to voices |
| Inventory | 8 slots, food and supplies; not a warehouse |
| Resources | **Hunger, warmth, morale** (visible). Hidden vars (not visible) |
| Cooking | The only real minigame in v1. Meals move hunger *and* morale |
| Story / flags | Quiet state machine, no quest compass |
| Save / load | Single slot JSON, Steam Cloud later |
| Audio | Radio continues muffled; beds and static are first-class |

**Visible meters** are domestic, not RPG: a body that gets cold and a mind that gets thin.

**Hidden variables** (0–100, never shown as numbers):

| ID | Increased by | Decreased by | Pulls which ending |
| --- | --- | --- | --- |
| `preparation` | Stored food, wood, sealed cabin, cooked meals, inventory discipline | Waste, burnt food, skipped maintenance | Cabin winter survival |
| `trust` | Obeying official EAS, tuning official stations, believing “stay home” | Listening to distress / conspiracy, ignoring curfews | False-signal ending if trust attaches to the *wrong* voice |
| `humanity` | Helping callers/survivors (later), sharing food, answering the door kindly | Refusing aid, turning people away, hoarding past need | Community ending |
| `awareness` | Cross-checking stations, notes in journal, noticing silences, dock/woods events | Only consuming one station, sleeping through evening news | Exodus / secret-threshold |
| `isolation` | Not leaving, not answering, covering windows | Walks, visitors, leaving for Holt | Ghost cabin (alive, gone) |

Death is not a slap: freeze, starve, or a late-game risk if you trust a bad meet. Game over screens are quiet and specific.

---

## 10. Endings (resolved, not chosen)

Resolved at **Day 18** (or earlier on death). Weights in `StoryManager`. No end-card multiple choice.

1. **Stay the winter** — High `preparation`, moderate isolation, cabin holds. Lonely, alive, radio mostly dead. The lake freezes clean.
2. **A small community** — High `humanity`, enough `preparation` to feed more than one. The porch becomes a threshold, not a wall.
3. **Leave the lake** — High `awareness`, not max isolation. You go toward a rumor of safety that is at least geographically real.
4. **The good voice** — High `trust` pointed at a **suspicious transmission** (station 107.1 / night skip). You follow it. This is the trap ending. It should feel like relief until it doesn’t.
5. **Minnesota winter** — `warmth` collapse or food gone. You do not wake. Snow on the windowsill in the last frame.
6. **Total isolation** — Alive, max `isolation`, low `humanity`. The cabin is perfect and you are not in it anymore, not really.
7. **Something in the water / the outbreak** — High `awareness` + specific flags (`heard_skip_gap`, `dock_lights`, `names_match`). You do not get a TED talk. You get one image and a radio that says your county name wrong.

**Rule:** If two endings qualify, highest weighted score wins; ties break toward the darker of the two. Players should argue online, not decode a wiki flowchart on day one.

---

## 11. Tone and writing bible (short)

- **Register:** Midwest quiet. People apologize before they panic.
- **Humor:** Ads and Mike’s bits, then the same bits with nobody laughing. Never averted-joke horror.
- **Violence:** Off-mic. A caller who does not finish. A list of cancelled games.
- **Profanity:** Rare, earned, mostly from Roy’s night callers.
- **Music:** Diegetic first (the Pine’s beds, a hymn on Sunday). Score only when the radio is off and the cabin is doing the talking.
- **You do not wink at COVID.** This is not a memoir and not a parody. Steal *pacing* of ordinary news, not headlines.

Recurring voices (see `FIRST_7_DAYS.md` and `data/speakers.json`):

- **Mike “Mornin’ Mike” Callahan** — WXMN 92.3 *The Pine*. Warm gravel, board-op **Lina** in his ear.
- **Diane Hart** — WLKE 94.7 *Northland News*. Precise, county-fair serious.
- **Chip Novak** — weather. NOAA cadence even when he’s on Mike’s show.
- **Roy Kessler** — 103.9 *Late Line*. Night call-in. Lets people go on too long.
- Callers who must be missed when gone: **Jan (Two Harbors)**, **Tom (retired DNR)**, **Ruth (Ely)**.

---

## 12. Art direction (player-facing)

Hand-painted / gouache-and-ink graphic novel. Fixed cameras, wide interiors for pan. Palette: sap green, lamp black, lake iron-blue, wood umber, interior tungsten. Night is a **lighting pass of the same architecture**, not a rearranged room. Full bible: `CABIN_LAYOUT.md`.

**Hard no:** 3D, low-poly, photogrammetry, pixel art, side-scroller locomotion, floating UI that replaces the cabin.

---

## 13. Steam page and streamer hooks

**Capsule fantasy:** cabin window + frozen lake + a radio needle.

**Trailer structure (90s):** 20s peaceful (coffee, walleye, Mike’s bit) → 20s ordinary news overseas → 20s callers, empty grocery mention, Chip’s hard freeze → 20s stations going thin, one familiar intro that does not resolve → title.

**Store tags:** Psychological Horror, Point & Click, Narrative, 2D, Atmospheric, Exploration, Choices Matter, Survival, Story Rich, Singleplayer.

**Streamer appeal (designed, not hoped):**

- Radio is content even when the player is quiet.
- Chat will split Stay / Help / Leave without a prompt.
- Cooking close-up is clip-friendly and short.
- “The DJ didn’t come back” is a clip title.

**Wishlist beat:** vertical slice GIF of pan → kitchen door fade → skillet sizzle → radio needle through static into Mike.

**Review-bomb insurance:** honest 6-hour length on the page; “illustrated 2D” in the first sentence so 3D survival fans bounce before they buy.

---

## 14. Vertical slice (this repo)

In-engine, playable:

- Living room and kitchen, panoramic mouse pan, data-driven hotspots.
- Fade transitions, object state kept.
- Radio close-up: tuning, static, station lock, subtitles, placeholder VO, muffled when you leave.
- Cooking close-up: 4 recipes, heat, doneness, plate, hunger/morale.
- Inventory (8), hunger / warmth / morale, day slots, sleep to Day 2+.
- Broadcasts for Day 1–2 (and data for 3–7).
- Main menu New / Continue / Quit, pause, JSON save in `user://`.

Out of slice (documented, not built): other rooms, TV, fishing, visitors, full 18-day script, endings, real VO, real paintings.

---

## 15. Success criteria (1.0)

- A stranger can play Day 1 without a tutorial dump (hotspot hover is the tutorial).
- At least three people on a playtest independently mention a radio voice by name.
- Two different endings reachable without a walkthrough in the same week of content.
- Steam page screenshots look like a graphic novel, not an engine demo.

If a system does not serve those, cut it (`SCOPE_CUTS.md`).
