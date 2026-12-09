#!/usr/bin/env python3
"""Generate data JSON, placeholder audio, cursors. Art comes from the painted pack."""
from __future__ import annotations

import json
import math
import random
import struct
import wave
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def write_json(path: Path, data) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")


def write_png(path: Path, w: int, h: int, rgba_fn) -> None:
    raw = bytearray()
    for y in range(h):
        raw.append(0)
        for x in range(w):
            r, g, b, a = rgba_fn(x, y)
            raw.extend((r, g, b, a))

    def chunk(tag: bytes, data: bytes) -> bytes:
        crc = zlib.crc32(tag + data) & 0xFFFFFFFF
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", crc)

    ihdr = struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)
    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", zlib.compress(bytes(raw), 9)) + chunk(b"IEND", b"")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(png)


def write_wav(path: Path, samples, rate=22050) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "w") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(rate)
        frames = b"".join(struct.pack("<h", max(-32767, min(32767, int(s)))) for s in samples)
        w.writeframes(frames)


def tone(freq, dur, rate=22050, vol=0.25, noise=0.04):
    n = int(rate * dur)
    out = []
    for i in range(n):
        t = i / rate
        env = min(1.0, t * 25) * min(1.0, (dur - t) * 8)
        s = math.sin(2 * math.pi * freq * t) * 0.7 + math.sin(2 * math.pi * freq * 2.02 * t) * 0.2
        s += (random.random() * 2 - 1) * noise
        out.append(s * env * vol * 32767)
    return out


def noise_loop(dur=2.0, rate=22050, vol=0.18, hp=False):
    n = int(rate * dur)
    out = []
    prev = 0.0
    for _ in range(n):
        v = random.random() * 2 - 1
        if hp:
            v = v - prev
            prev = v
        out.append(v * vol * 32767)
    return out


def click(rate=22050):
    return [((random.random() * 2 - 1) * math.exp(-i / 80.0)) * 0.4 * 32767 for i in range(int(rate * 0.08))]


