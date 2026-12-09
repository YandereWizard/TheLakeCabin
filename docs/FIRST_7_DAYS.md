# First seven days — schedule, radio, and the cabin

Black Spruce Lake, late November. Day 1 is a Thursday in the fiction (Thanksgiving is next week and will be cancelled without a scene about it). Times of day are **slots**, not a clock.

Radio is written as **real programming**. Story lives in what gets dropped, not in a narrator.

In-engine slice plays **Day 1–2** from `data/broadcasts/`. Days 3–7 are authored here and sampled in data so VO and code can keep going without a rewrite.

Speaker IDs match `data/speakers.json`. Voice notes are for TTS/recording, not on-screen.

---

## Recurring people

| ID | Who | Where you meet them |
| --- | --- | --- |
| `mike` | Mornin’ Mike Callahan | 92.3 WXMN weekday mornings |
| `lina` | Lina, his board-op | Bleed on Mike’s mic, never a full show |
| `diane` | Diane Hart | 94.7 WLKE noon & evening news |
| `chip` | Chip Novak | Weather on 92.3 inserts + 97.1 NOAA |
| `roy` | Roy Kessler | 103.9 Late Line, evening/night |
| `jan` | Jan, Two Harbors | Roy, sometimes Mike’s call-ins |
| `tom` | Tom, retired DNR | Roy; ice and roads |
| `ruth` | Ruth, Ely | Roy; her sister in Minneapolis |
| `ad_spot` | Local ads | Holt’s Bait, Northern Lights Cafe, Co-op, Mesabi Fleet |
| `eas` | EAS | Tests, then not tests |
| `national` | Network | Occasional insert Diane tosses to |

If a voice is **late**, **thin**, or **gone**, that is the horror. Do not replace them with a creepypasta narrator.

---

## Station clock (ordinary)

| Slot | 92.3 The Pine | 94.7 Northland | 97.1 Weather | 101.5 The Holt | 103.9 Late Line |
| --- | --- | --- | --- | --- | --- |
| Morning | Mike, music, Chip, ads | Diane headlines, farm | Cycle | Classic country + ads | Off / simulcast thin |
| Afternoon | Music beds, ads, community | Repeat + legislature | Cycle | Same | Off |
| Evening | Softer music, no Mike | Diane at six | Cycle | Same, then sign-off | Roy live |
| Night | Automation / hymn Sunday | BBC-ish / quiet | Cycle | Dead air / legal ID | Roy until he quits |

---

# DAY 1 — Thursday. You arrived last night. The lake is still open in the middle.

**Weather:** Grey, 28°F, light wind off the water. Chip: “a hard freeze in the outlook, not tonight.”  
**Cabin:** Warm enough. Fridge humming. A mug from last night on the radio table.  
**Player beat:** Wake, coffee/eggs, learn the two rooms, hear that the world is still a place that runs ads.

### Activities
- Morning: radio + coffee/breakfast (cook). Take stock (examine fridge, pantry, windows).
- Afternoon: optional rest or cook a proper meal. No visitors. Dock is “too raw to walk” as copy only (room locked).
- Evening: Diane at six, maybe Roy. Secure nothing because nothing is wrong.
- Night: journal stub, sleep.

### Environment
Daylight is honest. Birds on the lake window. Night: one lamp, radio amber.

### Hidden var nudges
Cooking well → preparation, morale. Listening to more than one station → awareness +1. Sleeping through evening → awareness −1, isolation +1.

---

### Day 1 morning — 92.3 WXMN (broadcast `d1_morning_wxmn`)

**01 · mike**  
*Voice: Warm baritone, slight gravel, coffee, smile in the vowels. Northern Minnesota. Not a caricature.*  
You’re up with Mornin’ Mike on 92-3 The Pine, coming to you from a double-wide of a studio on Main in Holt, where the coffee is already on its second life and so am I.

**02 · mike**  
Thursday. Deer rifles are still in the truck more than in the woods, which tells me the wind’s got an opinion. Stick around — Chip’s got your lake temps, Lina’s got your farm report, and I’ve got a record that still thinks it’s 1978.

