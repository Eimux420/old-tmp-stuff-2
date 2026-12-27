# The second play of the first hour

A second tester played `day-base-34` (94b4f60) on 27 December, as a new player would: from the first look in the van
to the first night and back home. Once on a PC, and the key parts again on the smallest phone (568 x 320, all by
touch).

Nothing blocks the game, and no script errors came up. This page lists what a player still trips over, with the chat
whose files it lies in, by the board's table. The pictures are on the developer's PC in
`morning/coder-a/second-play/`, and their names begin with the number of the find.

Somebody who knows the way needs 33 minutes for everything here: 7 to the four wheels, 11 to the village, 24 back
home, 27 until the battery is in, and 33 to the first morning.

## The finds in one table

| No. | What a player sees | Size | Whose |
|---|---|---|---|
| 1 | You look at the bread, and the button says "Buy battery 120 D" | Medium | coder-c |
| 2 | A bought battery stays on the counter, and a second tap buys a second one | Medium | coder-c |
| 3 | You are 7 D short, and nothing says how to earn them | Medium | coder-c |
| 4 | The first drive to the village is behind ice, and the moose comes out of the white | Medium | coder-a, mended |
| 5 | On a small phone the ice hint asks "Windows frozen?" and doesn't say what helps | Small | coder-a, mended |
| 6 | "You are hungry" comes back every 4 minutes, although you eat | Small | coder-c |
| 7 | At night the lights don't show the moose, so you drive into it | Small | nobody yet |
| 8 | At home with the battery in your hands the yellow mark says "Van" | Small | coder-c |
| 9 | From beside the van, the light before its lamps is a stair of white squares | Small | coder-a, mended |
| 10 | You sleep without a fire and wake up freezing | Small | house-builder |
| 11 | In the van on a small phone the goal card loses its last number | Small | coder-c |
| 12 | On a small phone, yellow marks stand behind signs and buttons | Small | ui-designer |
| 13 | Halvor's note is one step ahead of the goal card | Small | coder-c |
| 14 | The button "Lower the car" jumps to the edge as it goes | Tiny | coder-b |
| 15 | "Fill up" lies on the pump's numbers, and stays with a full tank | Tiny | coder-d |
| 16 | Three things cover each other on a small phone | Tiny | ui-designer |

## Each find

### 1. The button in the shop names other goods than you look at

Go to the middle of Mirja's counter and stop a step before you touch it.

| You stand | You look at | The button says |
|---|---|---|
| Up to 8 studs from the goods | Any of them | The right thing |
| 9 and a half studs | The rye bread, 12 D | Buy battery, 120 D |
| 9 and a half studs | The coffee, 5 D | Buy cinnamon bun, 6 D |
| 10 studs | The battery, 120 D | Buy meat pie, 18 D |
| 10 studs | The coffee, 5 D | Buy oil pump, 140 D |

Each thing on the counter has a reach of its own of 10 studs (`ShopServerService`, `REACH`). So from a step away some
are in reach and others not yet, and the button takes the nearest one that is. `whole-play-mends` made the reach
longer, which moved this spot back but didn't take it away.

**A cure:** the goods of one counter come into reach together, for example when the counter itself is near enough.

### 2. A bought battery stays on the counter

From the same spot the shop sells the battery, but hands reach only 8 studs. So the battery stands on the counter, and
the button still says "Buy battery 120 D". With enough money a second tap sold a second one at once: 240 D gone, one
battery in the hands, and one behind the button where nobody sees it. The goal card counts "1 of 2" all the same.

**A cure:** hand the thing over from everywhere the shop sells it, and ask before the same part is sold twice, as the
shop does for food already.

### 3. You are 7 D short

A player who does as the cards say spends 70 D on petrol, 120 D on the battery and 12 D on bread, and earns 80 D with
the letters. Then they have 178 D, and the card asks for 185 D. After the oil pump it is 38 D for a gasket of 45 D.
The card and the yellow mark still send them to the shop. The job board still says "Take 6 letters 80 D", and then "No
more letters today".

The logs for the shop (pull request 203) bring up to 80 D more, so they cure the money.

**What is left to do:** the card's second line says how to earn the rest, for example "Earn 7 D more, at the job
board", and the mark goes there. The board's button says when new letters come before somebody presses it.

### 4. The first drive to the village is behind ice

The page of the frost promised that the first drive is always clear. It meant the drive to the house. A new player
stops the engine there and puts four wheels on, which takes 5 to 10 minutes. After that the windscreen has all its
ice. The engine needs two and a half minutes to get warm, so the ice stays for most of the way to the village. The
moose crosses just there: on the phone the van ran into it by day, from 52 to 7 km/h.

**Mended** in `frost-mends` (pull request 207): the glass freezes only on a van that has been warm once.

### 5. The ice hint on a small phone

A warning in a car keeps only its first sentence on a small phone. So the driver read "Windows frozen?" and not that
the warm engine and the heater help. **Mended** in `frost-mends`, too: the first words say what to do.