def data_files() -> None:
    write_json(
        ROOT / "data/rooms.json",
        {
            "living_room": {
                "display_name": "Living Room",
                "art_id": "living_room",
                "panorama": [2781, 1152],
                "actions": {
                    "kitchen_doorway": {"type": "goto", "target": "kitchen", "label": "Kitchen"},
                    "radio": {"type": "closeup", "target": "radio", "label": "Radio"},
                    "window": {"type": "examine", "label": "Lake window"},
                    "armchair": {"type": "sleep", "label": "Armchair"},
                    "wood_stove": {"type": "examine", "label": "Wood stove"},
                    "front_door": {"type": "examine", "label": "Front door"},
                    "tv": {"type": "examine", "label": "Television"},
                    "couch": {"type": "examine", "label": "Couch"},
                    "bookshelf": {"type": "examine", "label": "Bookshelf"},
                    "first_aid_kit": {"type": "examine", "label": "First aid"},
                    "firewood": {"type": "examine", "label": "Firewood"},
                    "side_table": {"type": "examine", "label": "Side table"},
                    "lantern_table": {"type": "examine", "label": "Lantern"},
                    "coat_hooks": {"type": "examine", "label": "Coats"},
                    "gun_rack": {"type": "examine", "label": "Gun rack"},
                    "tv_stand": {"type": "examine", "label": "TV stand"},
                    "stove_pipe": {"type": "examine", "label": "Stove pipe"},
                    "wall_lantern": {"type": "examine", "label": "Wall lantern"},
                },
            },
            "kitchen": {
                "display_name": "Kitchen",
                "art_id": "kitchen",
                "panorama": [2781, 1152],
                "actions": {
                    "living_room_doorway": {"type": "goto", "target": "living_room", "label": "Living room"},
                    "range_stove": {"type": "closeup", "target": "cooking", "label": "Stove"},
                    "skillet": {"type": "closeup", "target": "cooking", "label": "Skillet"},
                    "porch_door": {"type": "examine", "label": "Back porch"},
                    "sink": {"type": "examine", "label": "Sink"},
                    "window": {"type": "examine", "label": "Woods window"},
                    "pantry": {"type": "examine", "label": "Pantry"},
                    "first_aid_kit": {"type": "examine", "label": "First aid"},
                    "lantern": {"type": "examine", "label": "Lantern"},
                    "counter": {"type": "examine", "label": "Counter"},
                    "hanging_pans": {"type": "examine", "label": "Pans"},
                    "wall_lantern": {"type": "examine", "label": "Wall lantern"},
                },
            },
        },
    )
    write_json(
        ROOT / "data/stations.json",
        {
            "stations": [
                {"id": "EAS", "freq": 88.5, "window": 0.16, "name": "88.5 National / EAS"},
                {"id": "WXMN", "freq": 92.3, "window": 0.18, "name": "92.3 The Pine"},
                {"id": "WLKE", "freq": 94.7, "window": 0.16, "name": "94.7 Northland News"},
                {"id": "NOAA", "freq": 97.1, "window": 0.14, "name": "97.1 Weather"},
                {"id": "KWLT", "freq": 101.5, "window": 0.16, "name": "101.5 The Holt"},
                {"id": "LATELINE", "freq": 103.9, "window": 0.16, "name": "103.9 Late Line"},
                {"id": "SKIP", "freq": 107.1, "window": 0.12, "name": "107.1"},
            ]
        },
    )
    write_json(
        ROOT / "data/speakers.json",
        {
            "mike": {"name": "Mornin' Mike", "pitch": 180},
            "lina": {"name": "Lina", "pitch": 260},
            "diane": {"name": "Diane Hart", "pitch": 220},
            "chip": {"name": "Chip Novak", "pitch": 160},
            "roy": {"name": "Roy Kessler", "pitch": 140},
            "jan": {"name": "Jan", "pitch": 240},
            "tom": {"name": "Tom", "pitch": 130},
            "ruth": {"name": "Ruth", "pitch": 210},
            "ad_spot": {"name": "Ad", "pitch": 300},
            "eas": {"name": "EAS", "pitch": 880},
            "national": {"name": "Network", "pitch": 190},
            "announcer": {"name": "Station ID", "pitch": 170},
        },
    )
    items = {
        "eggs": {
            "name": "Eggs",
            "ingredient": True,
            "cook_time": 6.0,
            "icon": "res://art/items/eggs.png",
            "examine": "A carton. Still cold from the ride up.",
            "colors": {"raw": "#F4E4C1", "cooked": "#E7C04A", "burnt": "#3A2414"},
        },
        "bacon": {
            "name": "Bacon",
            "ingredient": True,
            "cook_time": 7.0,
            "icon": "res://art/items/bacon.png",
            "examine": "Thick-cut. You told yourself it was for morale.",
            "colors": {"raw": "#E8A09A", "cooked": "#C45A32", "burnt": "#2B1810"},
        },
        "beans": {
            "name": "Beans",
            "ingredient": True,
            "cook_time": 8.0,
            "icon": "res://art/items/beans.png",
            "examine": "A dented can. The label still wants to be cheerful.",
            "colors": {"raw": "#8B5A2B", "cooked": "#6B3B16", "burnt": "#1A1008"},
        },
        "potato": {
            "name": "Potato",
            "ingredient": True,
            "cook_time": 8.5,
            "icon": "res://art/items/potato.png",
            "examine": "Dirt still in the eyes. Holt Co-op.",
            "colors": {"raw": "#D8C48A", "cooked": "#E0B24A", "burnt": "#2A1C10"},
        },
        "walleye": {
            "name": "Walleye",
            "ingredient": True,
            "cook_time": 7.5,
            "icon": "res://art/items/walleye.png",
            "examine": "A fillet from yesterday's luck. Eat it while it's still a story.",
            "colors": {"raw": "#E8D8C8", "cooked": "#D4A056", "burnt": "#24180E"},
        },
        "coffee_grounds": {
            "name": "Coffee",
            "ingredient": True,
            "cook_time": 5.0,
            "icon": "res://art/items/coffee_grounds.png",
            "examine": "The last decent ritual.",
            "colors": {"raw": "#5A3A22", "cooked": "#3D2414", "burnt": "#140C08"},
        },
        "onion": {
            "name": "Onion",
            "ingredient": True,
            "cook_time": 6.0,
            "icon": "res://art/items/onion.png",
            "examine": "It will make you cry before the news does.",
            "colors": {"raw": "#E8D0A8", "cooked": "#D4A060", "burnt": "#2A1A10"},
        },
        "matches": {
            "name": "Matches",
            "ingredient": False,
            "icon": "res://art/items/matches.png",
            "examine": "Strike-anywhere. You count them like a superstition.",
        },
        "skillet": {"name": "Skillet", "ingredient": False, "icon": "res://art/items/skillet.png"},
        "pot": {"name": "Pot", "ingredient": False, "icon": "res://art/items/pot.png"},
    }
    write_json(ROOT / "data/items.json", items)
    write_json(
        ROOT / "data/recipes.json",
        {
            "eggs_and_bacon": {
                "name": "Eggs & Bacon",
                "station": "skillet",
                "ingredients": ["eggs", "bacon"],
                "hunger": 38,
                "morale": 10,
                "warmth": 4,
                "smell": "The cabin smells like a diner that hasn't closed.",
            },
            "beans_and_potatoes": {
                "name": "Beans & Potatoes",
                "station": "pot",
                "ingredients": ["beans", "potato"],
                "hunger": 42,
                "morale": 6,
                "warmth": 8,
                "smell": "Starch and patience.",
            },
            "fried_walleye": {
                "name": "Fried Walleye",
                "station": "skillet",
                "ingredients": ["walleye"],
                "hunger": 36,
                "morale": 14,
                "warmth": 3,
                "smell": "Lake and butter. You almost smile.",
            },
            "coffee": {
                "name": "Coffee",
                "station": "pot",
                "ingredients": ["coffee_grounds"],
                "hunger": 6,
                "morale": 12,
                "warmth": 10,
                "smell": "Bitter and kind.",
            },
        },
    )
    write_json(
        ROOT / "data/examines.json",
        {
            "living_room/window": {
                "default": "Black Spruce Lake, the color of dishwater steel. The dock is a dark line.",
                "day:1": "Grey water. A few ducks that haven't read the forecast.",
                "day:2": "Fewer birds. The edge of the lake looks sugared.",
                "day:5": "The birds that were on the pane yesterday are not.",
                "day:7": "A skin of ice. It looks walkable. Chip would hate you for thinking it.",
            },
            "living_room/radio": {"default": "Wood cabinet, analog needle, two honest knobs. Company."},
            "living_room/wood_stove": {"default": "Cast iron. It will matter more next week."},
            "living_room/front_door": {
                "default": "The yard and the road to Holt. Not in this build. You can still go to bed."
            },
            "living_room/armchair": {"default": "Worn. If it's late enough, you can sleep here."},
            "living_room/tv": {"default": "A CRT with a dark glass. Snow later. Not tonight's job."},
            "living_room/couch": {"default": "Leather that remembers other winters."},
            "living_room/bookshelf": {"default": "Manuals, a hymnal, canned knowledge."},
            "living_room/first_aid_kit": {"default": "Red box. You hope it stays decorative."},
            "living_room/firewood": {"default": "A stack with an opinion about January."},
            "living_room/kitchen_doorway": {"default": "The kitchen. Coffee lives there."},
            "living_room/coat_hooks": {"default": "Your coat. Boots below, drying from a life you just stepped out of."},
            "living_room/gun_rack": {"default": "You don't need it for this story. That's the point."},
            "living_room/lantern_table": {"default": "A lantern that still believes in evenings."},
            "living_room/side_table": {"default": "The radio's furniture. Don't move it."},
            "living_room/wall_lantern": {"default": "A small warm lie against the logs."},
            "living_room/stove_pipe": {"default": "Black pipe into the beams. It ticks when it's working."},
            "living_room/tv_stand": {"default": "Scratched wood. Magazines nobody will update."},
            "kitchen/range_stove": {"default": "White enamel, four burners. This is how you stay a person."},
            "kitchen/skillet": {"default": "Cast iron. It wants something."},
            "kitchen/sink": {"default": "Well water. For coffee it is implied."},
            "kitchen/window": {
                "default": "Pines packed like a crowd that isn't talking.",
                "day:2": "The treeline is a darker green today.",
                "day:5": "No birds on the feeder you don't have.",
            },
            "kitchen/pantry": {"default": "Cans with dates you checked twice."},
            "kitchen/porch_door": {"default": "Generator country. Not a minigame. Just a door you aren't opening yet."},
            "kitchen/living_room_doorway": {"default": "Back to the lake window and the radio."},
            "kitchen/first_aid_kit": {"default": "Another red box. Redundancy is a love language."},
            "kitchen/lantern": {"default": "The kitchen's private sun."},
            "kitchen/counter": {"default": "Knife marks from someone who cooked like they meant it."},
            "kitchen/hanging_pans": {"default": "They knock in a wind you shouldn't feel indoors."},
            "kitchen/wall_lantern": {"default": "Warm iron, cold logs."},
        },
    )