**03 · lina**  
*Voice: Close to the mic, dry, younger, not performing.*  
Farm report’s in your headphones, Mike. And you left the lid off the cream.

**04 · mike**  
That’s called flavor, Lina. All right, Holt: Co-op’s got a notice — propane’s running on schedule, no need to line up like it’s ninety-six. Northern Lights Cafe is doing the pancake supper Friday for the fire hall, seven bucks a head, kids under ten are a buck because Tom still thinks that’s money.

**05 · ad_spot**  
*Voice: Slightly too cheerful, small-market bright.*  
Holt’s Bait and Tackle on County 4. Shiners, twisters, and a free county map if you pretend you’re going to use it. If it’s in the lake, it’s on our wall. Except the old boot. That’s Steve’s.

**06 · mike**  
You’re a poet, Steve. Here’s a fiddle that doesn’t ask anything of you.

**07 · mike** *(music bed tag)*  
*[instrumental: a short fiddle-and-guitar waltz, slightly worn vinyl, 20 seconds of peace]*  
That’s the Pine. 92-3. Don’t go anywhere. Weather’s next and then a thing from the wire I will read because they pay us to.

**08 · chip**  
*Voice: Even, NOAA-adjacent, more interested in water than people.*  
Chip Novak with your Northland weather. Overnight low twenty-two in Holt, twenty at the lake if you’re actually listening from a dock, which you shouldn’t be. Light wind off the water, grey through afternoon. Outlook: a real freeze trying to build for early next week. Black Spruce is still open in the middle. Edge ice is decorative. Do not test it.

**09 · mike**  
Decorative. That’s the meanest thing you’ve said all month and I respect it. Quick wire: health folks overseas are watching a flu they don’t like the look of. Airports are doing the extra questions. It’s a long way from County Road 16. We’ll keep an ear on it. You’re on The Pine.

**10 · mike**  
If you’re headed into Duluth for parts, leave a little early. Construction on 53 is still pretending to be temporary. This is Mike. The coffee is not.

---

### Day 1 morning — 94.7 WLKE (`d1_morning_wlke`)

**01 · diane**  
*Voice: Mid alto, precise, county-fair serious.*  
Northland News. I’m Diane Hart. It is Thursday, November, and the school board in Holt has tabled the gym roof until January, which is a sentence I have now read three winters in a row.

**02 · diane**  
State Capitol: a transportation bill is still a transportation bill. The governor will be in Duluth next week for a port photo. International: several countries are reporting a respiratory illness with unusual neurological symptoms. The CDC says the risk to the United States remains low. We will update you if that sentence changes.

**03 · diane**  
On the lakes: DNR asks anglers to stop driving on anything that looks like ice and isn’t. A reminder that Holt’s food shelf is taking turkey week donations at the Lutheran church until five. Diane Hart, 94-7.

---

### Day 1 morning — 97.1 NOAA (`d1_morning_noaa`)

**01 · chip**  
Northland weather radio. Novak. Forecast for the Holt and Black Spruce region. Today: cloudy, high near thirty-two. Wind five to ten from the northwest. Tonight: twenty-two. Friday: more of Thursday. Freeze watch possible Tuesday. Hydrologic: lake still open at center. Recreational ice: none.

---

### Day 1 afternoon — 92.3 (`d1_afternoon_wxmn`)

**01 · mike**  
*[legal ID, recorded]* WXMN Holt, 92-3 The Pine.  
**02 · mike**  
Afternoon on The Pine. Mike’s gone to stare at a sandwich. You’re in the good hands of a stack of records and a board-op who will not talk to you.  
**03 · lina**  
I might.  
**04 · mike**  
She might. If the fire hall needs dessert for Friday, Jan says bars, not store cookies. That’s the news that matters.  
**05 · ad_spot**  
Mesabi Fleet and Farm. Batteries, feed, and the wrench you will lose anyway. Ask for Dale. Dale is out. Ask for Dale’s clipboard.

