# My Summer Car (MSC): core gameplay loop, controls and survival systems

*Researcher #2 of 9. Compiled 20 December 2026. Scope: how play works minute to minute and across a whole run, and every player-level system (controls, interaction, needs, death, saving, time, HUD, first hours, difficulty). Car building, NPCs/jobs/economy, bugs, YouTube/modding and My Winter Car belong to other researchers and are touched only where needed.*

**How to read the sources**
- **[Primary]** = the developer's own words: the Steam store page, and the developer's patch notes posted on Steam news. Patch notes were read through Steam's public news feed for app 516750 ([feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)) and are cited as "Patch dd.mm.yyyy" (the post's own date).
- **[Community]** = fan wiki, Steam guides and forums, guide websites, YouTube. **[Press]** = journalism.
- The fan wiki (my-summer-car.fandom.com) refused automated reading (HTTP 402) during this research. Facts marked **"wiki, via search excerpt"** come from a search engine's excerpt of the named wiki page, not from reading the page itself, so treat them as a little less certain.
- Steam Community started rate-limiting (HTTP 429) late in the session, and the research team's shared web-search budget ran out. Some top Steam guides and YouTube pages therefore could not be read. Remaining holes are listed per section and in the final "Gaps" section.
- Direct quotes are kept to one short phrase. Everything else is paraphrased.

---

## 1. Premise, goals, story arc, ending and achievements

### Takeaway
You play a teenager left alone at the family home in rural Finland in summer 1995. The father's car, a Satsuma AMP, lies in hundreds of pieces, and the only stated goals are to build it, get it through inspection and then tune it, all while keeping yourself fed, rested and alive. No source describes a scripted story, quest log or ending. The run is a sandbox whose only formal checklist is 77 Steam achievements, and the achievement stats suggest most players never finish the car.