def line(i, speaker, text, note, dur=4.6):
    return {"id": f"{i:02d}", "speaker": speaker, "text": text, "voice_note": note, "duration": dur}


MIKE = "Warm baritone, slight gravel, coffee, smile in the vowels. Northern Minnesota. Not a caricature."
LINA = "Close to the mic, dry, younger, not performing."
DIANE = "Mid alto, precise, county-fair serious."
CHIP = "Even, NOAA-adjacent, more interested in water than people."
ROY = "Tired tenor, night coffee, lets silence sit."
JAN = "60s, bright, church calendar brain."
TOM = "Slow, amused, knows ice."
RUTH = "Tight, worried, trying not to be."
AD = "Slightly too cheerful, small-market bright."


def broadcasts() -> None:
    progs = []

    def add(pid, station, day, slots, lines):
        progs.append({"id": pid, "station": station, "day": day, "slots": slots, "lines": lines})

    add(
        "d1_morning_wxmn",
        "WXMN",
        1,
        ["morning"],
        [
            line(1, "mike", "You're up with Mornin' Mike on 92-3 The Pine, coming to you from a double-wide of a studio on Main in Holt, where the coffee is already on its second life and so am I.", MIKE, 6.2),
            line(2, "mike", "Thursday. Deer rifles are still in the truck more than in the woods, which tells me the wind's got an opinion. Stick around — Chip's got your lake temps, Lina's got your farm report, and I've got a record that still thinks it's 1978.", MIKE, 7.4),
            line(3, "lina", "Farm report's in your headphones, Mike. And you left the lid off the cream.", LINA, 3.8),
            line(4, "mike", "That's called flavor, Lina. All right, Holt: Co-op's got a notice — propane's running on schedule. Northern Lights Cafe is doing the pancake supper Friday for the fire hall, seven bucks a head.", MIKE, 6.8),
            line(5, "ad_spot", "Holt's Bait and Tackle on County 4. Shiners, twisters, and a free county map if you pretend you're going to use it. If it's in the lake, it's on our wall. Except the old boot. That's Steve's.", AD, 6.0),
            line(6, "mike", "You're a poet, Steve. Here's a fiddle that doesn't ask anything of you.", MIKE, 3.6),
            line(7, "mike", "[instrumental: a short fiddle-and-guitar waltz, slightly worn vinyl]", MIKE, 4.0),
            line(8, "chip", "Chip Novak with your Northland weather. Overnight low twenty-two in Holt, twenty at the lake if you're actually listening from a dock, which you shouldn't be. Black Spruce is still open in the middle. Edge ice is decorative. Do not test it.", CHIP, 8.0),
            line(9, "mike", "Decorative. That's the meanest thing you've said all month and I respect it. Quick wire: health folks overseas are watching a flu they don't like the look of. Airports are doing the extra questions. It's a long way from County Road 16.", MIKE, 7.5),
            line(10, "mike", "If you're headed into Duluth for parts, leave a little early. This is Mike. The coffee is not.", MIKE, 4.2),
        ],
    )
    add(
        "d1_morning_wlke",
        "WLKE",
        1,
        ["morning"],
        [
            line(1, "diane", "Northland News. I'm Diane Hart. It is Thursday, November, and the school board in Holt has tabled the gym roof until January, which is a sentence I have now read three winters in a row.", DIANE, 6.5),
            line(2, "diane", "International: several countries are reporting a respiratory illness with unusual neurological symptoms. The CDC says the risk to the United States remains low. We will update you if that sentence changes.", DIANE, 6.8),
            line(3, "diane", "On the lakes: DNR asks anglers to stop driving on anything that looks like ice and isn't. Holt's food shelf is taking turkey week donations at the Lutheran church until five. Diane Hart, 94-7.", DIANE, 6.4),
        ],
    )
    add(
        "d1_morning_noaa",
        "NOAA",
        1,
        ["morning", "afternoon", "evening", "night"],
        [
            line(1, "chip", "Northland weather radio. Novak. Holt and Black Spruce. Today: cloudy, high near thirty-two. Wind five to ten from the northwest. Tonight: twenty-two. Freeze watch possible Tuesday. Recreational ice: none.", CHIP, 8.0),
        ],
    )
    add(
        "d1_afternoon_wxmn",
        "WXMN",
        1,
        ["afternoon"],
        [
            line(1, "announcer", "WXMN Holt, 92-3 The Pine.", "Legal ID, recorded.", 2.4),
            line(2, "mike", "Afternoon on The Pine. Mike's gone to stare at a sandwich. You're in the good hands of a stack of records and a board-op who will not talk to you.", MIKE, 5.2),
            line(3, "lina", "I might.", LINA, 1.4),
            line(4, "mike", "She might. If the fire hall needs dessert for Friday, Jan says bars, not store cookies. That's the news that matters.", MIKE, 5.0),
            line(5, "ad_spot", "Mesabi Fleet and Farm. Batteries, feed, and the wrench you will lose anyway. Ask for Dale. Dale is out. Ask for Dale's clipboard.", AD, 5.2),
        ],
    )
    add(
        "d1_evening_wlke",
        "WLKE",
        1,
        ["evening"],
        [
            line(1, "diane", "Northland News at six. Diane Hart. The overseas illness has a name in three languages and none of them are helpful. Two charter flights from Europe diverted for screening in New York. Minnesota: no local cases, no local panic, wash your hands like your aunt is watching.", DIANE, 8.2),
            line(2, "diane", "Holt City Council approved the plow contract. The cafe supper is still on. The lake does not care about any of this. Good night from 94-7.", DIANE, 5.2),
        ],
    )
    add(
        "d1_evening_lateline",
        "LATELINE",
        1,
        ["evening", "night"],
        [
            line(1, "roy", "Late Line. Roy Kessler. You're on if you can be kind for three minutes. That's the whole show.", ROY, 4.6),
            line(2, "jan", "Roy? It's Jan in Two Harbors. I just wanted the fire hall supper on the air again because people pretend they didn't hear it. And tell Mike the cream lid is a health issue.", JAN, 6.4),
            line(3, "roy", "I'll put it in the log, Jan. Anyone else: roads, ice, the thing on the news, your dog. Tom, I see you blinking.", ROY, 5.0),
            line(4, "tom", "Tell Chip 'decorative' is going on a shirt. Black Spruce had slush on the east cut this morning. Pretty. Stupid. I'm staying on my porch like a person with a brain.", TOM, 6.6),
            line(5, "roy", "A rare condition. Ruth, you there? … We'll try Ruth later. Here's a hymn the automation likes, and then I'll be here. I'm always here.", ROY, 6.0),
        ],
    )
    add(
        "d2_morning_wxmn",
        "WXMN",
        2,
        ["morning"],
        [
            line(1, "mike", "Mornin' Mike, 92-3 The Pine. Friday. If you're going to the fire hall supper, they want you at six, not six-forty-five with a story. Lina has already judged you.", MIKE, 6.2),
            line(2, "lina", "I have a list.", LINA, 1.5),
            line(3, "mike", "Chip says the freeze is no longer 'outlook.' It's walking this way in work boots. Get the pipes a blanket if you are the kind of person who has pipes.", MIKE, 6.0),
            line(4, "chip", "Morning. Nineteen in Holt at six. Wind fifteen. Black Spruce: edge ice an inch on the west, still garbage in the middle. Do not. High today twenty-five.", CHIP, 6.4),
            line(5, "mike", "Wire: CDC bumped that overseas thing to a travel advisory for two countries. Screening at the big airports. Diane will say it with the grown-up voice at noon.", MIKE, 6.2),
            line(6, "ad_spot", "Northern Lights Cafe. Coffee that has met a farm. Pancake supper tonight, fire hall, seven dollars. We will run out of sausage if you all pretend you weren't coming.", AD, 5.8),
            line(7, "mike", "[instrumental: steel guitar, warm, slightly too long]", MIKE, 3.8),
            line(8, "mike", "92-3 The Pine. If you're out on Black Spruce doing something Chip told you not to, at least take a rope. This is Mike.", MIKE, 5.0),
        ],
    )
    add(
        "d2_morning_wlke",
        "WLKE",
        2,
        ["morning"],
        [
            line(1, "diane", "Northland News. Diane Hart. The CDC has issued a travel advisory for two European countries following a cluster of cases with fever, disorientation, and what one hospital called 'unhelpful walking.' That is a quote. I did not write it.", DIANE, 8.0),
            line(2, "diane", "Risk to Minnesota: still called low. We are not low on caution. In Holt: the pancake supper proceeds. 53 south of town is glare ice in the shade until ten. I'm Diane Hart.", DIANE, 6.4),
        ],
    )
    add(
        "d2_evening_wlke",
        "WLKE",
        2,
        ["evening"],
        [
            line(1, "diane", "News at six. Three U.S. airports reported screened passengers with symptoms matching the overseas cluster. None in Minnesota. The state health department asked clinics to 'have a look at the PDF.' I have read the PDF. It is a PDF.", DIANE, 7.6),
            line(2, "diane", "Community: fire hall supper is full, which is a good problem. Church food shelf still wants the cans you were going to use for a recipe you will not make. Diane Hart, 94-7.", DIANE, 6.2),
        ],
    )
    add(
        "d2_evening_lateline",
        "LATELINE",
        2,
        ["evening", "night"],
        [
            line(1, "roy", "Late Line. Friday. If you went to the supper, drink water. If you didn't, don't lie to Jan.", ROY, 4.4),
            line(2, "jan", "They ran out of sausage, Roy. I said they would.", JAN, 2.8),
            line(3, "ruth", "Roy, it's Ruth in Ely. My sister in Minneapolis says her office sent a memo about 'voluntary remote' next week. That's not a Holt kind of memo. Should she cancel us for Sunday?", RUTH, 7.0),
            line(4, "roy", "I'm a man with a light and a phone, Ruth. Diane said low. Low is not nothing. If Sunday is a hug, maybe the hug can wait. I don't like saying that on the radio.", ROY, 6.4),
            line(5, "tom", "Ice on Black Spruce is still a liar. I walked the public access. Pretty. I turned around like I had a mother.", TOM, 5.4),
            line(6, "roy", "Good. Callers: keep it neighborly. The national stuff is allowed. The yelling is not.", ROY, 4.6),
        ],
    )
    add(
        "d3_morning_wxmn",
        "WXMN",
        3,
        ["morning"],
        [
            line(1, "mike", "Weekend Mike, 92-3. They want me to say the name of the thing and I keep saying 'the thing,' which is not journalism, Lina—", MIKE, 5.4),
            line(2, "lina", "Then read the line.", LINA, 1.6),
            line(3, "mike", "West Coast hospitals have confirmed cases that did not just get off a plane. That's inland. That's a different animal. Here's a song. I need a second.", MIKE, 6.2),
        ],
    )
    add(
        "d4_morning_wxmn",
        "WXMN",
        4,
        ["morning"],
        [
            line(1, "mike", "Sunday on The Pine. The Co-op asked me to say they're limiting yeast, bleach, and soup, and to thank you for not being dramatic. I am being dramatic. I'm a DJ.", MIKE, 7.0),
            line(2, "chip", "Hard freeze. Minus four overnight at the lake. Pipes. Pets. Decorative ice became real overnight: it did not, except where it did.", CHIP, 6.0),
        ],
    )
    add(
        "d5_morning_wxmn",
        "WXMN",
        5,
        ["morning"],
        [
            line(1, "mike", "Mornin'… Mike. Sorry. Lina's filling the hole with a look. Okay. The Pine. Chip first, because the rest of it is a pile.", MIKE, 5.8),
            line(2, "eas", "This is a test of the emergency alert system. This is only a test.", "Legal dead, not Hollywood. The two-tone lasts a half-second too long.", 4.5),
        ],
    )
    add(
        "d6_evening_lateline",
        "LATELINE",
        6,
        ["evening"],
        [
            line(1, "ruth", "She stopped answering at two. I'm sure it's a meeting. I'm sure.", RUTH, 4.2),
            line(2, "roy", "We are not yelling about the army. We are talking about your neighbor. If you cannot do that, the music can.", ROY, 5.0),
        ],
    )
    add(
        "d7_morning_wxmn",
        "WXMN",
        7,
        ["morning"],
        [
            line(1, "eas", "The Minnesota Department of Health has issued an advisory. Non-essential travel is discouraged.", "Legal dead.", 5.0),
            line(2, "mike", "92-3 The Pine. The fire hall bingo is off. The school concert is off. The pancake people did a good thing and now they should sit down. I'll be here in the morning. I will.", MIKE, 7.2),
        ],
    )

    bdir = ROOT / "data/broadcasts"
    bdir.mkdir(parents=True, exist_ok=True)
    ids = []
    for p in progs:
        write_json(bdir / f"{p['id']}.json", p)
        ids.append(p["id"])
        # one real per-line wav so the drop-in path is proven
        adir = ROOT / "audio/broadcasts" / p["id"]
        speakers = json.loads((ROOT / "data/speakers.json").read_text()) if (ROOT / "data/speakers.json").exists() else {}
        for ln in p["lines"][:2]:
            freq = speakers.get(ln["speaker"], {}).get("pitch", 180)
            write_wav(adir / f"{ln['id']}.wav", tone(freq, min(1.2, ln["duration"] * 0.25), vol=0.18))
    write_json(bdir / "index.json", ids)