---

### Day 1 evening — 94.7 (`d1_evening_wlke`)

**01 · diane**  
Northland News at six. Diane Hart. The overseas illness has a name in three languages and none of them are helpful. Two charter flights from Europe diverted for screening in New York. Minnesota Department of Health: no local cases, no local panic, wash your hands like your aunt is watching.

**02 · diane**  
Holt City Council approved the plow contract. The cafe supper is still on. The lake does not care about any of this. Good night from 94-7.

---

### Day 1 evening — 103.9 Late Line (`d1_evening_lateline`)

**01 · roy**  
*Voice: Tired tenor, night coffee, lets silence sit.*  
Late Line. Roy Kessler. You’re on if you can be kind for three minutes. That’s the whole show.

**02 · jan**  
Roy? It’s Jan in Two Harbors. I just wanted the fire hall supper on the air again because people pretend they didn’t hear it. And tell Mike the cream lid is a health issue.

**03 · roy**  
I’ll put it in the log, Jan. Anyone else: roads, ice, the thing on the news, your dog. Tom, I see you blinking.

**04 · tom**  
*Voice: Slow, amused, knows ice.*  
Tell Chip “decorative” is going on a shirt. Black Spruce had slush on the east cut this morning. Pretty. Stupid. I’m staying on my porch like a person with a brain.

**05 · roy**  
A rare condition. Ruth, you there? … We’ll try Ruth later. Here’s a hymn the automation likes, and then I’ll be here. I’m always here.

---

# DAY 2 — Friday. Pancake supper in town. You are not in town.

**Weather:** Colder. 19°F morning. Wind. Edge ice thicker.  
**Cabin:** Windows weep. You want coffee more than you did.  
**Player beat:** Second meal. Radio still friendly. The wire story is longer. A caller asks if they should cancel Minneapolis.

### Activities
Morning radio + cook. Afternoon: optional second recipe (walleye if you want morale). Evening: Diane longer; Roy’s callers argue lightly. Night: sleep to Day 3 (slice may stop mattering after systems proof).

### Environment
Fewer birds in the window copy. Night modulate cooler.

### Hidden
Listen to Diane and Roy → awareness. Skip cooking → hunger + isolation.

---

### Day 2 morning — 92.3 (`d2_morning_wxmn`)

**01 · mike**  
Mornin’ Mike, 92-3 The Pine. Friday. If you’re going to the fire hall supper, they want you at six, not six-forty-five with a story. Lina has already judged you.

**02 · lina**  
I have a list.

**03 · mike**  
Chip says the freeze is no longer “outlook.” It’s walking this way in work boots. Get the pipes a blanket if you are the kind of person who has pipes. I am the kind of person who has a thermos and denial.

**04 · chip**  
Morning. Nineteen in Holt at six. Wind fifteen. Black Spruce: edge ice an inch on the west, still garbage in the middle. Do not. High today twenty-five. Snow dusting possible overnight. That’s the weather. It does not care about pancakes.

**05 · mike**  
The weather has never cared about pancakes and that’s why we live here. Wire: CDC bumped that overseas thing to a travel advisory for two countries. Screening at the big airports. Diane will say it with the grown-up voice at noon. If your cousin is flying home from “somewhere,” tell them to allow an hour and a form.

**06 · ad_spot**  
Northern Lights Cafe. Coffee that has met a farm. Pancake supper tonight, fire hall, seven dollars. We will run out of sausage if you all pretend you weren’t coming.

**07 · mike**  
Music now. Something with a steel guitar that thinks you’re still in the truck.

**08 · mike**  
*[instrumental: steel guitar, warm, slightly too long]*  
92-3 The Pine. If you’re out on Black Spruce doing something Chip told you not to, at least take a rope. This is Mike.

---

### Day 2 morning — 94.7 (`d2_morning_wlke`)

**01 · diane**  
Northland News. Diane Hart. The CDC has issued a travel advisory for two European countries following a cluster of cases with fever, disorientation, and what one hospital called “unhelpful walking.” That is a quote. I did not write it. Risk to Minnesota: still called low. We are not low on caution.

