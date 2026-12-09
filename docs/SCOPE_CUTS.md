# Scope cuts — The Lake Cabin

Solo commercial game. The fantasy is a 40-day radio novel with ten minigames. The shippable game is an **18-day illustrated cabin** with **one** real minigame and a radio that people remember.

Cuts below are **decisions**, not a backlog we feel guilty about.

---

## 1. Principle

If it does not (a) make the cabin feel physical, (b) make a radio voice missed, or (c) move a hidden variable, it is cut or flattened into examine-text.

---

## 2. Minigames (the proposed ten)

Owner already locked: **side activities optional; only COOKING is a minigame now; no generator/repair minigame.**

| # | Idea | Verdict | Why |
| --- | --- | --- | --- |
| 1 | **Cooking** | **CORE** | Hands in the cabin, hunger + morale, clip-friendly, one systems showcase |
| 2 | Fishing | **CUT as minigame** | Dock examine + slot spend later (“you bring back a walleye”). No timing bar, no fish fight |
| 3 | Chopping wood | **CUT as minigame** | Same: slot + wood count. QTE chopping reads as mobile filler |
| 4 | Generator / repair | **CUT** | Owner. Flavor examine + maybe a binary “fuel/no fuel” later |
| 5 | Lockpicking / boarding windows | **CUT** | Boarding is a single click + art overlay later, not a skillcheck |
| 6 | Radio repair / frequency puzzle | **CUT / merge** | Tuning **is** the radio toy. No solder minigame |
| 7 | First-aid | **CUT** | If injury exists, it’s a menu of items, not surgery |
| 8 | Hunting | **CUT** | Tone breaker; wildlife is sound and absence |
| 9 | Driving / map escape | **CUT as gameplay** | Exodus ending is a sequence of stills + radio, not a racer |
| 10 | Visitor interrogation (*NINAH* clone) | **CUT from 1.0 / maybe late** | Different game. Porch conversations can be **dialogue stills** without a lie-detector toy |

**Merged leftovers:** fishing, wood, walking the woods, listening to a full evening of radio — all are **optional slot actions** with results in text + inventory, not scenes with their own verbs.

---

## 3. Content cuts

| Temptation | Cut to | Reason |
| --- | --- | --- |
| 40 in-game days | **18 days** (Day 1–7 fully written; 8–18 outlined) | Radio quality > calendar length. Voices need to be missed, not forgotten |
| 8 fully paintable rooms at once | **2 rooms in slice; 8 in 1.0 but porch/yard/dock/woods can share lighting logic** | Art is the long pole |
| Multiple viewpoints per room | **1 pan + close-ups** | Two cameras per room doubles paint |
| Full TV video | **TV is a radio with a snow picture** | Video production is a second game |
| Named real towns / real stations | **Holt, Black Spruce Lake, invented calls** | Legal + writing freedom |
| Branching voiced for every line | **Linear scripts per day/slot/station** with small flag inserts | VO budget; AI TTS later still costs direction |
| Combat, guns, zombie siege | **None** | Wrong genre; also 10x animation |
| Crafting trees | **Cooking recipes only** | Inventory stays 8 slots |
| Multi-save slots | **One slot** in slice; three slots at 1.0 if trivial | |
| Controller polish | **Mouse first** | Point-and-click |
| Co-op / Twitch integration | **Never for 1.0** | |
| Procedural news | **Hand-authored broadcasts** | Believability is the product |
| Wildlife AI | **Ambience + painted birds that disappear** | |

---

## 4. Systems simplified (not cut)

- **Resources:** three visible (hunger, warmth, morale). Hidden vars are floats in `StoryManager`, not extra HUD.
- **Inventory:** 8 slots, stacks of 4, no weight, no durability.
- **Time:** 4 slots, not a ticking clock. No “real time while AFK.”
- **Temperature:** warmth meter + lighting pass; no Fahrenheit simulation, no pipe-freezing subsystem.
- **NPC visitors:** not in slice. If 1.0 includes them, they are **porch stills + dialogue**, one a night max, after Day 10.
- **Map:** none. Connections are doors.

---

## 5. What we will be tempted to add (say no unless dated in DECISIONS)

- A basement.
- A second lake cabin / neighbor plot.
- Phone minigame (there is no reliable cell; landline is story, not UI).
- Recipe book collectathon.
- New Game+ with a shotgun.

---

## 6. 1.0 still large — sequence the pain

Art order: living day → living night → kitchen day/night → radio close-up → cooking close-up → porch → bedroom → dock. Workshop and woods last.

Writing order: Day 1–7 radio (done in data) → Day 8–14 deterioration → Day 15–18 endings → journal stubs.

Engineering order: this vertical slice → remaining rooms as data → slot activities → visitors → ending resolver.

If the art pipeline is slow, **ship 12 days and 4 endings**, not 18 days of greybox. Length honesty on Steam matters more than the number 18.