def audio_and_cursors() -> None:
    sfx = ROOT / "audio/sfx"
    amb = ROOT / "audio/ambient"
    write_wav(sfx / "static_loop.wav", noise_loop(2.2, vol=0.16))
    write_wav(sfx / "sizzle_loop.wav", noise_loop(1.6, vol=0.12, hp=True))
    write_wav(sfx / "radio_click.wav", click())
    write_wav(sfx / "ui_click.wav", click())
    write_wav(sfx / "ui_hover.wav", tone(880, 0.05, vol=0.08, noise=0.01))
    write_wav(sfx / "fade_soft.wav", tone(110, 0.25, vol=0.08, noise=0.02))
    write_wav(sfx / "plate.wav", tone(420, 0.18, vol=0.2, noise=0.05))
    write_wav(sfx / "sleep.wav", tone(90, 0.6, vol=0.12, noise=0.03))
    write_wav(sfx / "fridge.wav", tone(140, 0.3, vol=0.1, noise=0.05))
    write_wav(amb / "cabin_hum.wav", tone(55, 2.5, vol=0.05, noise=0.08))
    pitches = {
        "mike": 180,
        "lina": 260,
        "diane": 220,
        "chip": 160,
        "roy": 140,
        "jan": 240,
        "tom": 130,
        "ruth": 210,
        "ad_spot": 300,
        "eas": 880,
        "national": 190,
        "announcer": 170,
    }
    for name, f in pitches.items():
        write_wav(sfx / f"voice_{name}.wav", tone(f, 0.55, vol=0.2, noise=0.06))

    def cursor(kind):
        def px(x, y):
            if kind == "arrow":
                if 4 <= x <= 8 and 4 <= y <= 24:
                    return (240, 230, 210, 255)
                if abs((y - 4) - (x - 4)) < 2 and y < 16:
                    return (240, 230, 210, 255)
            if kind == "hand":
                if 10 <= x <= 20 and 8 <= y <= 26:
                    return (240, 220, 180, 255)
            if kind == "grab":
                if (x - 16) ** 2 + (y - 16) ** 2 < 70:
                    return (220, 180, 120, 255)
            return (0, 0, 0, 0)

        write_png(ROOT / f"art/cursors/{kind}.png", 32, 32, px)

    cursor("arrow")
    cursor("hand")
    cursor("grab")

    def glow(x, y, w=128, h=128):
        cx, cy = w / 2, h / 2
        d = math.sqrt((x - cx) ** 2 + (y - cy) ** 2) / (w * 0.5)
        a = int(max(0, 1 - d) ** 2 * 180)
        return (255, 140, 40, a)

    write_png(ROOT / "art/fx/stove_glow.png", 128, 128, lambda x, y: glow(x, y))


if __name__ == "__main__":
    data_files()
    broadcasts()
    audio_and_cursors()
    print("content ok")
