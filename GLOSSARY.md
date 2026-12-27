# Cold Start

A co-op survival game about rebuilding an old car by hand in a snowed-in northern village. These
are the words the game, its code, its specs and its pull requests use. They start from the names
table in section 18 of the main plan (`docs/game-design/00_game_design_plan.md`). Never use a name
from My Summer Car or My Winter Car (main plan, section 12).

## Language

### The world

**Frostvik**:
The village and the land around it, in 1995.
_Avoid_: the town, the map (for the place)

**Lake Valkea**:
The big lake beside Frostvik, frozen all winter and open water in summer.
_Avoid_: the ice, the lake (when more than one lake could be meant)

**Northpoint**:
The old radar station and harbour across Lake Valkea.
_Avoid_: the base, the station

**Ice Road**:
The marked lane across Lake Valkea in winter, from the harbour to Northpoint.
_Avoid_: ice path, lake road

**Plot**:
One of the 8 places on a server where a farm can load.
_Avoid_: lot, land, base

**Farm**:
The house, barn, shed, sauna, yard and everything on them, saved with its owner and loaded onto a
free plot.
_Avoid_: base, home (for the whole farm)

**Farm gate**:
The opening where the lane comes onto a plot. Players and guests start there.
_Avoid_: entrance, spawn

**Yard**:
The cleared ground in the middle of a plot.
_Avoid_: farmyard, courtyard

**Loop road**:
The main road of Frostvik. It leaves the village in the west and comes back to it from the east.
_Avoid_: highway, ring road

**Lane**:
A narrow road from the loop road to one farm or one house.
_Avoid_: driveway (the piece of ground a player clears for a job)

**Piece of road**:
A stretch of road with an id, such as V1, W5 or F1. Each knows its name, its surface and which way
it goes, and will have a snow level of its own.
_Avoid_: section (of a road)

**Room**:
The inside of a building that players can walk into, such as Mirja's shop. No rain or snow falls there.
_Avoid_: interior

**Room light**:
The soft light of a room's lamps, on a winter night, on what they don't shine at, such as somebody's back. The
house has one. A room without one is as blue in there as the night.
_Avoid_: ambient, glow

**Light shell**:
Plain blocks inside the walls and over the ceiling of a finished building with a room light. Nobody sees them. They
keep the light of the sky out, which goes through a thin mesh.
_Avoid_: shell, occluder

**Inner wall**:
A wall between two parts of the house. The house stays one room for the weather and for the warmth.
_Avoid_: partition

**Owner's room**:
The small bedroom of the house with one bed, for the farm's owner.
_Avoid_: master bedroom