**02 · diane**  
In Holt: the pancake supper proceeds. The school roof remains a character in a longer story. A reminder that 53 south of town is glare ice in the shade until ten. I’m Diane Hart.

---

### Day 2 evening — 94.7 (`d2_evening_wlke`)

**01 · diane**  
News at six. Three U.S. airports reported screened passengers with symptoms matching the overseas cluster. None in Minnesota. The state health department asked clinics to “have a look at the PDF.” I have read the PDF. It is a PDF.

**02 · diane**  
Community: fire hall supper is full, which is a good problem. Church food shelf still wants the cans you were going to use for a recipe you will not make. Diane Hart, 94-7. We’ll be here.

---

### Day 2 evening — 103.9 (`d2_evening_lateline`)

**01 · roy**  
Late Line. Friday. If you went to the supper, drink water. If you didn’t, don’t lie to Jan.

**02 · jan**  
They ran out of sausage, Roy. I said they would.

**03 · ruth**  
*Voice: Tight, worried, trying not to be.*  
Roy, it’s Ruth in Ely. My sister in Minneapolis says her office sent a memo about “voluntary remote” next week. That’s not a Holt kind of memo. Should she cancel us for Sunday?

**04 · roy**  
I’m a man with a light and a phone, Ruth. Diane said low. Low is not nothing. If Sunday is a hug, maybe the hug can wait. I don’t like saying that on the radio.

**05 · tom**  
Ice on Black Spruce is still a liar. I walked the public access. Pretty. I turned around like I had a mother.

**06 · roy**  
Good. Callers: keep it neighborly. The national stuff is allowed. The yelling is not. I’ll be here after a song that is older than my truck.

---

# DAY 3 — Saturday. First U.S. cases that are not an airport anecdote.

**Weather:** 12°F. Wind. Dusting of snow that stays.  
**Radio:** Mike is on (weekend shorter). Joke about “unhelpful walking” that Lina does not laugh at. Diane is clipped. NOAA freeze warning.  
**Cabin:** Frost on the inside corners of the lake windows. Fireplace wants wood (examine only).  
**Beat:** You can still have a good breakfast. The world is slightly too interested in this.

### Sample lines (data stubs `d3_*`)

**mike:** Weekend Mike, 92-3. They want me to say the name of the thing and I keep saying “the thing,” which is not journalism, Lina—  
**lina:** Then read the line.  
**mike:** West Coast hospitals have confirmed cases that did not just get off a plane. That’s inland. That’s a different animal. Here’s a song. I need a second.

**diane:** California, then a suspected in Denver. Minnesota: none confirmed. The governor cancelled the Duluth port photo without cancelling the sentence about remaining calm.

**roy:** Ruth’s sister did cancel Sunday. Jan, the church is still doing coffee. Tom, the ice is still a liar. If you’re calling to tell me it’s the government, I will thank you and I will not put you on.

---

# DAY 4 — Sunday. Grocery mention. Duluth shelves “thin on the useful stuff.”

**Weather:** Hard cold. Chip is almost pleased. Lake making noise at night (ambient).  
**Radio:** Hymn on The Pine. Diane reads a Co-op statement: “limits on yeast, bleach, soup — thank you for not being dramatic.” Caller Tom: 53 had a run on gas.  
**Cabin:** You notice your own pantry like a math problem. Cooking beans & potatoes is the right mood.  
**Hidden:** If you cook and don’t waste → preparation. If you only hoard-examine → isolation.

**chip:** Freeze warning. Minus four overnight at the lake. Pipes. Pets. People who think decorative ice became real overnight: it did not, except where it did.

**jan:** We did coffee at church with fewer cups. I don’t know why I said that. Roy, tell people the food shelf is not a rumor.

---

# DAY 5 — Monday. Other states’ emergencies. Holt mayor: “no need to panic.” Mike is late two minutes.