### 6. "You are hungry" comes back every 4 minutes

The warning comes at 40%. One slice of bread lifts hunger to 52%, and 216 seconds later the red tape is back. It came
four times in eleven minutes, though the player ate a slice each time (`HungerWarnings`: the words start again once
the player has left the step).

**A cure:** the words of the first step come once, and again only after hunger was well up in between, say over 60%.

### 7. The moose at night

This is why the van fell from 71 to 2 km/h between the two signs: it ran into the moose, which crosses there on a
farm's first drive to the shop. By day and with clear glass a driver sees it 4 to 5 seconds before. At night the lamps
light neither the moose nor the sign, and it is a dark shape 2 seconds before the van is there.

**A cure:** eyes that shine in the lights of a car, and a sign that shines a little. `MooseSystem` stands in nobody's
line of the board's table.

### 8. The mark says "Van" at home

Bring the battery home and carry it out of the van. The yellow mark points back at the van, because the note still
asks for food. The Kettu in the barn is where the battery goes (`GoalPlaces`, `onFarm`: it asks what is in the hands
only for the wheels).

**A cure:** with a part in the hands, on the farm, the mark goes to the Kettu.

### 9. Squares before the lamps

The glow and the cone of light before each lamp are strips without a picture. From the driver's seat they look right.
From beside the van each one is a stair of see-through white squares, most of all at night. **Mended** in
`soft-lamp-glow` (pull request 208).

### 10. Sleep without a fire

With the stove out for hours the bed still lets you sleep, as long as the room isn't below 0 °C. In the morning the
screen says "You are freezing", and the first thing of the new day is a red warning. That follows the rules, but a new
player can't know it.

**A cure:** while the stove is out, the bed's button says so in its second line.

### 11. The goal card in the van on a small phone

"Food and battery 0 of 2" ends after "of", and so does "Pump and gasket 1 of 2". **A cure:** in a car the card has a
shorter line, such as "Food, battery 0 of 2", or smaller letters.

### 12. Yellow marks behind other things on a small phone

"Village" stands behind the sign HANDBRAKE and behind the buttons for the lights and the heater, "Van" behind the
button View, and "Kettu" behind the picture of the bread. The letter marks already keep clear of the choke (pull
request 197).

### 13. The note is one step ahead

While the card says "Eat some bread", Halvor's note says only "Start with the wheels". **A cure:** one line about the
bread stands in the note until the player has eaten.

### 14. "Lower the car" jumps to the edge

On a PC the button jumps from the car to the right edge of the screen for a moment, and falls off there. The server
takes away the point that it stands on, and the button follows a point that is no longer in the world (`_Button`,
`place`). With a finger on the button it stays, so a phone doesn't show it. **A cure:** a button whose place is gone
keeps its last spot.

### 15. The pump

"Fill up 2.5 D a litre" lies on the line of the pump's numbers that shows the money. With 50 of 50 litres the button
is still there. `jerrycan-pour` (pull request 204) works on the same button.

### 16. Small phone, small things

- The open bag covers half of the button for the use right here.
- With a wheel in the hands, the card "Wheel" covers the place on the car where it goes.
- The button Test covers the upper half of the X that closes Halvor's note. Only the test builds have it.

## What works

- **The start:** the advertisement, the first look, the cold start by the words on the screen, the drive to the house,
  and "Turn this way" for who goes wrong.
- **The house:** the front door, the stove, the bag with its red ring, and bread with one tap, also while walking.
- **The barn:** four wheels, with a bolt in under 3 seconds, "Tighten all" from the fourth wheel on, and "Lower the
  car" with the hand that reaches out.
- **The road:** the whole way to the village and back, by day and at night, by keys and by thumbs, without a crash but
  for the moose.
- **The village:** the pump, the shop, six letters for 80 D at once, and loading the van.
- **Home:** the battery and its three bolts.
- **Frost after standing:** nothing for 75 seconds, all of it after 150, and gone 30 seconds after the engine is warm
  with the heater up.
- **The night:** "Too early to sleep", "Too cold to sleep", and then the dark screen with the clock that runs to 06:00
  in 3 seconds. The woodbox is full again.
- **"Leave and come back":** the van stands at the gate, the battery is still in, the pump still in the van, and the
  goal and the petrol are as they were.
- **On the small phone** also the lamp TANK with "Petrol is low", and the four dials without anything on them.

A Studio window in the background draws only 15 pictures a second. That is Studio, and not the game.

## Not tried

- Two players or more, a real phone, and a controller.
- The other five letters on the phone. The first one was posted.
- The summer, farm 2, and the seat for the Kettu.

## Chosen while the developer slept

- Only finds in the van's own files are mended here, each on a small branch of its own. The others go to their chats
  through the tester chat, so two chats never change the same file.
- The size of a find is how much it costs a new player. "Medium" means that it takes money or a drive from them.