### Cited Findings
- **Store pitch [Primary]:** the store page sells it as a car owning, building, fixing, tuning and maintenance game and a "permadeath life survival simulator". You start with hundreds of loose parts and assemble both car and engine. The finished car can become a bass-boosted disco car, a rally car or a factory-stock restoration. It has to pass inspection to keep you out of police trouble. Food, drink and sleep are needed (sausages, beer and sleep are given as examples). Random paying jobs fund food, drink and fuel. — [Steam store](https://store.steampowered.com/app/516750/My_Summer_Car/)
- **Listed features [Primary]:** full assembly of 100+ parts, detailed driving and engine simulation, other cars and vehicles plus a boat, dozens of kilometres of dirt and paved roads with AI traffic, random paying jobs, a rally event, permanent death, sauna bathing, and steering-wheel and shifter support. — [Steam store](https://store.steampowered.com/app/516750/My_Summer_Car/)
- **Setting and character [Community/encyclopedic]:**
  - The game is set in the fictional Alivieska area around lake Peräjärvi, Finland, in summer 1995.
  - The player character is 18 or 19 years old (depending on start date) and is alone at the family home while his parents holiday in Tenerife.
  - The project car is the Satsuma AMP, modelled on the Datsun 100A. It starts fully disassembled, and the game gives no instructions on how to build it.
  - — [Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car)
- **"Dad's car" framing [Community]:** a guide site describes the setup as rebuilding your dad's old car while your parents are away. It notes the game has no GPS and no cell phone. — [Gamepressure guide index](https://www.gamepressure.com/my-summer-car)
- **Release history [Primary]:**
  - Early Access opened on 24 Oct 2016.
  - On 30 Dec 2024 the developer posted that the game was moving out of Early Access, that no major feature changes should be expected any more, and that the sequel My Winter Car was in active development. — [Patch 30.12.2024](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)
  - The store now lists the release date as 8 Jan 2025 (1.0). — [Steam store](https://store.steampowered.com/app/516750/My_Summer_Car/); [Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car)
- **Latest updates [Primary]:** the newest MSC developer posts in the feed are UPDATE 08.09.2025 and a "Minor bug fixes" post dated 21.09.2025. No later MSC news appeared in the feed when it was read on 20 Dec 2026. — [Steam news feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)
- **Developers:** Johannes Rojola ("ToplessGun") and Kaarina Rojola. — [Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car)
- **Languages [Primary]:** English is supported for interface and subtitles only. Finnish is the only language with full audio. — [Steam store](https://store.steampowered.com/app/516750/My_Summer_Car/)
- **Achievements [Primary]:**
  - Steam lists 77 achievements, but the global stats page shows only 26 of them publicly. — [Steam global achievements](https://steamcommunity.com/stats/516750/achievements)
  - Patch history: Patch 17.04.2017 added more achievements and gave permadeath-only ones their own icon style, Patch 29.05.2017 added "Feel Alive", and Patch 04.09.2017 added three more. — [Steam news feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)
- **The 26 visible achievements, with the share of Steam players who unlocked each (as shown 20 Dec 2026).** Descriptions are paraphrased. — [Steam global achievements](https://steamcommunity.com/stats/516750/achievements)

| Achievement | What it refers to (paraphrased) | Unlocked by |
|---|---|---|
| Proud to be mortal | dying for good (permadeath mode) | 73.8% |
| I am coward | playing without permanent death | 68.9% |
| Ultimate survivor | drinking your own urine | 51.9% |
| Party time | downing a bottle of booze quickly | 43.8% |
| And it is gone! | losing your save | 36.7% |
| It runs! | your car started for the first time | 35.9% |
| Jonne! | acting like a real Finnish Jonne (slang for a rowdy youth) | 33.6% |
| Poor people go away | money-related | 30.5% |
| A true hillbilly | grocery shopping in style | 30.5% |
| Case solved | 24 beers drunk | 29.4% |
| Welcome to Finland | first sauna | 25.6% |
| Finnish wedding | a traditional wedding state (heavy drinking implied) | 21.1% |
| Magic portal | waking with no memory (passing out) | 20.7% |
| 100 km | 100 km driven in the Satsuma | 19.2% |
| Golden steam | a smell joke, probably urine on the sauna stones (inferred) | 17.1% |
| An idiot | (unspecified) | 16.3% |
| Money well spent | consolation for a loss (gambling or lottery implied) | 15.4% |
| Grand Theft Teimo | stealing from the shopkeeper | 14.9% |
| Granny's little helper | helping Grandma | 14.9% |
| Responsible citizen | car passed inspection | 14.0% |
| Yeast festival | home brew | 13.5% |
| You have a new friend! | befriending a drunk | 12.6% |
| Bad Guy | serving jail time | 12.6% |
| Mr. Kilju | a good batch of kilju (home-made sugar wine) | 11.3% |
| Dakar rally | endurance driving (exact condition unclear) | 10.9% |
| You have a computer! | getting the computer working | 9.6% |

- **Deaths and achievements [Community]:** a 2020 beginner guide says some achievements require permadeath mode and several require dying in particular ways, so no single run can earn them all. — [SteamAH new-player tips, 29 Feb 2020](https://steamah.com/my-summer-car-new-players-tips-2020/); [Gameplay Tips, 4 Mar 2020](https://gameplay.tips/guides/6841-my-summer-car.html)
- **Wiki on "Magic portal" (wiki, via search excerpt):** it comes from passing out from drink. — [MSC wiki: Achievements](https://my-summer-car.fandom.com/wiki/Achievements?page=2)

### Inferences
- **No win state:** no source mentions an ending screen or story conclusion, and the developer said in Dec 2024 to expect no major new features. The "end" of a run is therefore self-chosen: a running car, a passed inspection, a rally win, or death.
- **Most players never finish the car:** about 36% of Steam players ever started the Satsuma's engine, about 19% drove it 100 km, and about 14% passed inspection. The headline goal is reached by a minority, which fits the game's reputation for difficulty.
- **Most players try both modes:** 73.8% unlocked "Proud to be mortal" and 68.9% unlocked "I am coward". If those unlock when a mode is chosen at new game (the descriptions suggest so; not confirmed), most players have played at least one game in each mode.

### Gaps
- The 51 hidden achievements and the exact unlock conditions could not be read. Steam lists 77 achievements, and 77 − 26 = 51 are assumed hidden.
- How the "18 or 19 depending on start date" age works (for example, a birthday chosen on the new-game licence) was not found.

---

## 2. Controls and interaction

### Takeaway
MSC is a first-person "hands" game with no inventory screen. You walk up to things, read a hover label, then grab, use or throw them with the mouse and a few keys. Small purchases go into a shopping bag, and bulky things are carried one at a time or moved by vehicle. Separate keys exist for comic body actions: urinate, swear, flip off, punch, push, hitchhike, smoke, wave. Most of the friction (one item at a time, hold-to-act, Finnish-only speech) is deliberate.

### Cited Findings

**Default on-foot key bindings.** The main list is a 2020 controls guide [Community], cross-checked against a guide site and patch notes. Keys can be rebound in the in-game settings menu.

| Action | Default | Notes | Source |
|---|---|---|---|
| Move | W A S D | | [GamePretty, 20 Apr 2020](https://gamepretty.com/my-summer-car-how-to-reset-controls-to-default/); [Gamepressure index](https://www.gamepressure.com/my-summer-car) |
| Jump | Space | | [GamePretty](https://gamepretty.com/my-summer-car-how-to-reset-controls-to-default/) |
| Sprint | Left Shift | Running was added after launch | [GamePretty](https://gamepretty.com/my-summer-car-how-to-reset-controls-to-default/); [Patch 28.10.2016](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json) |
| Crouch / lie down | C | | [GamePretty](https://gamepretty.com/my-summer-car-how-to-reset-controls-to-default/); [Gamepressure controls](https://www.gamepressure.com/my-summer-car/controls/zec80c) |
| Switch walking ↔ driving mode | Enter | You sit in the seat, then switch modes | [GamePretty](https://gamepretty.com/my-summer-car-how-to-reset-controls-to-default/); [Gamepressure index](https://www.gamepressure.com/my-summer-car) |
| Use / equip item | F | Used for: sleep on a bed, put on a helmet, pick up a cigarette pack, open the shopping bag, enter "use-item" mode with the sauna dipper | [GamePretty](https://gamepretty.com/my-summer-car-how-to-reset-controls-to-default/); [Gamepressure sleep](https://www.gamepressure.com/my-summer-car/how-to-sleep/z8c7e9); [Gamepressure sauna](https://www.gamepressure.com/my-summer-car/how-do-i-use-the-sauna/zec821) |
| Reach / lean left (grab far things) | Q | One guide notes Q can reach through objects and textures | [GamePretty](https://gamepretty.com/my-summer-car-how-to-reset-controls-to-default/); [Gamepressure index](https://www.gamepressure.com/my-summer-car) |
| Lean right | R | One Gamepressure page says R urinates, which conflicts with P below and is probably an error | [GamePretty](https://gamepretty.com/my-summer-car-how-to-reset-controls-to-default/); [Gamepressure attributes](https://www.gamepressure.com/my-summer-car/character-attributes/z1c7c4) |
| Hand mode | 1 | Normal grabbing and using | [Gamepressure index](https://www.gamepressure.com/my-summer-car); [MSC wiki: Ratchet set](https://my-summer-car.fandom.com/wiki/Ratchet_set) (via search excerpt) |
| Tool mode | 2 | Click a socket or spanner in the opened tool set to select it. The mouse wheel tightens and loosens bolts, and F on the ratchet flips its direction. | [MSC wiki: Ratchet set](https://my-summer-car.fandom.com/wiki/Ratchet_set) and [Settings menu](https://my-summer-car.fandom.com/wiki/Settings_menu) (via search excerpt) |
| Urinate | P | Aim with the mouse. Looking up while urinating means drinking it. | [GamePretty](https://gamepretty.com/my-summer-car-how-to-reset-controls-to-default/); [Gamepressure index](https://www.gamepressure.com/my-summer-car); [KosGames, 14 May 2023](https://kosgames.com/my-summer-car-all-player-attributes-guide-41236/) |
| Swear | N | Slowly lowers stress | [GamePretty](https://gamepretty.com/my-summer-car-how-to-reset-controls-to-default/); [KosGames](https://kosgames.com/my-summer-car-all-player-attributes-guide-41236/) |
| Punch / hit | H | | [GamePretty](https://gamepretty.com/my-summer-car-how-to-reset-controls-to-default/) |
| Push | J | | [GamePretty](https://gamepretty.com/my-summer-car-how-to-reset-controls-to-default/) |
| Flip off (middle finger) | M | | [GamePretty](https://gamepretty.com/my-summer-car-how-to-reset-controls-to-default/); [PCGamesN, 17 Nov 2016](https://www.pcgamesn.com/my-summer-car/my-summer-car-lets-play) |
| Hitchhike | O | | [GamePretty](https://gamepretty.com/my-summer-car-how-to-reset-controls-to-default/) |
| Smoke | I | You must be carrying a pack (F on the pack) | [GamePretty](https://gamepretty.com/my-summer-car-how-to-reset-controls-to-default/); [Gameplay Tips](https://gameplay.tips/guides/6841-my-summer-car.html) |
| "Drunk speech" / talk gestures | K | Patch 23.02.2018: K is used to agree in conversations. Patch 29.05.2020: holding K waves a hand. | [GamePretty](https://gamepretty.com/my-summer-car-how-to-reset-controls-to-default/); [Patches](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json) |
| HUD on/off | F2 | Also hides the crosshair since 13.03.2017 | [Patch 13.03.2017](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json); [KosGames](https://kosgames.com/my-summer-car-all-player-attributes-guide-41236/) |
| Pick up / drop / attach / activate | mouse | Listed as its own binding (shown only as an image on the source) | [Gamepressure controls](https://www.gamepressure.com/my-summer-car/controls/zec80c) |
| Throw / detach / deactivate | mouse | Right-click also cancels a shop purchase (since 29.05.2020) and pours the sauna dipper | [Gamepressure controls](https://www.gamepressure.com/my-summer-car/controls/zec80c); [Patch 29.05.2020](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json); [Gamepressure sauna](https://www.gamepressure.com/my-summer-car/how-do-i-use-the-sauna/zec821) |
| Rotate object / turn bolt, handle or knob | mouse wheel | For example, the sauna thermostat and timer | [Gamepressure controls](https://www.gamepressure.com/my-summer-car/controls/zec80c); [Gamepressure sauna](https://www.gamepressure.com/my-summer-car/how-do-i-use-the-sauna/zec821) |
| Look at watch; toggle mirrors; "TV camera"; download car paint | key not captured | Listed as bindings by Gamepressure. The wristwatch was added in 2018 and you have to win it in a fight. | [Gamepressure controls](https://www.gamepressure.com/my-summer-car/controls/zec80c); [Patch 24.10.2018](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json) |
| Quit computer minigames | Left Alt + Q | ProPilkki (ice-fishing game) quit moved from Esc to Q in 2020 | [Patches 15.11.2019 and 29.05.2020](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json) |

**Default driving bindings [Community].** Source: [GamePretty](https://gamepretty.com/my-summer-car-how-to-reset-controls-to-default/), with the action list from [Gamepressure controls](https://www.gamepressure.com/my-summer-car/controls/zec80c).

| Action | Default |
|---|---|
| Steer left / right | A / D |
| Throttle / brake | W / S |
| Clutch | X |
| Handbrake | Z |
| Shift up / down | G / B |
| Gear range (truck, tractor) | R |
| Lights | L |
| Wipers | K |
| Left / right indicator | ; / : (as listed; depends on keyboard layout) |
| Reach left / right, nitro (some cars) | listed by Gamepressure, keys not captured |

- **Controller support [Primary]:** analog wheels and shifters are supported. — [Steam store](https://store.steampowered.com/app/516750/My_Summer_Car/)
- **Control changes over time [Primary]:**
  - 04.09.2017: control assignments changed, and players were told they might need to re-bind.
  - 09.05.2019: the handbrake button was removed from the truck and tractor.
  - 30.12.2024: an inverted-handbrake bug was fixed.
  - — [Patches](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)

**Carrying, shopping and "no inventory"**
- **Buying at Teimo's shop [Community]:**
  - Click products to add them to your bill, then click the cash register at the counter to pay.
  - Small items are packed into a shopping bag, which you open at home with F.
  - Bulky items such as fuel cans have to be carried one at a time, so guides advise parking a car or the moped nearby.
  - Parts can be mail-ordered through a box at the shop door.
  - — [Gamepressure shopping](https://www.gamepressure.com/my-summer-car/shopping/z0c7db)
- **Shopping bag rules [Primary]:** since 09.05.2019, opening a shopping bag needs the button held for 2 seconds. Since 20.08.2019 the bag's contents and the shop's stock are saved. — [Patches](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)
- **Hold-to-act [Primary]:** since 09.05.2019, sleeping in a vehicle, breaking a windshield and opening a shopping bag all need a 2-second hold. — [Patch 09.05.2019](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)
- **One item at a time [Community]:**
  - The Jonnez moped can carry one item unless you install the fan-made "Carry More" mod, which adds a backpack. — [Gameplay Tips](https://gameplay.tips/guides/6841-my-summer-car.html)
  - Saving spills whatever is in that mod's backpack. — [SteamAH](https://steamah.com/my-summer-car-new-players-tips-2020/)
- **Two hands [Primary]:** since 24.04.2021 the phone cannot be answered with a helmet on or with both hands in use. — [Patch 24.04.2021](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)
- **Helmet [Community]:** look at it and press F to wear it. Look straight down and press F to take it off. You can't eat, drink or smoke with it on. — [SteamAH](https://steamah.com/my-summer-car-new-players-tips-2020/)
- **Hover labels [Community]:** objects show a capitalised label when you aim at them, and that label is the prompt. Examples: SLEEP on beds, HOLIDAY PRESENT and RANDOM GIFT MONEY on the starting gift, SAVE / QUIT to MENU on toilets, STOVE THERMOSTAT and WATER BUCKET in the sauna. — [Gamepressure sleep](https://www.gamepressure.com/my-summer-car/how-to-sleep/z8c7e9); [gift](https://www.gamepressure.com/my-summer-car/how-to-get-money-as-a-gift/z1c7eb); [saving](https://gamepressure.com/my-summer-car/how-do-i-save-the-game/z0c7ea); [sauna](https://www.gamepressure.com/my-summer-car/how-do-i-use-the-sauna/zec821)

**Body actions and home facilities**
- **Drinking water [Community]:** lean over an opened kitchen tap, or crouch under the shower tap. — [Gamepressure attributes](https://www.gamepressure.com/my-summer-car/character-attributes/z1c7c4)
- **Sauna, step by step [Community]:** — [Gamepressure sauna](https://www.gamepressure.com/my-summer-car/how-do-i-use-the-sauna/zec821)
  1. Turn the electric stove's thermostat and timer fully clockwise with the mouse wheel. The sauna works from about 50 °C on the wall thermometer.
  2. Fill the bucket under the shower.
  3. Take the dipper and press F to enter use-item mode.
  4. Left-click the bucket to scoop water, then right-click to throw it on the stones. A steam cloud means you hit them.
  5. Stress drops sharply. Thirst rises.
  6. Turn both knobs back afterwards, or risk a house fire.
  - The island cottage has a wood-fired sauna that needs four logs.
- **Smoking [Community]:** press F on the pack to carry it, then smoke for stress relief. — [Gameplay Tips](https://gameplay.tips/guides/6841-my-summer-car.html)
- **Showering [Primary]:** the shower was added on 04.09.2017. — [Patch 04.09.2017](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)

**Phone, mail and documents**
- **Mailbox [Community]:** the red mailbox stands by the road at the entrance to the uncle's farm. It holds an advertising catalogue, a telephone bill and an electricity bill. Opening and viewing a bill pays it automatically. Unpaid bills get the power cut, and the same risk applies to the phone. — [Gamepressure electricity](https://www.gamepressure.com/my-summer-car/why-is-there-no-electricity/z2c7ec)
- **Phone bills [Primary]:** added on 24.10.2018. — [Patch 24.10.2018](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)
- **Bill costs [Community]:** about 300 mk a week for electricity plus phone. Bills arrive on different days. — [Gameplay Tips](https://gameplay.tips/guides/6841-my-summer-car.html)
- **Who calls the house phone:**
  - The repair shop (Fleetari) [Primary]: an early patch fixed the phone breaking when he called. — [Patch 24.11.2016](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)
  - Grandma, about once a week with delivery requests [Community].
  - A firewood customer [Community].
  - Late-night calls (around 02:00) asking for a ride [Community].
  - — [Gameplay Tips](https://gameplay.tips/guides/6841-my-summer-car.html); [SteamAH](https://steamah.com/my-summer-car-new-players-tips-2020/)
- **Thunderstorm danger [Community]:** answering the phone during a storm can electrocute you. — [Gamepressure attributes](https://www.gamepressure.com/my-summer-car/character-attributes/z1c7c4)
  - [Primary] Storms were made less severe on average on 08.09.2025. — [Patch 08.09.2025](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)
- **Computer [Primary]:** a home computer with a modem exists (the BBS phone number was reset in 2019). — [Patch 09.05.2019](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)

### Inferences
- The interaction model is: aim, read the label, then left button / right button / F / mouse wheel. That is four verbs covering grab, throw, use and turn, applied to everything from sausages to bolts. Tool mode (key 2) is the only real mode switch.
- "No inventory" is a core design pillar, and the community has repeatedly modded around it ("Carry More"). The friction is popular with the core audience but a known pain point.

### Gaps
- The exact mouse-button mapping (left = grab/attach, right = throw/detach is the community norm) could not be confirmed from a text source, because Gamepressure shows its keys as images.
- Keys for the watch, mirrors, "TV camera" and paint download were not captured.
- The current (1.0) defaults may differ from the 2020 list. Re-binding was required at least once (2017).
- No source found for an in-game wallet item or a wall calendar in MSC. Money and weekday appear on the HUD instead (see section 6).

---

## 3. Needs and survival stats

### Takeaway
Six visible meters (thirst, hunger, stress, urine, fatigue, dirtiness) rise in real time in small steps every 45 seconds. Every item is a signed bundle of effects on several meters at once: food raises thirst, drinks raise urine, beer lowers stress but adds drunkenness and weight. There is also a hidden overflow zone past "full" before death, and hunger and thirst can be pre-filled. Thirst kills fastest (about 1.5 real hours from empty), stress about 2 hours. Fatigue has been non-lethal since 2018 and dirtiness never was. Drunkenness, hangover, addiction (cigarettes and coffee) and body weight are hidden modifiers on top.

### Cited Findings

**Base rates (wiki, via search excerpt [Community]).** Rates are per 45 real seconds. "Red" is when the bar is visibly full. Sources: [MSC wiki: Player attributes](https://my-summer-car.fandom.com/wiki/Player_attributes); real-time figures also in [KosGames](https://kosgames.com/my-summer-car-all-player-attributes-guide-41236/). A mod page also states that the bars tick every 45 s ([Nexus mod 310](https://www.nexusmods.com/mysummercar/mods/310/), via search excerpt).

| Stat | Default rise per 45 s | Real time to red / full | Real time to death | Lethal? |
|---|---|---|---|---|
| Thirst | 1.83% | ~41 min | ~1 h 32 min (wiki). KosGames says 1 h 46 min. | Yes |
| Hunger | 1.42% | ~53 min | ~1 h 46 min | Yes |
| Stress | 1.20%, can be pushed up to 8.50% by cigarette addiction, then drifts back | ~1 h 03 min | ~2 h 03 min | Yes |
| Urine | 0.24% at base; drinks add more | ~5 h 13 min | ~10 h 26 min at base rate | Yes (bladder rupture) |
| Fatigue | 0.98%, can be pushed up to 8.0% by coffee | ~1 h 17 min | Blackouts start ~2 h 34 min | No since 18.08.2018 |
| Dirtiness | 0.27% | ~4 h 38 min | n/a | Never |

**Derived figures (my arithmetic).** These assume the 12× clock in section 5 (45 real s = 9 in-game min) and default rates with no modifiers.

| Stat | Rise per in-game hour | In-game hours from 0 to red |
|---|---|---|
| Thirst | ~12.2% | ~8.2 h |
| Hunger | ~9.5% | ~10.6 h |
| Stress | ~8.0% | ~12.5 h |
| Fatigue | ~6.5% | ~15.3 h |
| Dirtiness | ~1.8% | ~55.6 h |
| Urine | ~1.6% (before drinks) | ~62.5 h |

**Overflow, floor and thresholds [Community]**
- **Past full:** the bars keep climbing past the visible red without further warning. Gamepressure calls the limit 200% (thirst kills at 200% in its text). One-off item effects are small against that overflow. Its example: a beer lowers stress by 3%, so at 120% stress it takes 7 beers to clear the red. — [Gamepressure attributes](https://www.gamepressure.com/my-summer-car/character-attributes/z1c7c4)
- **Wiki pages disagree on the death point (via search excerpts):**
  - The Food page says hunger and thirst can be pushed down to −200% (overfeeding as a buffer) and kill at about +170%. — [MSC wiki: Food and drink](https://my-summer-car.fandom.com/wiki/Food_and_drink)
  - The attributes page says bars can reach 180%. — [MSC wiki: Player attributes](https://my-summer-car.fandom.com/wiki/Player_attributes)
  - A wiki guide page says about 1.5× the bar. — [MSC wiki: Guide 2](https://my-summer-car.fandom.com/wiki/MY_SUMMER_CAR_GUIDE_2:_ELECTRIC_BOOGALOO)
  - The real-time figures in the table above imply about 2× for hunger, stress and urine.
- **Red colouring [Primary]:** since 09.05.2019, non-lethal status bars no longer turn red. — [Patch 09.05.2019](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)

**What changes each stat**

| Stat | Lowered by | Raised / accelerated by | Effects / notes | Sources |
|---|---|---|---|---|
| Thirst | Tap water (kitchen, shower, wells and hand pumps), milk, beer, coffee, kilju; vodka and coffee quench least | Constant drift; running and sauna "greatly"; salty food (chips, sausage with fries); store juice concentrate (raises thirst or doesn't quench, depending on source) | Death | [Wiki attributes](https://my-summer-car.fandom.com/wiki/Player_attributes) (excerpt); [Gamepressure attributes](https://www.gamepressure.com/my-summer-car/character-attributes/z1c7c4); [KosGames](https://kosgames.com/my-summer-car-all-player-attributes-guide-41236/) |
| Hunger | Sausages (best value), pizza, macaroni box, chips, milk, pub sausage with fries, cooked moose meat or pike; smoking slightly (since 24.10.2017) | Constant drift; a hangover speeds it up | Death. Food spoils outside the fridge. Moose meat and pike must be cooked. | [Gamepressure attributes](https://www.gamepressure.com/my-summer-car/character-attributes/z1c7c4); [KosGames](https://kosgames.com/my-summer-car-all-player-attributes-guide-41236/); [Patch 24.10.2017](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json) |
| Stress | Throwing water on hot sauna stones (fastest); swearing (N, slow); smoking; alcohol; coffee (including Grandma's, free); chopping firewood; grilled or hot food; being on the lake island (since 24.10.2018); winning races or the rally; passing inspection; driving over 120 km/h; showering; winning card games (since 05.12.2017) | Constant drift; fines and tickets; failing inspection; losing at ventti (cards); hangover; cigarette addiction | Death. Stress does not rise while asleep. Patch 04.09.2017 lists stress as a new addition, read here as the date the stress meter was introduced (interpretation). | [Gamepressure attributes](https://www.gamepressure.com/my-summer-car/character-attributes/z1c7c4); [KosGames](https://kosgames.com/my-summer-car-all-player-attributes-guide-41236/); [SteamAH](https://steamah.com/my-summer-car-new-players-tips-2020/); [Patches 04.09.2017, 05.12.2017, 24.10.2018](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json); [Wiki attributes](https://my-summer-car.fandom.com/wiki/Player_attributes) (excerpt) |
| Urine | Urinating (P) anywhere. Saving at a toilet does **not** empty the bladder. | Every drink; salty food | Bladder rupture kills | [Gamepressure attributes](https://www.gamepressure.com/my-summer-car/character-attributes/z1c7c4); [Gameplay Tips](https://gameplay.tips/guides/6841-my-summer-car.html) |
| Fatigue | Sleep; coffee (shop, pub at 7 mk, Grandma's, which only works in daylight); smoking slightly; driving over 120 km/h | Constant drift; running (made slower to build up on 05.02.2017); watching "night-TV" (the test pattern, since 08.11.2016); coffee addiction | Since 18.08.2018: drowsiness and blackouts instead of death; shake the mouse to come round. Blackouts while driving can still kill. You can't sleep until fatigue is high enough. | [Patches 08.11.2016, 05.02.2017, 18.08.2018](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json); [KosGames](https://kosgames.com/my-summer-car-all-player-attributes-guide-41236/); [Gamepressure attributes](https://www.gamepressure.com/my-summer-car/character-attributes/z1c7c4) |
| Dirtiness | Shower (added 04.09.2017); swimming (since 30.10.2016). Since 04.09.2017 the sauna no longer cleans you. | Constant drift | Harmless: flies or mosquitoes buzz around you (pushed later on the scale on 30.10.2016). Mosquito spray costs 32.95 mk. | [Patches 30.10.2016, 04.09.2017](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json); [KosGames](https://kosgames.com/my-summer-car-all-player-attributes-guide-41236/) |

**Item effect values (wiki, via search excerpt [Community]).** Prices are from [Gamepressure shopping](https://www.gamepressure.com/my-summer-car/shopping/z0c7db). Effects are from [MSC wiki: Food and drink](https://my-summer-car.fandom.com/wiki/Food_and_drink).

| Item | Price (mk) | Hunger | Thirst | Urine | Stress | Other |
|---|---|---|---|---|---|---|
| One sausage, raw | (pack 10.95) | −33.3% | +3% | | | |
| One sausage, grilled | | −42% | +4% | | −15% | Burns easily; ~5 min to cook (Gamepressure) |
| Whole sausage pack | 10.95 | −100% | +12.3% | | | |
| Milk carton | 5.5 | −23.5% | −23.5% | +8.6% | | Spoils |
| Beer bottle | 6.21 at the shop, 8 at the pub; case of 24 = 149 | −3.7% | −32.1% | +7.4% | −3% | +0.1 drunkenness; +0.0184 kg body weight |
| Sausage with fries (pub) | 25 | −100% | +33% | | | |
| Pizza / macaroni box / potato chips | 9.95 / 11.95 / 14.95 | values not captured | chips raise thirst sharply | | | |
| Ground coffee / pub coffee | 19.95 / 7 | | | | lowers | Lowers fatigue; addictive |
| Cigarettes | 13.95 at the shop, 17 at the pub | slight − | | | lowers | Addiction after 60–90 cigarettes raises the stress rate (KosGames) |
| Juice concentrate / sugar / yeast | 12.95 / 6.95 / 8.95 | | | | | Kilju ingredients |
| Vodka shot (pub) | 30 | | | | | Drunkenness |

**Drunkenness, passing out and hangover**
- **Tolerance and body weight [Primary]:** body weight is simulated since 09.05.2019, starting at 79 kg, and weight sets how much alcohol you can handle. — [Patch 09.05.2019](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)
- **Drunk effects [Community]:**
  - Drunkenness blurs your vision. — [Gamepressure attributes](https://www.gamepressure.com/my-summer-car/character-attributes/z1c7c4)
  - Two or more bottles of booze can knock you out. — [MSC wiki: Booze](https://my-summer-car.fandom.com/wiki/Booze) (via search excerpt)
  - A bottle of spirit knocks you out almost at once. — [MSC wiki: Spirit](https://my-summer-car.fandom.com/wiki/Spirit) (via search excerpt)
- **Passing out (wiki, via search excerpt):** you wake up "teleported" to one of a set of spots around Peräjärvi, such as Pena's car, the woodshed, Toivo's house or the dock by your house, with a hangover. — [MSC wiki: Passing out](https://my-summer-car.fandom.com/wiki/Passing_out)
  - [Primary] Passing out on the cottage island wakes you at the cottage (since 13.03.2017).
  - [Primary] Passing out drunk during a jail sentence sends you back to jail (since 01.04.2021).
  - — [Patches](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)
- **Sleep and alcohol [Community]:** sleep removes intoxication. — [Gamepressure sleep](https://www.gamepressure.com/my-summer-car/how-to-sleep/z8c7e9)
- **Hangover (wiki, via search excerpt):** going to bed drunk causes one. The screen shakes, and hunger and stress rise fast. Going to bed sober avoids it. — [MSC wiki: Hangover](https://my-summer-car.fandom.com/wiki/Hangover)
  - [Primary] Since 29.05.2020 the best cure is more alcohol, and hangover status is saved. — [Patch 29.05.2020](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)
  - Smoking or waiting also works. — [MSC wiki: Player attributes](https://my-summer-car.fandom.com/wiki/Player_attributes) (via search excerpt)
- **Tuning and drowning [Primary]:**
  - Kilju's effects on drunkenness, thirst and urine were re-tuned on 29.05.2020.
  - Drowning when too drunk was added on 05.12.2017.
  - — [Patches](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)

**Daily consumption guide [Community, 2020]:** about one sausage pack a day and one beer case a week. — [Gameplay Tips](https://gameplay.tips/guides/6841-my-summer-car.html)

### Inferences
- **Cheap to build:** the system is a handful of floats plus a per-item table of deltas. The depth comes from cross-effects (food → thirst → drink → urine → somewhere to pee) and hidden modifiers (addiction raising rates, weight changing tolerance, hangover after sleeping drunk).
- **Forgiving by hidden buffer:** the overflow past "full" (roughly 1.5–2× before death) and the −200% floor mean the meters forgive more than they look. The visible red is a warning, not the end.
- **Slow real-time pace:** the tempo leaves room for long, absorbing car work between meals. One thirst cycle is about 40 real minutes, close to a typical engine-assembly session.

### Gaps
- Exact current values for pizza, macaroni, chips, coffee, kilju and booze were not captured.
- The exact thresholds at which you can sleep, faint or black out were not found.
- How much hunger and thirst rise during a sleep (which compresses many in-game hours) was not found.
- Whether weight changes with eating (beyond the 0.0184 kg per beer) was not found.
- The current exact death threshold (170% vs 180% vs 200%) is unresolved.

---

## 4. Health, death, permadeath and saving

### Takeaway
Death is frequent, sudden and often absurd: needs, crashes, bees, wasps, electricity, fire, drowning, even urinating in the wrong place. Each death ends on a blood-and-scream moment, then a mock local-newspaper front page naming the cause. Permadeath ("Mortal mode") is on by default and deletes the single save at the instant of death (since 2020). With it off, you respawn at the graveyard gate. You can only save at toilets and outhouses, and every save quits you to the main menu and jumps the clock forward.

### Cited Findings

**Ways to die.** Sources are [Gamepressure attributes](https://www.gamepressure.com/my-summer-car/character-attributes/z1c7c4) [Community], patch notes [Primary], beginner guides [Community] and [Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car).

| Cause | Trigger / detail | Notes and dates |
|---|---|---|
| Starvation, dehydration, stress | Meter pushed past full into the hidden zone | Stress appears as a new addition on 04.09.2017 ([Patch](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json); interpreted as the meter's introduction) |
| Bladder rupture | Urine meter maxed | [Gamepressure](https://www.gamepressure.com/my-summer-car/character-attributes/z1c7c4) |
| Fatigue | Originally lethal; since 18.08.2018 causes blackouts instead | A fatigue-death newspaper headline exists from that era ([MSC wiki: Rykiperän Sanomat](https://my-summer-car.fandom.com/wiki/Rykiper%C3%A4n_Sanomat), via search excerpt) |
| Vehicle crashes | Head-on hits from reckless AI drivers on blind hills or corners; cousin Pena's green car on dirt roads; weekend rally cars on dirt roads; drunk or reckless driving; blacking out at the wheel | Truck-driving death was added 19.12.2016. Since 08.09.2025 funeral candles appear at the crash site. ([Gameplay Tips](https://gameplay.tips/guides/6841-my-summer-car.html); [Patches](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)) |
| Hit on foot by a car or the train | Includes being hit by a rally car as a spectator, which has its own newspaper headline | The train was added 20.03.2017 ([Patch](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)); headline: [MSC wiki: Death](https://my-summer-car.fandom.com/wiki/Death) (via search excerpt) |
| Bee in the eye | Driving fast with no windshield (or on the moped) and no helmet | A racing helmet prevents it. Since 30.12.2024 a bee leaves a splat on the helmet. ([Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car); [Patch 30.12.2024](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)) |
| Wasp stings (allergy) | Wasp nests at hidden spots (for example the hidden wheel spot and the abandoned Ruscko car) | Since 30.12.2024 a wasp can fly into the house if the doors are left open ([Patch](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)) |
| Drowning | In a sewage well during the septic-tank job; swimming while drunk | Sewage-well trigger reworked 08.11.2016; drunk drowning added 05.12.2017 ([Patches](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)) |
| Electric shock | Answering the phone in a thunderstorm; touching battery wires | Since 08.09.2025, fitting the alternator or starter with the battery connected can also shock you; whether that can kill is not stated ([Patch](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)) |
| Explosion | Smoking while refuelling | [Gamepressure](https://www.gamepressure.com/my-summer-car/character-attributes/z1c7c4) |
| House fire | Grill used indoors, sauna left on, electrical appliances or a long-running TV, fireworks | [Gameplay Tips](https://gameplay.tips/guides/6841-my-summer-car.html); [Gamepressure sauna](https://www.gamepressure.com/my-summer-car/how-do-i-use-the-sauna/zec821) |
| Murder | An NPC woman kills you after you steal her suitcase of money | [Gamepressure](https://www.gamepressure.com/my-summer-car/character-attributes/z1c7c4) |
| Urinating "into wrong places" | Added 01.04.2021; the places are not listed in the note | [Patch 01.04.2021](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json) |

**Death screen and the newspaper**
- **Blood and scream [Community]:** at death the screen fills with blood and the character screams for a few seconds. — [Gameplay Tips](https://gameplay.tips/guides/6841-my-summer-car.html)
- **Newspaper (wiki, via search excerpt):** a front page of *Rykiperän Sanomat* ("Rykiperä Times"), a fictional local paper, follows, with a headline for the cause of death. You can't buy the paper anywhere; it only appears when you die. — [MSC wiki: Rykiperän Sanomat](https://my-summer-car.fandom.com/wiki/Rykiper%C3%A4n_Sanomat); [MSC wiki: Death](https://my-summer-car.fandom.com/wiki/Death)
  - Example: dying in a crash while riding in the EDM 500LX car gives a headline about reckless driving killing two people.
  - An older generic headline about a young male killed in a car crash was changed in an unknown update.
- **Screen collection and statistics [Primary]:** the set of death screens was expanded on 31.07.2017. Since 30.04.2018 the death screen also shows play statistics, but only in permadeath mode. — [Patches](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)
- **Graveyard [Community + Primary]:**
  - With permadeath on, your dead character gets a tombstone at the church and you start over. — [Gameplay Tips](https://gameplay.tips/guides/6841-my-summer-car.html)
  - Since 08.09.2025, when the graveyard is full, extra graves appear in the nearby forest. — [Patch 08.09.2025](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)

**Permadeath ("Mortal mode")**
- **Toggle [Community]:** permadeath is on by default. Turn it off on the driver's-licence screen when you start a new game. — [Steam FAQ thread, Sept–Oct 2021](https://steamcommunity.com/app/516750/discussions/2/2950411088497410135); [Gamepressure index](https://www.gamepressure.com/my-summer-car); [Gameplay Tips](https://gameplay.tips/guides/6841-my-summer-car.html)
- **HUD marker [Primary]:** a "Mortal" label on the HUD shows when permadeath is on (added 28.10.2016). — [Patch 28.10.2016](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)
- **When the save is deleted [Primary]:** since 29.05.2020, the Mortal-mode save is deleted at the exact moment of death. — [Patch 29.05.2020](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)
  - Before that, the save was only removed when the newspaper appeared. Players could press Alt-F4 during the blood screen and reload. — [Steam FAQ thread](https://steamcommunity.com/app/516750/discussions/2/2950411088497410135); [Gameplay Tips](https://gameplay.tips/guides/6841-my-summer-car.html)
  - Players confirm there is no way to undo a permadeath. — [Steam FAQ thread](https://steamcommunity.com/app/516750/discussions/2/2950411088497410135)
- **Non-mortal death [Primary]:**
  - You first respawned at home (28.10.2016).
  - Since 24.10.2018 you respawn at the graveyard gate.
  - Some stats are reset on death (30.10.2016).
  - If you die during a jail sentence, you respawn in jail (01.04.2021).
  - — [Patches](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)
- **Press view (via search excerpts) [Press/Community]:**
  - Destructoid notes that permadeath can be switched off, but that this brings its own inconveniences. — [Destructoid review](https://www.destructoid.com/reviews/review-my-summer-car/)
  - A review-aggregator summary says default permadeath can wipe hours of progress. — [Vaporlens](https://vaporlens.app/app/516750/my_summer_car)

**Saving**
- **Toilets only [Community]:** you can only save at toilets and outhouses. There is no pause-menu save and no quicksave. — [Gamepressure saving](https://gamepressure.com/my-summer-car/how-do-i-save-the-game/z0c7ea); [Gameplay Tips](https://gameplay.tips/guides/6841-my-summer-car.html)
- **How (wiki, via search excerpt):** look down into the bowl or outhouse hole and click the left mouse button. Gamepressure describes it as hovering over the toilet until SAVE and QUIT to MENU appears. — [MSC wiki: Toilet](https://my-summer-car.fandom.com/wiki/Toilet); [Gamepressure saving](https://gamepressure.com/my-summer-car/how-do-i-save-the-game/z0c7ea)
- **Saving always quits [Community]:** every save drops you to the main menu, and you resume with CONTINUE. There is no way to save without quitting. — [MSC wiki: Toilet](https://my-summer-car.fandom.com/wiki/Toilet) (via search excerpt); [Gamepressure saving](https://gamepressure.com/my-summer-car/how-do-i-save-the-game/z0c7ea)
- **What doesn't save [Community]:** the settings menu's "quit to menu" does not save ([MSC wiki: Save files](https://my-summer-car.fandom.com/wiki/Save_files), via search excerpt). Sleeping does not save either ([Gamepressure sleep](https://www.gamepressure.com/my-summer-car/how-to-sleep/z8c7e9)).
- **One slot [Community]:** each save overwrites the last, and starting a new game overwrites the old save. Guides warn against saving far from home, broke, or with meters near red. — [Gamepressure saving](https://gamepressure.com/my-summer-car/how-do-i-save-the-game/z0c7ea); [SteamAH](https://steamah.com/my-summer-car-new-players-tips-2020/)
- **Clock jump [Community]:** each save moves the clock forward. Accounts differ:
  - +2 hours. — [Gamepressure saving](https://gamepressure.com/my-summer-car/how-do-i-save-the-game/z0c7ea); [Steam guide, 2017](https://steamcommunity.com/sharedfiles/filedetails?id=880861943)
  - To the next even hour (except in jail). — [MSC wiki: Time](https://my-summer-car.fandom.com/wiki/Time), via search excerpt
  - About 1–2 hours. — [SteamAH](https://steamah.com/my-summer-car-new-players-tips-2020/)
  - About an hour, and not every time (2016 forum). — [Steam "Clock" thread](https://steamcommunity.com/app/516750/discussions/2/312265589446831176)
  - Players use repeated saves to skip the night.
- **Save points (wiki, via search excerpt):**
  - the home bathroom toilet, which is also where new games start
  - the outhouse behind Teimo's shop in Peräjärvi
  - the landfill site
  - Fleetari's repair shop (Loppe)
  - the island cottage
  - the Ventti house outhouse, after you win the house at cards
  - the jail toilet, only while serving a sentence
  - The 2016 Build 181 list had only home, store, repair shop and landfill.
  - — [MSC wiki: Toilet](https://my-summer-car.fandom.com/wiki/Toilet); [MSC wiki: Landfill site](https://my-summer-car.fandom.com/wiki/Landfill_site); [Build 181](https://my-summer-car.fandom.com/wiki/Update:BUILD_181_11.10.2016)
- **Side effects of saving [Community]:** saving resets the strawberry field. Saving at the shop's outhouse after 22:00 on Wednesday stops that week's Thursday restock. — [Gameplay Tips](https://gameplay.tips/guides/6841-my-summer-car.html); [SteamAH](https://steamah.com/my-summer-car-new-players-tips-2020/)
- **What the save keeps (it grew over time) [Primary]:** — [Patches](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)
  - house lights and sewage orders (24.11.2016)
  - the Satsuma's handbrake (05.12.2017)
  - weather (24.10.2018)
  - shopping-bag contents, shop stock and broken shop windows (20.08.2019)
  - hangover, haybale positions and the tractor trailer (29.05.2020)
- **Save integrity [Primary]:** — [Patches](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)
  - Save encryption was removed on 28.10.2016, and players were advised to back up saves.
  - Vehicle keys became encrypted on 24.10.2017, so editing the save breaks them.
  - A new save was recommended after 09.05.2019.
  - A save-load bug with the engine block was fixed on 08.09.2025.
- **Backups [Community]:** the game has no built-in backup. Players copy the save folder by hand, or use tools such as the MSC AutoBackup mod ([Nexus](https://www.nexusmods.com/mysummercar/mods/10815?tab=description), via search excerpt) and the MSCeditor save editor ([Steam guides list](https://steamcommunity.com/app/516750/guides/?browsefilter=toprated&p=1)).

### Inferences
- Toilet-only saving that also quits to the menu turns every save into a deliberate decision about the run, and gives each session a natural end: you go home, use the toilet, quit.
- Permadeath works because death is both likely and funny. The newspaper turns the loss into a joke, and the tombstones and crash-site candles make past runs part of the world.
- The 2020 change (delete at the instant of death) closed a widely used Alt-F4 escape. The developer clearly wanted permadeath to bite.

### Gaps
- The full death-cause table on the wiki, every newspaper headline, and the exact "wrong places" to urinate could not be read.
- The save-file location and file names are not confirmed here. They are widely said to live under the user's AppData\LocalLow folder; check before relying on it.

---

## 5. Time: day length, day/night, weekdays, opening hours, sleep

### Takeaway
The clock runs at about 12× real time: one in-game hour is 5 real minutes and a full day is 2 real hours. Sleeping and saving skip ahead, so a played day often feels like about an hour. A new game starts at 14:00 on day 1. The world runs on a weekly timetable: shop 10–20 Monday to Saturday and closed Sunday, pub 20–02, repair shop and inspection 08–16 on weekdays, rally at weekends, shop restock on Thursday. Sleeping clears fatigue and drunkenness and fast-forwards to morning, but does not save.

### Cited Findings
- **Clock speed [Community]:** the clock runs 12× real time, so 1 in-game hour = 5 real minutes and 1 day = 2 real hours. Time-based events only fire every two in-game hours (every 10 real minutes). — [MSC wiki: Time](https://my-summer-car.fandom.com/wiki/Time), via search excerpt
  - Agreed by a 2017 Steam guide (one day = two real hours; it also mentions a tick every five seconds without defining it; sunset 22:30). — [Economics and Logistics guide, Arizona Rayne, posted 10 Mar 2017, updated 29 Nov 2017](https://steamcommunity.com/sharedfiles/filedetails?id=880861943)
  - A Car Talk review also says one hour = five minutes. — [Car Talk review](https://www.cartalk.com/cars-content/game-review-my-summer-car), via search excerpt
- **Conflicting estimates [Community]:**
  - A 2016 forum guess of about 2 real minutes per in-game hour (unmeasured). — [Steam "Clock" thread](https://steamcommunity.com/app/516750/discussions/2/312265589446831176)
  - 2020 beginner guides: roughly 1 real hour per game day. — [Gameplay Tips](https://gameplay.tips/guides/6841-my-summer-car.html); [SteamAH](https://steamah.com/my-summer-car-new-players-tips-2020/)
- **Start time [Community]:** day 1 begins at 14:00. — [Gameplay Tips](https://gameplay.tips/guides/6841-my-summer-car.html); [SteamAH](https://steamah.com/my-summer-car-new-players-tips-2020/)
- **Clocks in the world:**
  - [Community] The 2016 forum lists clocks in the kitchen, the garage and the truck's tachograph. — [Steam "Clock" thread](https://steamcommunity.com/app/516750/discussions/2/312265589446831176)
  - [Primary] The Satsuma's dashboard clock only works with the battery fitted (24.10.2017).
  - [Primary] A wristwatch was added on 24.10.2018, and you have to win it in a fight.
  - [Primary] Time bugs fixed: the day counter during sleep or load (30.04.2018) and the clock during sleep (18.08.2018).
  - — [Patches](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)
- **Weekday on the HUD [Community]:** the HUD shows the current weekday above the meters. — [Gamepressure attributes](https://www.gamepressure.com/my-summer-car/character-attributes/z1c7c4)

**Weekly timetable (current unless dated)**

| Place / event | Hours | Source |
|---|---|---|
| Teimo's shop (Peräjärvi) | Mon–Sat 10:00–20:00, closed Sunday (no buying on Sundays) | [Gamepressure shopping](https://www.gamepressure.com/my-summer-car/shopping/z0c7db). [Primary] On 23.02.2018 shop hours were set to 10–20 with Sunday closing ([Patch](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)); the note says "both" close on Sundays without making clear which second venue it means. Earlier: 08–20 daily ([2017 guide](https://steamcommunity.com/sharedfiles/filedetails?id=880861943)). |
| Pub Nappo (same building) | 20:00–02:00 | [Gamepressure shopping](https://www.gamepressure.com/my-summer-car/shopping/z0c7db); [2017 guide](https://steamcommunity.com/sharedfiles/filedetails?id=880861943). Since 30.12.2024 the pub door locks itself at closing ([Patch](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)). |
| Fleetari repair shop (Loppe) | Mon–Fri 08:00–16:00 | [2017 guide](https://steamcommunity.com/sharedfiles/filedetails?id=880861943); [MSC wiki: Repair shop](https://my-summer-car.fandom.com/wiki/Repair_shop) (via search excerpt). [Primary] Fully closed outside hours since 20.06.2017. |
| Vehicle inspection | Mon–Fri 08:00–16:00 | [2017 guide](https://steamcommunity.com/sharedfiles/filedetails?id=880861943); [MSC wiki: Lindell inspection shop](https://my-summer-car.fandom.com/wiki/Lindell_inspection_shop) (via search excerpt). [Primary] Follows opening hours since 31.07.2017. |
| Shop restock | Thursday 00:01. Skipped if you are near the shop at that moment. | [Gameplay Tips](https://gameplay.tips/guides/6841-my-summer-car.html); [Primary] Thursday restock since 20.08.2019. Before that, stock restocked only on game load (05.02.2017). |
| Rally | 10:00–18:00 Saturday (2017 guide), or Saturday and Sunday (2020 guides). AI rally cars make dirt roads deadly in those hours. | [2017 guide](https://steamcommunity.com/sharedfiles/filedetails?id=880861943); [SteamAH](https://steamah.com/my-summer-car-new-players-tips-2020/) |
| Late-night ride call | Around 02:00 | [SteamAH](https://steamah.com/my-summer-car-new-players-tips-2020/) |
| Grandma's call | About weekly | [Gameplay Tips](https://gameplay.tips/guides/6841-my-summer-car.html) |
| Bills | Arrive on different days in the mailbox | [Gameplay Tips](https://gameplay.tips/guides/6841-my-summer-car.html) |
| Firewood job | About 8 in-game hours cooldown by default | [Gameplay Tips](https://gameplay.tips/guides/6841-my-summer-car.html) |
| Jail release | Between 06:00 and 18:00 (since 01.04.2021) | [Patch 01.04.2021](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json) |
| Night traffic | Highway AI cars switch between high and low beams in the dark (since 30.12.2024) | [Patch](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json) |

**Sleep**
- **Where you can sleep [Community]:** — [Gamepressure sleep](https://www.gamepressure.com/my-summer-car/how-to-sleep/z8c7e9)
  - your own bed (not the parents' double bed)
  - the Satsuma's rear seat, in the car or in the garage
  - the island house bed
  - the bed in the Ventti house
  - the junkyard sofa
  - the Ruscko's boot
  - the Gifu truck's sleeper cab
  - jail
- **Starting sleep:**
  - [Community] Aim at the bed until SLEEP appears, then press F. — [Gamepressure sleep](https://www.gamepressure.com/my-summer-car/how-to-sleep/z8c7e9)
  - [Primary] The Use button has started sleep since 05.02.2017.
  - [Primary] The rear seat became sleepable on 13.03.2017.
  - [Primary] Sleeping in a vehicle has needed a 2-second hold since 09.05.2019.
  - — [Patches](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)
- **What sleep does [Community]:** it lowers fatigue, speeds time up and clears drunkenness, but does not save. You can't sleep until fatigue reaches a certain (unstated) level. — [Gamepressure sleep](https://www.gamepressure.com/my-summer-car/how-to-sleep/z8c7e9); [Gamepressure attributes](https://www.gamepressure.com/my-summer-car/character-attributes/z1c7c4)
- **Getting tired on purpose [Primary + Community]:** watching the night-time TV test pattern raises fatigue (since 08.11.2016). A guide's routine: stare at the TV until about half a fatigue bar, then sleep through to about 06:00–07:00. Running into a wall is another trick for getting tired fast. — [Patch 08.11.2016](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json); [SteamAH](https://steamah.com/my-summer-car-new-players-tips-2020/); [Gamepressure index](https://www.gamepressure.com/my-summer-car)
- **During sleep (wiki, via search excerpt):** stress does not rise, but hunger and thirst do. — [MSC wiki: Player attributes](https://my-summer-car.fandom.com/wiki/Player_attributes)
  - [Community] The 02:00 phone call can wake you. If it does while the TV shows "No Program", fatigue rises, but you can go back to sleep. — [KosGames](https://kosgames.com/my-summer-car-all-player-attributes-guide-41236/)

### Inferences
- **The 12× clock and the daily rhythm:** at 12×, the meter rates in section 3 mean roughly one main meal and several drinks per waking day, and one sleep per in-game day. The 14:00 start against the 20:00 shop closing gives a new player about 6 in-game hours (about 30 real minutes) to reach the shop on day 1. That deadline is built into the opening.
- **Clock-advancing tricks:** saving and the TV both move the clock on. Players skip unproductive time instead of waiting it out, which keeps the real-time pace bearable.

### Gaps
- Which weekday day 1 falls on was not found.
- The exact sunrise time (summer nights in Finland are very short; one 2016 guess said about 07:00) was not found.
- The dance-hall schedule was not found (a "Dance Hall Fighter" NPC exists per Patch 08.09.2025).
- The minimum fatigue needed to sleep, and exactly how long you sleep, were not found.

---

## 6. HUD and information design (how the game teaches, or doesn't)

### Takeaway
The HUD is minimal and can be hidden entirely: meters, weekday, money and a MORTAL tag, plus an optional gear indicator. There is no map, GPS, objective list or tutorial. Information comes from the world itself: hover labels, clocks, mailbox bills, the parts catalogue, opening hours in the shop window, and the death newspaper. Everything else, including how to build the car, players learn from community guides and videos.

### Cited Findings
- **Meters [Community]:**
  - Gamepressure: the meters sit in the upper-left corner with the weekday above them, and F2 toggles them. — [Gamepressure attributes](https://www.gamepressure.com/my-summer-car/character-attributes/z1c7c4)
  - KosGames: the HUD has 7 attributes plus DAY and MORTAL, shown on the left side. — [KosGames](https://kosgames.com/my-summer-car-all-player-attributes-guide-41236/)
  - Gamepressure lists Money with the attributes. — [Gamepressure attributes](https://www.gamepressure.com/my-summer-car/character-attributes/z1c7c4)
- **HUD changes [Primary]:** — [Patches](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)
  - The "Mortal" HUD text was added on 28.10.2016.
  - An optional gear indicator was added on 08.11.2016.
  - F2 also hides the crosshair since 13.03.2017.
  - Non-lethal bars stopped turning red on 09.05.2019.
- **Warnings [Community]:** the bars go into the red with no other warning before that. — [Gamepressure attributes](https://www.gamepressure.com/my-summer-car/character-attributes/z1c7c4)
- **No guidance:**
  - [Community/encyclopedic] The car starts fully disassembled with no build instructions. — [Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car)
  - [Press] PCGamesN's 2016 let's-play says the game gives no guidance at all. — [PCGamesN](https://www.pcgamesn.com/my-summer-car/my-summer-car-lets-play)
  - [Community] No GPS or cell phone. — [Gamepressure index](https://www.gamepressure.com/my-summer-car)
- **Intro:**
  - [Primary] An intro was added on 13.03.2017. — [Patch 13.03.2017](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)
  - A wiki says the intro shows the player character's birth. — [GiantBomb](https://www.giantbomb.com/games/3030-55017/), via search excerpt
- **Information inside the world:**
  - [Community] The shop window shows opening hours (2016 forum). — [Steam "Clock" thread](https://steamcommunity.com/app/516750/discussions/2/312265589446831176)
  - [Community] The mailbox holds the advertising catalogue and the bills. — [Gamepressure electricity](https://www.gamepressure.com/my-summer-car/why-is-there-no-electricity/z2c7ec)
  - [Primary] A post-order sheet for parts exists (fixed 24.11.2016). — [Patch 24.11.2016](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)
  - [Community] Hover labels name every interactable (see section 2).
  - [Community] The death newspaper names what killed you (see section 4).
- **Language barrier [Primary]:** NPC voices are Finnish only, with English subtitles and interface. — [Steam store](https://store.steampowered.com/app/516750/My_Summer_Car/)
- **The community as tutorial [Community]:**
  - Steam lists 701 community guides for MSC. The top-rated include "General Guide for the whole game", "The Finished Big Beginner's Guide", "How My Summer Car Works", a "Condensed Complete Guide", several full Satsuma build guides and a 2024 achievement guide.
  - A Russian build guide puts a newcomer's build time at 4–7 hours.
  - — [Steam guides, top rated](https://steamcommunity.com/app/516750/guides/?browsefilter=toprated&p=1)
- **YouTube tutorials [Community]:** titles found include:
  - "My Summer Car Beginners Tutorial: Your First Two Days In Game walk through 2020" ([video](https://www.youtube.com/watch?v=0jlsp1Btpbc))
  - "My Summer Car - How to Begin Playing My Summer Car ! [BEGINNER GUIDE]" ([video](https://www.youtube.com/watch?v=NVu5bJ0fnbg))
  - "My Summer Car - How to Start (Beginners Guide)" ([video](https://youtube.com/watch?v=5LF5JIsnzuU))
  - "My Summer Car Complete Beginner's Guide" ([video](https://www.youtube.com/watch?v=9_cJMv04jm0))
  - a "Beginners Guide 2020" playlist ([playlist](https://www.youtube.com/playlist?list=PL-EZeDcdGq7Duz1-O-PDs1cyg89-WrrAO))
  - "How does basic driving work explained in My Summer Car" ([video](https://www.youtube.com/watch?v=THe3m5uxRR8))

### Inferences
- MSC's "teaching" is outsourced. The game is readable only through experiment, death and community knowledge. That suits streamers (confusion makes content) but is a barrier for casual players.
- The few information channels the game does have are diegetic (inside the world). That fits the realism fantasy, and each one is cheap to build.

### Gaps
- Whether the HUD shows money as a number all the time, and the exact HUD layout in 1.0, were not confirmed.
- An in-game mechanic's brochure or manual is suggested by the title of a Russian Steam guide that translates one, but its contents were not verified.
- YouTube view counts, channel names and upload dates could not be read, because the video pages did not render for the fetch tool.

---

## 7. Money basics (brief; the full economy is researcher #4's topic)

### Takeaway
You start with 3,000 mk plus a random cash gift hidden in the parents' bedroom. Living costs run to roughly 1,000–1,500 mk a week. Early income comes from odd jobs that the phone, the mailbox and NPCs feed you.

### Cited Findings
- **Starting money and gift [Community]:** a new game starts with 3,000 mk. A "HOLIDAY PRESENT" in the parents' bedroom holds an envelope of random gift money (press F on the present, then on the envelope). — [Gamepressure gift](https://www.gamepressure.com/my-summer-car/how-to-get-money-as-a-gift/z1c7eb); [SteamAH](https://steamah.com/my-summer-car-new-players-tips-2020/)
- **Weekly costs (2020 guide) [Community]:** — [Gameplay Tips](https://gameplay.tips/guides/6841-my-summer-car.html)
  - food: about 1 sausage pack a day, 1 beer case a week
  - bills: about 300 mk a week
  - fuel: about 300–500 mk a week early on
  - total: about 1,000–1,500 mk a week; failing to cover it ends in starvation
- **Early income examples [Community]:**
  - Firewood delivery: 3,200 mk a load.
  - Septic-tank pumping: 5 customers at 1,200 mk each, about once a week (2017).
  - Kilju brewing: about 3,200 mk profit a batch.
  - Towing junk cars to Fleetari: 1,200–4,500 mk each.
  - Strawberry picking: 40 mk a box.
  - Grandma's errands: under 100 mk a trip.
  - Late-night drunk rides: guides quote about 150 mk (2020) and 500–675 mk (2017). [Primary] Since 23.12.2018 the passenger pays by how fast he gets home ([Patch](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)).
  - — [Gameplay Tips](https://gameplay.tips/guides/6841-my-summer-car.html); [Economics and Logistics guide](https://steamcommunity.com/sharedfiles/filedetails?id=880861943)
- **Gambling [Primary]:** a lottery was added on 15.11.2019. Card-table betting was added on 24.10.2017. — [Patches](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json)

### Inferences
- 3,000 mk covers about two weeks of living, or the first batch of engine parts, but not both. That pushes the player into jobs early. (A guide prices the first 7 engine parts at 3,369 mk; [Gameplay Tips](https://gameplay.tips/guides/6841-my-summer-car.html).)

### Gaps
- The range of the random gift money was not found.

---

## 8. First hours, time to finish the car, playthrough length

### Takeaway
A typical first session goes like this. Wake at 14:00, find the gift money, race the 20:00 shop closing on the moped or tractor, stock up on sausages, beer, coffee and fuel, bolt on a few parts to trigger the uncle's visit (he lends you the van), then sleep. Most first runs end in a crash or a neglected meter well before the car runs. Getting the Satsuma running takes many hours, and HowLongToBeat-style averages put a "main" completion at about 34 hours.

### Cited Findings
- **Day 1 plan from two 2020 guides [Community]:** — [Gameplay Tips](https://gameplay.tips/guides/6841-my-summer-car.html); [SteamAH](https://steamah.com/my-summer-car-new-players-tips-2020/)
  1. Fill the diesel jerrycan at the woodshed.
  2. Ride the Jonnez moped to town (not the boat) before 20:00.
  3. Buy cigarettes, sausages, sugar, juice concentrate, yeast, milk, coffee, 2-stroke fuel, charcoal and beer.
  4. Back home, install the trailing arms.
  5. Save and sleep.
- **Uncle trigger [Community]:** the uncle first turns up 1.5–3 in-game hours after you install the driver's seat, the engine block or both trailing arms. Sit with him to get the van keys and later the sewage-truck keys. — [Gameplay Tips](https://gameplay.tips/guides/6841-my-summer-car.html)
- **Day 2 [Community]:** take the boat to the island for the kilju bucket and fish trap, chop and deliver firewood, and start brewing kilju. — [Gameplay Tips](https://gameplay.tips/guides/6841-my-summer-car.html)
- **YouTube first steps [Community]:** a 2020 "first two days" video covers extra money, the tractor, the envelope, food and drink, a petrol jerrycan, tyres from the abandoned mansion, and shopping at Teimo's (summary from its search listing). — [YouTube](https://www.youtube.com/watch?v=0jlsp1Btpbc)
- **Common early deaths [Community]:** — [SteamAH](https://steamah.com/my-summer-car-new-players-tips-2020/)
  - head-on crashes with reckless AI drivers on blind hills or corners
  - Pena's driving
  - weekend rally cars on dirt roads
  - bees at speed without a windshield or helmet
  - neglected hunger, thirst or stress
  - drunk driving
- **Build time [Community]:** a top-rated Russian Steam guide estimates 4–7 hours for a newcomer to assemble the car (presumably while following a guide). — [Steam guides list](https://steamcommunity.com/app/516750/guides/?browsefilter=toprated&p=1)
- **Completion funnel [Primary data]:** "It runs!" 35.9%, "100 km" 19.2%, "Responsible citizen" (inspection passed) 14.0%. — [Steam global achievements](https://steamcommunity.com/stats/516750/achievements)
- **Playthrough length [Community]:** HowLongToBeat figures as shown on IsThereAnyDeal are 34 h main story, 62 h main plus extras, 142 h completionist, 55 h all styles. — [IsThereAnyDeal](https://isthereanydeal.com/game/my-summer-car/info/), via search excerpt. Neither page could be opened directly. Grouvee's single-user "1 hour" figure is an outlier. — [Grouvee](https://www.grouvee.com/games/138093-my-summer-car/)
- **Long runs [Community]:** one player reported over 100 in-game days on permadeath without a bug death (2021). — [Steam FAQ thread](https://steamcommunity.com/app/516750/discussions/2/2950411088497410135)
- **Early-access-era first sessions [Press]:** PCGamesN's 2016 let's-play shows two staff getting confused, excited and frightened in quick succession. It calls the game part The Sims, part DayZ, part Jalopy, part toilet humour. — [PCGamesN](https://www.pcgamesn.com/my-summer-car/my-summer-car-lets-play)
  - A Backloggd reviewer says they first met the game through Funhaus's playthrough, where the hosts kept getting sidetracked from rebuilding the car. — [Backloggd](https://backloggd.com/u/Modal/goty/2025/), via search excerpt

### Inferences
- The first 1–2 hours are mostly logistics and survival (shopping trip, food, meeting the uncle, the first jobs) plus a little bolt-fitting. The car is a long-term project spread over many in-game days.
- "Typical time to finish the car" depends heavily on guide use: about 4–7 hours of pure assembly with a guide, versus dozens of hours of trial and error. The achievement data shows most owners stop before the engine ever starts.

### Gaps
- No direct HowLongToBeat page access, and no sample sizes.
- No first-playthrough YouTube view counts (see section 9).
- Reddit r/MySummerCar FAQ was not reached before the search budget ran out.

---

## 9. Difficulty design: how failure, slapstick and frustration become the fun

### Takeaway
MSC is hard on purpose. It combines permadeath by default, a single toilet save, no tutorial, deadly AI traffic, hidden meter overflow and dozens of mundane ways to die. It makes that palatable by framing failure as dark comedy: newspaper headlines, scream and blood, buttons to pee, swear and flip people off, and achievements for humiliating deaths. Critics and players describe it as infuriating, confusing, janky and loved all at once.

### Cited Findings
- **Store tags and reviews [Primary]:**
  - Tags include Difficult, Perma Death, Funny, Comedy, Realistic, Survival and Psychological Horror.
  - English reviews: 93% positive of 37,802 all-time, and 94% of 866 in the last 30 days (as shown 20 Dec 2026).
  - — [Steam store](https://store.steampowered.com/app/516750/My_Summer_Car/)
  - [Press] GamesRadar's 1.0 headline reported about 77,000 Steam reviews at 94% positive when the game left Early Access. — [GamesRadar](https://www.gamesradar.com/games/simulation/this-ultimate-car-owning-and-permadeath-life-survival-simulator-leaves-early-access-with-77-000-steam-reviews-at-94-percent-positive)
- **Critics [Press]:** — [Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car)
  - Rock Paper Shotgun's Brendan Caldwell called it funny, detailed and very confusing.
  - Kotaku's Nathan Grayson called it janky and weird but fun.
  - RPS and Eurogamer both compared its difficulty curve to Dark Souls.
- **More press views (via search excerpts) [Press]:**
  - SCMP's review headline calls it both infuriating and liberating. — [SCMP](https://www.scmp.com/culture/arts-entertainment/article/2048901/game-review-my-summer-car-both-infuriating-and-liberating)
  - Gamegeeker says it tends to throw first-timers out before the engine even turns over. — [Gamegeeker](https://gamegeeker.com/games/my-summer-car/review?market=FR)
  - Destructoid ties the odd design to a firm commitment to realism. — [Destructoid](https://www.destructoid.com/reviews/review-my-summer-car/)
  - A review-aggregator summary says many players find it cruel and anger-inducing. — [Vaporlens](https://vaporlens.app/app/516750/my_summer_car)
- **Players and permadeath [Community]:** in a 2021 thread, a player who had just lost a save to a crash said they keep Mortal mode on because it is more fun. Another lists bug deaths among the risks. — [Steam FAQ thread](https://steamcommunity.com/app/516750/discussions/2/2950411088497410135)
- **Slapstick as content [Press]:** PCGamesN calls the humour literally toilet humour and highlights the dedicated middle-finger button. — [PCGamesN](https://www.pcgamesn.com/my-summer-car/my-summer-car-lets-play)
- **Mature content [Primary]:** the store's content notice lists pedestrians being run over, blood in crashes, an optional NPC suicide scene, frequent tobacco and alcohol use, and heavy Finnish swearing. — [Steam store](https://store.steampowered.com/app/516750/My_Summer_Car/)

### Inferences
These design levers turn frustration into fun, and each can be reproduced:
1. **Visible cause and effect.** Every death has a readable, often ridiculous cause, and the newspaper spells it out.
2. **Self-inflicted risk.** Drinking, speeding without a helmet, smoking at the pump: the player's own choices kill them, so failure feels earned and funny, not unfair. AI-traffic crashes and Pena are the exceptions players resent most.
3. **Stakes from scarcity.** One slot, toilet-only saves, and deletion at the instant of death make progress feel precious.
4. **Comic verbs.** Pee, swear, flip off and drunk speech give players a pressure valve and make clips for streamers.
5. **Opt-out with dignity.** Permadeath can be switched off (the "I am coward" achievement teases you for it), so the game serves both hardcore and casual players.

### Gaps
- Full texts of the RPS, Eurogamer, Kotaku, SCMP and Destructoid reviews were not readable (blocked or 403).
- No transcript-level YouTube evidence of the opening hours was gathered. Researcher #6 covers YouTube in depth.

---

## 10. How these player systems changed across versions (2016–2025)

### Takeaway
Most of today's survival layer was added or reshaped during 2016–2021 Early Access, in small patches:
- Stress arrived in 2017 (per a one-line patch entry).
- Fatigue stopped killing in 2018.
- Weight and alcohol tolerance came in 2019.
- Permadeath save deletion was hardened in 2020.
- New death types kept arriving through 2021 and 2025.

The 1.0 transition (30 Dec 2024 / 8 Jan 2025) brought polish rather than new systems, and the developer said no major features would follow.

### Cited Findings
All rows are from the developer's Steam posts: [Steam news feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=300&maxlength=0&format=json) [Primary], paraphrased.

| Date | Player-system changes |
|---|---|
| 24.10.2016 | Early Access launch ([Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car)) |
| 28.10.2016 | "Mortal" HUD text; non-mortal death respawns you at home; running added (Left Shift); save encryption removed |
| 30.10.2016 | Some stats reset after death; swimming lowers dirtiness; flies appear later on the dirtiness scale |
| 08.11.2016 | Night-TV raises fatigue; optional gear indicator; sewage-well death trigger reworked |
| 24.11.2016 | House lights and sewage orders saved; phone and post-order fixes |
| 19.12.2016 | You can die driving the truck; vehicles stall in water |
| 05.02.2017 | Use (F) starts sleep; sleep allowed in the truck and on the junk sofa; running builds fatigue more slowly; pub coffee lowers fatigue; shop restocks on load |
| 13.03.2017 | Intro added; Satsuma rear-seat sleeping; passing out on the island wakes you at the cottage; F2 also hides the crosshair |
| 20.03.2017 | Train added |
| 17.04.2017 | More achievements; permadeath-only achievement icons; urine aiming adjusted |
| 29.05.2017 | "Feel Alive" achievement |
| 20.06 / 31.07.2017 | Repair shop and inspection follow opening hours; more death screens |
| 04.09.2017 | **Stress added** (a one-line entry, read as the stress meter's introduction); **shower added**; sauna no longer cleans you (swimming does); no urinating while driving; 3 achievements; controls reassigned |
| 24.10.2017 | Satsuma clock needs the battery; smoking slightly lowers hunger and fatigue; card betting; encrypted keys |
| 05.12.2017 | Card games affect stress; drowning when too drunk |
| 23.02.2018 | Shop open 10–20, closed Sundays; K for conversation agreement |
| 30.04.2018 | 64-bit; death-screen statistics (permadeath only); day-counter fix |
| 18.08.2018 | **Fatigue no longer kills** (blackouts, shake the mouse); clock fixed during sleep |
| 24.10.2018 | Phone bills; wristwatch (won in a fight); respawn at the graveyard gate; weather saved; the island lowers stress |
| 09.05.2019 | **Body weight (starts at 79 kg) sets alcohol tolerance**; non-lethal bars no longer turn red; 2-second holds for vehicle sleep, windshield breaking and shopping bags |
| 20.08.2019 | Shopping bag and shop stock saved; Thursday restock |
| 15.11.2019 | Lottery; post orders and ad payments only in shop hours; urine builds up if you keep peeing on the house floor |
| 29.05.2020 | **Mortal save deleted at the instant of death**; hangover cured by alcohol and saved; kilju effects re-tuned; hold K to wave |
| 01.04.2021 | **Urinating in wrong places can kill**; jail release 06–18; jail-related death and pass-out rules |
| 24.04.2021 | Phone can't be answered with a helmet on or both hands full |
| 10.01.2022 | DirectX 11 |
| 30.12.2024 | Leaving Early Access; wasps can enter an open house; pub door locks at closing; handbrake fix; helmet bee splat |
| 08.01.2025 | 1.0 release ([Steam store](https://store.steampowered.com/app/516750/My_Summer_Car/); [PC Gamer](https://www.pcgamer.com/games/life-sim/my-summer-car-the-absurdly-detailed-finnish-life-sim-about-vehicle-maintenance-and-drinking-in-your-underpants-smashes-into-1-0-after-nearly-a-decade-in-steam-early-access/)) |
| 08.09.2025 | Funeral candles at fatal crash sites; overflow graves in the forest; peeing in the shop closes the register; electric shock from fitting the alternator or starter with the battery connected; milder storms |
| 21.09.2025 | Minor bug fixes (last MSC post in the feed as of 20 Dec 2026) |

### Inferences
- The developer grew the survival layer bit by bit and often reacted to player exploits: the Alt-F4 escape, save editing, restock gaming. The systems in today's 1.0 are the result of about 8 years of tuning, and community guides written before 2018–2020 may describe rules that no longer apply (fatal fatigue, sauna cleaning, 08–20 daily shop hours).

### Gaps
- The feed returned only the newest 50 posts (38 unique), so posts between launch (24.10.2016) and 28.10.2016, and any posts that fell outside that window, may be missing.

---

## Takeaways for a Roblox developer

- **Build needs as data, not code.** MSC's whole survival layer is six floats ticking every 45 s plus a per-item delta table (hunger, thirst, urine, stress, drunkenness, weight). Copy that pattern in a shared ModuleScript and tune it live. Compress the tempo for Roblox: MSC's ~40-minute thirst cycle is longer than many Roblox sessions.
- **Keep the hidden buffer.** Bars that pass "full" into a red overflow before death, and food that can pre-fill below zero, make harsh-looking systems forgiving. Good for younger players.
- **Make death a punchline, not a punishment screen.** A per-cause newspaper headline, gravestones that pile up in the world and candles at the crash site are cheap UI and props with big comedic payoff. They also travel well as clips.
- **Rethink saving for Roblox.** Toilet-only saving that quits to the menu cannot work as-is, because Roblox players expect autosave (DataStore) and can leave at any moment. A diegetic "save point" can still be a ritual (bonus, time skip), but persist in the background. Offer permadeath as an opt-in mode with badges, mirroring "Proud to be mortal" / "I am coward" (73.8% / 68.9% unlock rates suggest players like choosing).
- **Physical carrying is the signature, but soften it.** One-item hands, shopping bags and vehicles as cargo create emergent trips. MSC's community still modded in a backpack, so consider a small carry slot or a crate system.
- **Use the clock and the weekly calendar for pacing.** A 12× clock (5 min per in-game hour), shop hours, weekday-only services, a Thursday restock and a weekend rally create plans and deadlines without quests. Consider a faster ratio and server-wide time for multiplayer.
- **Add onboarding MSC lacks.** MSC teaches nothing (only ~36% of players ever start the car, ~14% pass inspection). Keep the "figure it out" feel with diegetic hints: hover labels like MSC's, a manual or magazine prop, an uncle NPC who gives the first errands. Add earlier milestones than "car runs".
- **Content rules.** MSC's comedy leans on alcohol, smoking, urination, swearing and gore. Researcher #9 should check what Roblox's current content-maturity rules allow before copying any of it. Plan family-friendly stand-ins (soda, energy drinks, junk food, "rest stops", cartoon wipeouts).
- **Use the cheap hold-to-act and hover-label pattern.** A 2-second hold for risky actions and an aimed hover prompt map directly onto Roblox ProximityPrompt (HoldDuration and ActionText).

---

## Gaps and unverified claims

- **Fan wiki blocked.** All "wiki, via search excerpt" facts (stat rates, item values, death thresholds, save points, the 12× clock, newspaper, passing out) were read from search excerpts, not from the pages. Exact figures should be spot-checked on the wiki or in-game.
- **Conflicts left open:**
  - Death threshold for meters: about 170% (wiki Food page), 180% (wiki attributes page), 1.5× (wiki guide page) or 200% (Gamepressure).
  - Thirst time to death: 1 h 32 min (wiki) vs 1 h 46 min (KosGames).
  - Clock: 12× (wiki, 2017 guide, Car Talk) vs about 1 real hour per day (2020 guides, probably counting sleep and save skips).
  - Clock jump per save: +2 h vs next even hour vs 1–2 h.
  - Rally: Saturday only (2017) vs Saturday and Sunday (2020).
  - Late-night ride pay: ~150 mk vs 500–675 mk.
  - Gamepressure's "R to urinate" vs P everywhere else.
- **Possibly outdated:**
  - The key-binding list is from April 2020. Controls were reassigned in 2017, and the 1.0 defaults were not confirmed.
  - The Gamepressure guide reflects the 9 May 2019 update (its index says so).
  - The Steam economy guide dates from 2017.
- **Not found:**
  - the weekday of day 1
  - sunrise time
  - the dance-hall schedule
  - the minimum fatigue needed to sleep, and sleep length
  - how much hunger and thirst rise while asleep
  - whether eating changes body weight
  - exact values for pizza, macaroni, chips, coffee, booze and kilju
  - the full list of 51 hidden achievements and their conditions
  - the full newspaper headline list
  - which "wrong places" make urinating lethal
  - the save-file path
  - the range of the random gift money
  - whether MSC has a physical wallet, calendar or manual item
- **Not reached because of the shared search budget and Steam rate limits:**
  - Reddit r/MySummerCar FAQ
  - PCGamingWiki
  - HowLongToBeat's own page
  - the top Steam beginner guides (General Guide, Big Beginner's Guide, How My Summer Car Works)
  - YouTube video metadata (views, channels, dates)
  - Finnish-language sources
- **Press items read only via search excerpts or headlines:** Destructoid, SCMP, Gamegeeker, Vaporlens, Car Talk, GamesRadar, PC Gamer 1.0 coverage, and HowLongToBeat numbers via IsThereAnyDeal.