**Weather:** Clear and cruel. Bright day, dead-looking yard (when yard exists).  
**Radio:** Mike’s intro starts after dead air. He does not joke. KWLT automation repeats an ad. A two-second hole on 92.3 before music.  
**Cabin:** `_late` is not on yet, but night tint cooler. Window: “the birds that were on the pane yesterday are not.”  
**Beat:** First silence that is wrong. Do not underline it with stingers.

**mike:** Mornin’… Mike. Sorry. Lina’s filling the hole with a look. Okay. The Pine. Chip first, because the rest of it is a pile.

**diane:** Three states have emergency declarations that are mostly about hospitals. The Holt mayor asked me to say we are fine and the supper leftovers went to the food shelf. I have said that.

**eas** *(test)*: This is a test of the emergency alert system. This is only a test. The two-tone lasts a half-second too long. Mike breathes into it.

---

# DAY 6 — Tuesday. Schools in the Cities closed. Checkpoint rumor on 35. Roy’s board lights up angry.

**Weather:** Snow that means it. Chip: travel not advised, which in Holt is a dare.  
**Radio:** Diane quotes a superintendent. Ruth cries one sentence and hates it. Tom is not on (he’s “checking a road”). Jan is on twice. National insert sounds like it is for a different country.  
**Cabin:** Evening broadcasts should be hard to skip. If the player sleeps early, they miss Tom’s absence.  
**Hidden:** Hearing Ruth → humanity +1. Ignoring Late Line three nights → isolation.

**diane:** Minneapolis–St. Paul schools closed “out of an abundance.” I have been asked not to editorialize on abundance. Highway Patrol says there are no checkpoints on 35. Two callers have told me they saw checkpoints on 35. Those two things can sit on the same desk.

**ruth:** She stopped answering at two. I’m sure it’s a meeting. I’m sure.

**roy:** We are not yelling about the army. We are talking about your neighbor. If you cannot do that, the music can.

---

# DAY 7 — Wednesday. EAS that is not a test. Mike quieter. Diane reads cancelled things like a school lunch menu.

**Weather:** The lake takes a skin. Not walkable. It looks walkable.  
**Radio:** EAS: state health, stay home if sick, hospitals “redirecting.” Mike comes back and just says names of lost community events. Lina does not speak. Chip’s weather is normal and that is worse. Late Line: Jan asks if anyone has heard from Tom. Nobody has, yet — he may just be off-road. Let the player hope.  
**Cabin:** Night living room should feel bigger. Radio muffled from kitchen is the companion.  
**Player:** Slice already taught verbs. Day 7 is the first time staying feels like a decision even without a prompt.

**eas:** The Minnesota Department of Health has issued an advisory. Non-essential travel is discouraged. If you are listening to this in a lake county, you are already where they want you. That last sentence is not in the copy. Diane notices. She does not ad-lib.

**mike:** 92-3 The Pine. The fire hall bingo is off. The school concert is off. The pancake people did a good thing and now they should sit down. I’ll be here in the morning. I will.

**jan:** Roy. Tom usually argues by now.

**roy:** …Yeah. If you’re up, call in. If you’re Tom, you owe Chip a shirt.

---

## After Day 7 (outline only)

Days 8–10: KWLT goes automation-only. Mike misses a morning; Lina reads a list. A skip on 107.1, two lines of breathing and a place-name.  
Days 11–14: Diane’s last clean newscast; then a substitute. Jan gone or whispering. Freeze-up complete. Optional porch note.  
Days 15–18: Ending ledger. Radio is mostly weather robot and the skip.

Do not write the secret in this document beyond: **the skip says the county name wrong.**

---

## Slice implementation map

| Day | In `data/broadcasts/` | In play |
| --- | --- | --- |
| 1 | morning/afternoon/evening WXMN, WLKE, NOAA, Late Line | yes |
| 2 | morning WXMN/WLKE, evening WLKE/Late Line | yes |
| 3–7 | sampled stubs (`d3_morning_wxmn`, etc.) | plays if you sleep forward |

Weather strings live in `TimeManager` / examines, not in a second calendar.