**Friends' room**:
The bedroom of the house with three beds, for the owner's friends.
_Avoid_: guest room (a guest is somebody who isn't of the crew)

**Furniture**:
What stands, lies or hangs in the house, from the sofa to the calendar. Nobody can take it.
_Avoid_: props, decoration

**Leaf**:
The part of a door that turns. A gate has two.
_Avoid_: door (for the part alone), panel, wing

**Snow wall**:
The high bank of snow that closes a road where the built land ends.
_Avoid_: snowbank (the low ones beside a road), barrier

**Moose crossing**:
A place on the loop road where a moose walks across. A yellow **moose sign** stands before it on both
sides.
_Avoid_: animal crossing, moose event

**Closed side road**:
A side road that nobody has ploughed. Marker poles lead into a gap in the forest, and a heap of snow and a sign
close it.
_Avoid_: blocked road, dead end

**Season**:
The time of year on a server: winter or summer, 7 in-game days each. Everyone on the server shares
it.
_Avoid_: weather (weather changes within a season)

**The turn**:
The moment a server's season changes. It is always midnight, and the next day is a Monday.
_Avoid_: season change, switch, reset

**Fade**:
The 3 seconds in which every screen goes dark and comes back. It hides the turn.
_Avoid_: loading screen, blackout

**Soft ice**:
The ice of Lake Valkea on the last evening of winter, from 18:00 until the turn, too weak for a car.
_Avoid_: thin ice (the weak zones that are there all winter), thaw

**White night**:
A summer night, when the sun stays low and gold and it never gets dark.
_Avoid_: midnight sun, dusk

**Storm**:
A blizzard in winter or a thunderstorm in summer, always announced 2 minutes ahead.
_Avoid_: storm for plain snowfall or rain

**Heatwave**:
The one very hot day of most summers, as the cold snap is the one very cold night of most winters.
_Avoid_: hot day (any day of 25 °C or more)

**Ground**:
One kind of land, such as the loop road, a field or the bog. Each kind has a terrain slot of its
own, and the season decides how it looks and which surface a wheel meets on it.
_Avoid_: surface (what a wheel meets), slot (a place on the car)

**Snow cap**:
The snow on one roof. It is a thing of its own, so the house under it stays the same all year.
_Avoid_: roof snow

**Mud level**:
How deep the mud on a stretch of road is, from 0 to 3. In winter the same stretch has a snow level.
_Avoid_: wetness (for players)

**Rowboat**:
A free two-seat boat that waits at a jetty in summer and belongs to nobody.
_Avoid_: motorboat

**In-game day**:
One day of the game's clock, 25 real minutes long.
_Avoid_: day (when a real day could be meant)

**Moment**:
A time on the server's clock, counted in hours from the midnight before the server's first day.
_Avoid_: timestamp, time (when real time could be meant)

**Dusk**:
From 15:30 to 17:00 in winter, when it gets dark and the street lamps go on. Dawn is from 07:00 to
08:30, and the lamps go off at its end.
_Avoid_: evening, sunset

**Bedtime**:
From 18:00 to 06:00, when a player can lie down in a bed.
_Avoid_: evening, night (the lamps and the night clock have hours of their own)

**Sleeper**:
A player who lies in a bed, also while they wait for the others. Once everybody on the server does, the night goes by at once.
_Avoid_: AFK player

**Test panel**:
The panel behind the button "Test" at the top right, with buttons to try the game. Only the developer
can open it.
_Avoid_: debug menu, cheat menu, admin panel

**Real day**:
A calendar day, from 00:00 UTC.
_Avoid_: day (when an in-game day could be meant)

**Work day**:
A rolling window of 25 real minutes per player that job limits count over. It is saved with the
player.
_Avoid_: shift, day

**Next delivery**:
07:00 on the next in-game morning, when orders arrive at the farm's mailbox.
_Avoid_: shipping, mail time

**Woodbox**:
The box beside the stove with the farm's logs, full again every morning.
_Avoid_: log pile, wood storage

**Woodpile**:
The pile of logs for Mirja's shop, beside the loop road at the edge of the forest. Whoever has the job takes them
there one by one. A farm will have one of its own in the woodshed, which is always "the farm's woodpile".
_Avoid_: log pile, wood stack

**Back door**:
The door in the side wall of Mirja's shop, towards the petrol pump. Nobody goes through it.
_Avoid_: side door, delivery door

**Log rack**:
The rack beside the back door for the logs that people bring to Mirja. It is empty again every morning.
_Avoid_: shelf, log stand

### People

**Halvor**:
Halvor Lind, 80, the old Ice Cup winner whose notes guide the crew.
_Avoid_: the mentor, the old man

**Paper tag**:
What Halvor hung on a broken part: why it broke, and what to do now. A player reads it while the part
is in their hands.
_Avoid_: note, label

**Halvor's note**:
A paper with the farm's next goal, beside the house door, in the barn or on the job board.
_Avoid_: quest, mission, task

**House paper**:
A paper that Halvor left on a wall in the house. It hangs there for good and has no goal.
_Avoid_: note (that is the one with the goal)

**Mirja**:
She runs the village shop, the café and the job board.

**Oskari**:
The mechanic. He sells new parts, takes orders, repairs and runs the Road Check.

**Bengt**:
He runs the scrapyard: used parts, scrap, tows and lake recovery.

**Greta**:
Greta Holm, who runs the races, the licence and the Ice Cup.

**Eino**:
The fisherman, on the ice in winter and on the harbour beach in summer. He sells fishing gear and
buys fish.

**Pekka**:
The plow driver. He gives the snow and grass jobs and lends job trucks.

**Constable Nyberg**:
The village policeman. He runs spot checks and gives fines and leaflets.
_Avoid_: the cop, police (for him alone)

**Mrs Aho**:
The 85-year-old neighbour whose errands pay in daler and cinnamon buns.

### Players

**Crew**:
Up to 4 players sharing one farm.
_Avoid_: team, party, squad, group

**Owner**:
The player whose save holds the farm. The crew plays on the owner's farm.
_Avoid_: host, leader

**Crew member**:
A player in a crew who is not its owner.
_Avoid_: helper, guest

**Visitor**:
A player from another crew on your farm.
_Avoid_: guest, stranger

**Need**:
One of warmth, hunger, thirst and energy, each shown as a bar.
_Avoid_: stat, meter

**Warmth**:
The need for body heat, the bar the cold drains.
_Avoid_: temperature, heat (for the player)

**Hunger**:
The need for food. Its bar shows how full a player is, so eating makes it go up.
_Avoid_: food bar, satiety

**New player**:
Somebody in their first 45 minutes of all play. The cold takes less from them, and some words come only
for them. Code says rookie.
_Avoid_: beginner, newbie

**Portion**:
What a player eats in one go. A rye bread has four, and a pie is one.
_Avoid_: bite, charge

**Backpack**:
The eight places in which a player has their food. It is a list, and nobody sees it on their back.
The button on the screen says "Bag", because it is short. Code and pages say backpack.
_Avoid_: inventory, bag

**Food button**:
The button Bag while its player is hungry. It shows a food from the backpack, and one tap eats a portion
of it. In a seat it comes by itself, because there is no bag.
_Avoid_: quick slot, hotbar

**Buff**:
What a hot food or drink still does against the cold for some minutes.
_Avoid_: effect, boost

**Exposure**:
How cold or warm the place is that a body meets, in °C: the air, made colder by the wind, or the air
of a room or a cabin.
_Avoid_: feels like, outside temperature

**Shelter**:
A place with an air of its own that a player can be in: the house, the barn or a car's cabin.
_Avoid_: zone, warm place (the barn isn't warm)

**Frostnip**:
What 10 seconds of nearly empty warmth bring: slow walking, no running and slow hands, until the
player is warm again.
_Avoid_: frostbite, freezing

**Hot**:
Too warm, so thirst drains faster. A player is Hot or not; it has no bar.
_Avoid_: too hot (the sauna), overheated (for engines), heatstroke

**KO**:
Knocked out: a bar ran out and the player is downed for 90 seconds until someone revives them.
_Avoid_: death, dead, dying

**Faint**:
What an empty bar does in Phase 1, before there are KOs: the screen fades and the player wakes up at
home, with no bill.
_Avoid_: pass out, KO (until Phase 2)

**Know-how**:
What a player has learned about one part type, at level 0, 1 or 2.
_Avoid_: skill, XP, experience

**State**:
What a player is doing: walking, carrying, sitting, bolting, reading, or nothing because they are down.
It decides which keys work.
_Avoid_: mode (Work mode is a camera)

**Slow-down**:
What makes a player walk slower for a while, such as a heavy part or hunger. Several of them multiply.
_Avoid_: debuff, penalty

### The car

**Kettu**:
The Nordia Kettu 1300, the 1978 project car in the barn.
_Avoid_: the car (when another vehicle could be meant)

**Valko**:
The Valko 1800, the farm's work van.
_Avoid_: truck, car

**Unstuck**:
The button that sets a stuck vehicle upright, or back on the nearest road. The server decides when it is stuck.
_Avoid_: reset, flip, respawn

**Van post**:
The post at a farm's gate that brings the farm's van home while it is away, and gives an empty one 5 litres of petrol.
_Avoid_: bell, recall

**Cargo bay**:
The space behind the Valko's front seats, where cargo and the box are.
_Avoid_: boot (the Kettu has one), trunk, loading area

**Cargo place**:
One of the 4 places in the Valko's cargo bay where a thing can lie, numbered 1 to 4.
_Avoid_: slot (a place on the car for a part), cargo slot

**Parts box**:
One of the wooden boxes in the barn, such as MOTOR, with parts of the Kettu in it. Its **list** shows what is inside.
A **nailed box** stays shut until the story opens it.
_Avoid_: crate (its block in the code), chest, container

**Box seat**:
The Valko's fourth seat, a wooden box in the cargo bay.
_Avoid_: back seat, cargo seat (for players)

**Named point**:
A place on a vehicle with a name that stays the same in every model of it, such as `cargo_1` or
`headlight_l`. Things find their place by it.
_Avoid_: anchor, socket, marker

**Tuisku**:
The farm tractor.

**Part type**:
One kind of part in the catalog, with an id that never changes, such as `carb_single`.
_Avoid_: part id, model, item type

**Part**:
One real part on one farm, with its own condition and bolts.
_Avoid_: item (for a car part), component

**Thing**:
Whatever a player can carry in their hands and load into the van: a part, and later goods from the shop. It is
always in one place.
_Avoid_: item (in what the player reads), object

**Gloved hand**:
What players see of their own hands in first person: a work glove and a piece of sleeve in their crew colour. The hands of
their body are hidden there. Both hold what a player carries, and the right one reaches out for what they use.
_Avoid_: arm (that is the body's), view model

**Hand place**:
The point on a thing where one hand of whoever carries it goes. Each device finds it from the shape of the thing.
_Avoid_: grip (that is the tyres'), handle

**Sway**:
How a carried thing moves in the hands: it stays behind when the body turns and dips with the steps, more for a heavy one.
Only whoever carries it sees that.
_Avoid_: bob, wobble

**On its blocks**:
How the Kettu stands in the barn at first: on four wooden blocks and without its wheels. **Lower the car** lets it
down on its wheels for good.
_Avoid_: on jacks, on stands, lifted

**Slot**:
The place on a vehicle where one part fits, such as the carburettor's place.
_Avoid_: socket, mount, position

**Fitted**:
In a slot of a vehicle, with its plugs connected.
_Avoid_: installed, attached, mounted

**Plug**:
Where an electric part joins the wiring loom. The Kettu's loom takes 9 plugs.
_Avoid_: connector, socket

**Fit first**:
The parts that must already be fitted before a part fits.
_Avoid_: prerequisite, dependency

**Install level**:
The order in which a vehicle is rebuilt when its farm loads, level 1 first.
_Avoid_: order (an order is buying from Oskari)

**Engine stand**:
Where the engine is built in the barn before the hoist lifts it into the Kettu. It takes parts as a car does,
and starts with the bare block.
_Avoid_: workbench (the workbench rebuilds parts)

**Turned place**:
A place in a yard where a thing stands leaning, such as a wheel against the barn's wall. A thing that was in one
stands so again when its farm comes back.

**Bolt step**:
One of the 8 steps of a bolt, from loose (0) to tight (8).
_Avoid_: turn, notch

**Bolt score**:
A part's tightened steps divided by all its steps. Resting is 0%, loose 1 to 49%, snug 50 to 99%
and tight 100%.
_Avoid_: tightness

**Ring**:
The circle on the screen that stands for one bolt in Work mode. A player holds it to turn the bolt.
_Avoid_: bolt button, bolt icon, marker

**Ghost**:
The see-through shape of the part in a player's hands, shown at its slot: yellow when it fits, grey
when something else has to come first. For the wrong part or a taken slot there is a red X instead.
_Avoid_: outline, preview, hologram

**Lift off**:
Taking a part off the car into the hands, once all its bolts are loose.
_Avoid_: remove, detach, unmount

**Tool board**:
The blue board on the screen in Work mode where the hand tool a player works with hangs.
_Avoid_: tool menu, tool wheel

**Undo**:
Taking a part back within 10 seconds of fitting it, whatever its bolts are.
_Avoid_: cancel, revert

**Tighten all**:
Tightening every bolt of a part with one button. It comes at Know-how 2.
_Avoid_: auto-bolt, quick bolt

**Condition**:
How good a part still is, from 0 to 100.
_Avoid_: health, durability, HP

**Quality**:
Whether a part is used, new or racing.
_Avoid_: rarity, tier

**Extra value**:
A number a part holds beyond its condition and bolts, such as its oil level or tyre pressure.
_Avoid_: stat, property

**Crash zone**:
Where crashes reach a part: front, rear, side, under or roof. A part in the cabin is never harmed
by a crash.
_Avoid_: hitbox, damage area

**Broken**:
A part that must be replaced or rebuilt.
_Avoid_: destroyed, dead

**Start kit**:
The list of everything that a new farm has of the Kettu and where it lies. It is made from the barn
states, with what Phase 1 does in its own way.
_Avoid_: starter pack, loadout

**Barn state**:
How each of the Kettu's parts is when a farm's barn first opens: good, broken or missing, and where
it lies.
_Avoid_: start state, spawn state

**Cracked**:
A broken part that can never be rebuilt or repaired: cracked, split or frozen.
_Avoid_: destroyed

**Rebuild kit**:
A kit that brings a part back to 75% condition at the workbench.
_Avoid_: repair kit

**Upgrade**:
A part that replaces a stock part or brings a new slot, sold once the Kettu is road legal.
_Avoid_: mod, tuning part

**Find**:
A free part waiting in the world: a fixed find is always in the same spot, once per farm, and a bin
find is random and refills every 7 in-game days.
_Avoid_: loot, drop

**Cheap path**:
The cheapest way to finish the Kettu, with finds and used parts: 3,525 D.
_Avoid_: budget build

**Grime**:
The dirt on a car's body panel: clean, dusty or muddy.
_Avoid_: dirt (dirty engine oil), mud level (for roads)

**Studded tyre**:
The tyre with metal studs, best on ice and allowed on roads in winter only. Race studs are another
tyre, for Open races.
_Avoid_: studs (alone, a stud is a length)

**Work mode**:
The close-up camera for fitting and bolting parts.
_Avoid_: build mode, repair mode

**Covered slot**:
A slot whose bolts nobody gets at right now, such as those of the driver's seat behind a shut door.
_Avoid_: blocked (another part goes first), held (its part carries the car)

**Cold start**:
Starting a cold engine by hand: choke, crank and catch.
_Avoid_: ignition, starting

**Choke**:
The knob that gives a cold engine extra petrol, from in (0%) to all the way out (100%).
_Avoid_: mixture (what the engine makes of it)

**Crank**:
One go at starting an engine, from pressing Start until the driver lets go or it catches.
_Avoid_: attempt, turnover

**Catch**:
The moment a cranked engine begins to run by itself.
_Avoid_: ignite, fire up

**Cough**:
A cranked engine firing once without catching. The choke is close to right, so keep going.
_Avoid_: backfire, misfire (a running engine does that)

**Flooded**:
An engine with too much petrol on its spark plugs to catch, until they are half dry again.
_Avoid_: drowned, wet

**Clear-flood trick**:
Drying a flooded engine by cranking it with the choke in and the gas all the way down.
_Avoid_: unflooding

**Stall**:
An engine stopping by itself, not because the driver turned it off.
_Avoid_: die, cut out

**Starting set**:
The controls on the driver's screen while the engine is off and the van stands: choke, Start and gas.
_Avoid_: start screen, engine menu

**Driving set**:
The controls on the driver's screen while the engine runs or the van rolls: steering, brake and gas.
_Avoid_: drive screen

**Key list**:
The tape at the bottom right that tells a new driver the keys that stand on no button, until they have driven a while.
_Avoid_: controls list, hints

**Start helper**:
The three lights that show the driver how the battery, the choke and the petrol are.
_Avoid_: hints, start lights

**Tank dial**:
The small dial TANK on the van's dashboard that shows how much petrol is left. Its word lights up at 6 litres.
_Avoid_: fuel gauge (the light Fuel of the start helper is about the spark plugs), petrol meter

**Tail light**:
The red light at the back of a car while its headlights are on.
_Avoid_: rear light, backlight

**Brake light**:
The brighter red at the back of a car that brakes, or that stands with its driver in it.
_Avoid_: stop light

**Reversing light**:
The white light at the back of a car that backs up.
_Avoid_: backup light

**Heater**:
What blows the warmth of a car's engine into its cabin. The driver of the van can turn it up. The Kettu's is a part.
_Avoid_: heating, air conditioning

**Windscreen frost**:
The ice on the windscreen of a car that stood in the cold with its engine off. A warm engine melts it.
_Avoid_: frost (alone, that is on the screen of a cold player), frozen glass

**Choke helper**:
The driving assist that pushes the choke in by itself as a running engine warms up.
_Avoid_: automatic choke

**Arrival**:
The moment a player appears in the world: at the wheel, beside the driver, at the gate, or in bed at home.
_Avoid_: spawn, respawn

**Big prompt**:
The big words for somebody who never started an engine, one thing to do at a time: PULL CHOKE, then HOLD TO START.
_Avoid_: tutorial, hint

**First cold start**:
A player's first start of a van in their life, which always works within three tries.
_Avoid_: first start, tutorial start

**First spark**:
The first time the Kettu's engine runs for 10 seconds.
_Avoid_: first start

**Road Check**:
The car inspection at Oskari's garage, 20 checks on the car's parts.
_Avoid_: inspection, MOT, TÜV

**Sticker**:
The Road Check pass on the plate, good for 30 in-game days.
_Avoid_: licence (Greta's card), registration

**Road legal**:
Having a sticker that is still good.
_Avoid_: street legal

### The screen

**Use**:
Something a player can do where they stand, such as opening a door, picking up a part or sitting down.
It has a place and words. The button does the best one.
_Avoid_: interaction, prompt, action

**Reach**:
How near a player has to be to use something.
_Avoid_: range, radius

**Dot**:
The small scrap of tape on something in reach while the button is on something else.
_Avoid_: marker, icon

**Borrow**:
Taking the camera, the thumbstick, the chat, jumping or the seats' buttons from the player for a while,
as a seat or Work mode does. It goes back to normal after the last borrower.
_Avoid_: lock, disable, hijack

**Unit**:
The measure for everything drawn on the screen: a pixel on a phone and on a 1080p screen, and more on
larger ones.
_Avoid_: pixel (for a size we write)

**Goal**:
The one short line at the top that says what to do next. A new player has a second line below it, which
says where or how. Everybody else has one only while they have to eat or lower the car first: then the
goal itself stands there.
_Avoid_: quest, objective, task

**Warning**:
The one message in big words that tells a player to act, or why something they tried doesn't work. Only
the most important one shows.
_Avoid_: toast, notification, popup

**Hunger warning**:
One of the three warnings on the way to an empty hunger bar. The first is only for new players, and the
last stays until they eat or faint.
_Avoid_: hint, tutorial

**Place mark**:
The yellow strip with a word over the place where a new player goes next, such as "House". The mailboxes
of the letters have the same mark with an envelope, and they are for everybody. So have the woodpile and the
log rack for whoever brings logs.
_Avoid_: waypoint, marker, hint

**Pointer**:
The strip of cream tape with a red pen arrow that tells a new player what one thing on the screen is for,
such as the button Bag. There is only one at a time.
_Avoid_: tutorial, hint, tooltip

**Thank-you card**:
The card that thanks the owner of a farm, once in the farm's life, when they get out of the Kettu and its
dashboard glows. It is from the people who make the game.
_Avoid_: ending, credits, note (the notes are Halvor's)

### Driving

**Chassis**:
The driving physics that every vehicle shares: springs, tyres, brakes and weight, as numbers in and
numbers out. A vehicle's own numbers make it a Kettu or a lorry.
_Avoid_: car controller, vehicle physics, suspension (for the whole)

**Surface**:
What a wheel stands on, which sets how well it grips: dry asphalt, gravel, loose gravel, grass or
earth, mud, packed snow, fresh snow, slush or ice.
_Avoid_: ground (the kind of land), terrain (for the grip)

**Grip**:
How hard a tyre can hold on a surface, as a part of the weight on the wheel. 0.45 means a wheel with
200 kg on it holds with 90 kg.
_Avoid_: friction, traction

**Load**:
The weight on one wheel at this moment. It moves forwards when the car brakes and outwards in a bend.
_Avoid_: pressure, weight (for one wheel)

**Slip**:
How fast a tyre rubs over the surface, as a part of the car's speed. Every tyre that pulls, brakes
or steers slips a little, and it holds best at a small slip.
_Avoid_: wheelspin (for the number)

**Slide**:
When a tyre slips more than it can hold, so it loses part of its grip.
_Avoid_: drift, skid

**Assist**:
Help with driving that a player can switch on and off: the steering assist, the automatic gearbox,
the grip helper and the brake helper.
_Avoid_: driving aid, cheat

**Tow rope**:
The rope between two cars, from the tail of the first one to the nose of the second. A car hangs on
one tow rope at most.
_Avoid_: tow bar, cable, hitch

**Tow car**:
The car in front on a tow rope, which pulls the other one: the towed car.
_Avoid_: tower, tow truck (Bengt's lorry)

### Money and work

**Daler**:
The money, written D.
_Avoid_: dollars, coins, credits

**Cash**:
The dalers a player has on hand. It never goes below zero.
_Avoid_: balance, wallet

**Petrol pump**:
The pump in the village, just past Mirja's shop, that fills the tank of the vehicle beside it.
_Avoid_: fuel pump (a part of the engine), gas pump, petrol station

**Counter**:
Where a shop's samples stand with their prices, and where what you bought is put out for you.
_Avoid_: desk, till, shop menu

**Slate**:
What a player owes for tows, lake recovery and fines when their cash runs out, at most 500 D.
_Avoid_: debt, loan, tab

**Order**:
Buying a part from Oskari, or from the post office catalogue, for the next delivery.
_Avoid_: purchase (for an order), install order

**Used price**:
Bengt's price for a used part, from its new price and its condition.
_Avoid_: second-hand price

**New only**:
A part type Bengt never sells used: head gaskets, spark plugs and brake lines.
_Avoid_: single-use

**Job**:
Paid work from the job board, the farm phone, the giver or the radio.
_Avoid_: quest, mission, task

**Starter job**:
Every new player's first job: one letter for each of the village's six mailboxes. The job board has
new ones every in-game morning.
_Avoid_: tutorial, first quest

**Logs job**:
The second job on the job board, once a player has done the letters: 8 logs a day from the woodpile to the log rack,
and 10 D for each.
_Avoid_: firewood job (Ritva's orders, which come later), wood quest

**Crew pay**:
The pay rule for jobs done together: each extra helper adds 50% to the total, split equally.
_Avoid_: bonus

**Daily favour**:
An extra 100 D for the first job a player finishes each real day.
_Avoid_: daily bonus, daily reward

**Winter list**:
Halvor's four things to have ready before the snow.
_Avoid_: checklist (the car's "won't start" list), quest

### Saves

**Save**:
Everything stored for one player: their cash and their farms.
_Avoid_: profile, player data, slot (that is a place on the car)

**Record**:
Everything the game has to remember about one farm or one player. A save holds one of the player and
one of each of their farms.
_Avoid_: data, state, profile

**Drawer**:
The part of a record that belongs to one system, such as the money of a player. No other system
changes it.
_Avoid_: section, table, field

**Id**:
The name of one thing that nothing else on any farm has: its farm, a dot and a number.
_Avoid_: uid (outside code), key

**Place**:
Where a thing is: on a vehicle, on an engine stand, in a box, a backpack, a cargo place or somebody's
hands, on the ground, or in the Lost and Found.
_Avoid_: location, position (that is the numbers of a thing on the ground)

**Schema**:
The number of a save's shape. It goes up by one with every change that an older server could not
read.
_Avoid_: version (Roblox keeps versions of each save, and those are backups), format

**Migration**:
Bringing a save of an older schema up to the newest one, one step for each schema.
_Avoid_: upgrade (that is a car part), conversion

**Original**:
A save as it was before its migration. It is put away before the migration counts.
_Avoid_: backup, copy

**Session**:
One server's hold on one save. No other server can write that save until the session ends.
_Avoid_: lock, claim (for the whole time)

**Last write**:
The write that ends a session, when the player leaves or the server closes.
_Avoid_: final save, logout save

**Test save**:
A save of one schema that stays in the repository for good. The specs bring every test save up to
the newest schema.
_Avoid_: sample, example save

### Racing

**Ice Cup**:
The big race on the ice of Lake Valkea, the long goal of the game. It is held in winter only.
_Avoid_: the final, the championship

**Gravel track**:
Greta's summer race track, on land near her hut.
_Avoid_: dirt track, rally stage

**Gravel Cup**:
The weekend cup of summer, on the gravel track.
_Avoid_: summer cup, Ice Cup (for a race on gravel)

**Class**:
One of Stock, Modified and Open, the rules a car must meet to race.
_Avoid_: tier, league

**Licence**:
Greta's card, stamped for each podium in a Stock race.
_Avoid_: sticker
