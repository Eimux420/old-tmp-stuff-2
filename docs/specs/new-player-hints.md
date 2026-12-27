# What a new player is told in the first half hour

The developer played on 24 December and wrote: "I died from hunger, bro, what, there was nothing telling me to eat. A kid
who would play would get hungry and leave. This game needs a better tutorial for new players, only for new."

This is a plan with drawings. Nothing of it is built yet. The sheets lie in the folder `morning\ui-designer` on the
developer's PC:

| Sheet | What it shows |
|---|---|
| `16 Where I was lost.jpg` | Twelve pictures from the real first half hour, each with its cure |
| `10 The first half hour.jpg` | Every new help in the order it comes, with its minute |
| `11 Where do I go.jpg` | The second line on the card and the yellow marks |
| `12 Eat before you work.jpg` | The pointer, the first bread, and one tap to eat |

## What I met when I played it

I played `day-base-20` in Studio on 27 December, from the gate to the first letter, in 18 minutes. I touched nothing for
three seconds, and then did only what the game says. A script pressed my keys and my mouse, so a child takes longer. The
minutes count from pressing Play, and the numbers of the pieces are those of the list further down.

| Minute | What happened | What nobody said | Piece |
|---|---|---|---|
| 0:50 | The card says "Light the stove". I drive straight ahead and stand in front of the barn | That the stove is in the house, and which house is mine | 4, 5 |
| 1:20 | I look for the stove in the barn, and the card stays the same | That this is the wrong house | 5 |
| 1:50 | Halvor writes "The Kettu is in the barn" | What a Kettu is. The words "the orange car" come at minute 5, on the page about the wheel | 2 |
| 2:40 | The stove burns. Two steps away from it the red tape says "cold" again, until the room is warm | To stay close to the stove | 7 |
| 3:30 | I open the bag. It is empty: "Mirja sells food at her shop" | Anything about food before that. There is none on the farm | 2 |
| 5:00 | "Take a wheel from the barn wall". They lean behind the open door, and I don't see them | Which wall | 4, 5 |
| 6:50 | Four bolts are tight, and the close view stays | That I am done. "Back" is small, in the corner | 6 |
| 9:10 | "Lower the car. Food and battery 0 of 2" are two goals on one line. I stand at the rear, and the button is only at the nose | Where to press | 4, 5 |
| 10:00 | A battery lies in the barn, and the card asks for one. So I fit it, and get three yellow checks | That it is dead and doesn't count. "Broken" stands only on the button to pick it up | 3 |
| 11:00 | I sit in the van and look at the barn. The gate is behind me, and it gets dark | Which way the village is, and that the van has lights | 5, 7 |
| 12:10 | At the end of the lane a road sign says "Village 1.3 km" | Nothing is missing here | |
| 13:40 | I stop in the village beside a neighbour's house. It is night, and the shop's sign is dark | Which house is the shop | 5 |
| 14:40 | I buy bread. The money goes down, and the card says 1 of 2 | That the bread is in the bag now, and that I can eat it. My hunger is at 50 % | 1, 7 |
| 15:00 | I click on the bread in the open bag and eat one slice, 12 % | That a click eats it | 7 |
| 15:15 | The new battery is in my hands, and the card says "Deliver the letters" | Which letters, and where the battery goes | 4, 5 |
| 16:00 | "Take 6 letters", then "Follow the yellow marks", and the first one is posted | Nothing is missing here. These marks teach best of all | |
| Later | At home the new battery doesn't go in, because the dead one is there: "This spot is taken" | To take the old one out first | 3 |

Four more things:

- **The way home:** the road sign in the village says "Koivuranta". That is the player's own farm, and nobody tells them.
- **On a phone** (844 x 390) the yellow marks of the letters lie on the thermometer and on the button Drive.
- **On the smallest phone** (568 x 320) the card lies on the slice of bread while you drive.
- **On a PC** nothing says that Shift runs. A phone has a button for it.

Since then `day-base-22` has the red tapes at 40 %, 20 % and 7 % hunger, "Eat something" on the card at 20 %, and large
gauges while driving on a PC. So nobody faints without a word any more. This plan is about the time before that: a new
player learns to eat while it is still easy.

## The plan in four lines

1. **The card says what to do.** For a new player it gets a small second line that says where or how.
2. **A yellow mark says where that is.** It is the mark of the letters, with a word on it.
3. **A pointer says what a thing on the screen is for.** It is a strip of tape with a pen arrow. There are only five of them.
4. **The red tape warns,** as it does today. It always comes first.

## The timeline

The minutes are from that play, and after minute 16 a guess from the play tests before. **New** is what this plan adds.

| Minute | Where | What they need to know | What says it | On a PC | On a phone |
|---|---|---|---|---|---|
| 0:00 | The game loads | Why they are here | The newspaper ad | FREE FARM. Must take the car. Car does not run. | The same |
| 0:10 | At the wheel, at the gate | How to start an engine | The big prompts | PULL CHOKE [C], then HOLD TO START [F] | The same without keys |
| 0:25 | The engine runs | How to drive | The key list (`keys-once`) | W gas, S brake, A D steer | The pads have their words |
| 0:25 | The engine runs | Where to go | **New:** second line and mark | Card: Light the stove, *Drive to the house*. Mark: House | The same |
| 0:50 | The van stands in the yard | How to get out | **New:** pointer at Get out | Get out here [X] | Get out here |
| 1:05 | On foot | Which house, and which door | **New:** the mark stays over the door | Card: *It is in the house*. Mark: House, then Stove | The same |
| 2:40 | At the burning stove | What the thermometer is | **New:** pointer at the thermometer | You get warm. *Stay close to the stove* | The same |
| 2:45 | At the burning stove | That they should eat | **New:** the card, before the wheels | Eat some bread, *It is in your bag* | The same |
| 2:50 | At the burning stove | What the slice of bread is | **New:** pointer at the slice | You get hungry. *Eat before you work* | The same |
| 2:55 | At the burning stove | Where the food is | **New:** pointer at Bag | Open your bag [B] | Open your bag |
| 3:00 | The bag is open | How to eat | **New:** pointer at the bread | Eat some bread. *Click on it* | Eat some bread. *Tap it* |
| 4:30 | On the way out | Where the car is | **New:** second line and mark | Card: 1 of 3: Take a wheel, *From the left barn wall*. Mark: Barn, then Wheels | The same |
| 5:20 | In the barn | What to do with the wheel | The page about it, and the card, **new** in two lines | 2 of 3: Put it on, *On the orange car* | The same |
| 6:50 | The bolts are tight | That the wheel is done | **New:** a red ring around Back | Back [Q] | Back |
| 9:10 | Four wheels are on | That she stands on blocks | The card, **new:** this goal alone | Lower the car, *Hold the button in front*. Mark: Kettu | The same |
| 9:40 | In the barn | Where food and a battery are | **New:** second line and marks | Food and battery 0 of 2, *Buy them in the village*. Marks: Van, then Village at the gate | The same |
| 10:00 | The dead battery in the hands | That it is dead | **New:** its page | Broken battery. It is dead. Buy a new one at Mirja's shop. | The same |
| 11:10 | At the wheel, the street lamps are on | That there are lights | **New:** pointer at Lights | It gets dark. *Turn the lights on* [L] | It gets dark. *Turn the lights on* |
| 12:10 | At the end of the lane | Which way | The road sign | Village 1.3 km | The same |
| 13:40 | In the village, at night | Which house | **New:** second line and mark | Card: *At Mirja's shop*. Mark: Mirja's shop | The same |
| 14:00 | Anywhere, hunger under 40 % | That they have to eat now | The red tape (`hunger-warning`) | You are hungry. Eat from your bag, or buy bread at Mirja's shop in the village. | The same |
| 14:00 | Anywhere, also in a seat | How to eat quickly | **New:** the button Bag turns into the food | Eat bread [B], *3 slices* | Eat bread, *3 slices* |
| 14:40 | At the counter | What it costs | The signs on the counter | Rye bread 12 D, Battery 120 D | The same |
| 15:15 | The battery in both hands | Where to put it | **New:** second line and mark | Deliver the letters, *Load the battery first*. Mark: Van | The same |
| 16:00 | In the village | How to earn money | **New:** second line and mark | *Take them at the board*. Mark: Jobs | The same |
| 16:10 | With the letters | Where they go | The six marks, as today. **New:** the card counts | *6 letters left* | The same |
| 20:00 | The letters are paid | Where the parts are | **New:** second line and mark | Pump and gasket 0 of 2, *At Mirja's shop, 185 D* | The same |
| 21:00 | In the van | Which way home is | The road sign. **New:** second line | Battery and seat 0 of 2, *Home is Koivuranta* | The same |
| 23:00 | In the barn | Where the parts go | The page about each. **New:** what to do with the old battery | Take the old one out first | The same |
| 25:00 | At the Kettu | How to sit in her | The card and the big button | Sit down [E] | Sit down |
| 27:00 | She glows | That this was a good day | Halvor's last note | That is a good day's work. Go in and eat something warm. | The same |

## The words

A second line has at most 24 letters, and a pointer at most four words with the marker and 24 letters below.

### The card and the marks

| The card | The second line | The yellow mark |
|---|---|---|
| Light the stove | In the van: *Drive to the house*. On foot: *It is in the house* | House, and inside: Stove |
| Eat some bread | *It is in your bag* | None, the pointer shows the bag |
| 1 of 3: Take a wheel | *From the left barn wall* | Barn, and inside: Wheels |
| 2 of 3: Put it on | *On the orange car* | Kettu |
| 3 of 3: Four bolts | *Press Work on wheel*, for who left the close view too early. It opens by itself | None |
| Wheels 1 of 4 | *The same way again* | None |
| Lower the car | *Hold the button in front* | Kettu, at her nose |
| Food and battery 0 of 2 | At home: *Buy them in the village*. In the village: *At Mirja's shop* | Van, then Village at the gate, then Mirja's shop |
| Deliver the letters, with the battery in both hands | *Load the battery first* | Van |
| Deliver the letters | *Take them at the board* | Jobs |
| The same, with letters | *6 letters left* | The six marks, as today |
| Pump and gasket 0 of 2 | *At Mirja's shop, 185 D* | Mirja's shop |
| Battery and seat 0 of 2 | Away from home: *Home is Koivuranta*, with the farm's own name. At home: *In the barn* | At home: Barn |

"Eat some bread" is the only goal that is new. It stands there for a new player who has food and has never eaten, from the
burning stove until they eat or take the first wheel. Everybody else keeps the card as it is today, in one line.

### The five pointers

| Pointer | Comes when | Goes when |
|---|---|---|
| **Get out here** | The van stands and the place of the goal is less than 40 studs away | They got out once |
| **You get warm.** *Stay close to the stove* | The stove burns and they stand in the room | 8 seconds, or they leave the room |
| **You get hungry.** *Eat before you work*, then **Open your bag**, then **Eat some bread.** *Tap it* | The one before is over, hunger is under 90 % and food is in the bag | They ate one slice |
| **It gets dark.** *Turn the lights on* | The street lamps are on and they drive without lights | The lights are on |
| A red ring around **Eat bread**, without words | The button turned into the food for the first time | They ate |

### Halvor

Only his first note changes, and everybody reads it: "Light the stove and eat. There is bread in your bag. The Kettu is the
orange car in the barn."

## The rules

1. **Only while `IsRookie` is true,** the first 45 minutes of all play (`hunger-warning`). A friend who is not new sees
   none of it, on the same farm at the same time.
2. **Never twice.** A mark and a second line belong to a goal, and a farm never gets the same goal again. A pointer is
   written into the player's record once they did what it says. Who did it by themselves never sees it.
3. **One at a time.** Red tape hides the pointer, and it comes back after it. While somebody reads a note, looks into a box
   or bolts, there is none.
4. **It never stops anybody.** No dark screen, no button to click away, and taps go through the tape.
5. **It works without reading.** The ring, the arrow and the picture say the same as the words.
6. **It never lies on a gauge or a button,** and not on the thumbstick. A mark for something that you don't see waits at the
   edge of the screen, between them. The marks of the letters follow this rule, too.
7. **On the road there is no mark.** The road signs are good, and a straight line would lead through the forest.
8. **On a phone so small that the second line would be under 14 units, it goes.** The mark says the same.

## The first bread

Today a new player has a full stomach and an empty bag. The first word about food comes after four wheels, and nothing on the
farm can be eaten. The plan lets them eat once in the first minutes, while they stand at the warm stove:

- One rye bread is in their bag when they play for the first time. It has four slices of 12 %.
- They start with 75 % hunger and not 100 %, as they start with 55 % warmth so that they feel the cold. At the stove the
  slice on the screen has one bite, and after one tap it is whole again.
- So they know three things: what the slice is, where food is, and how to eat.

Hunger falls by 3.35 % a minute. That gives, by calculation:

| At the stove they eat | The red tape at 40 % comes | Where they are then |
|---|---|---|
| Nothing | Minute 10 | In the barn, with bread in the bag |
| One slice | Minute 14 | In the village, with three slices in the bag and the shop beside them |
| All four slices | Minute 21 | In the van or at home |

## Small pieces for the coders, best first

| | Piece | Why it is worth it | System and files | About how big |
|---|---|---|---|---|
| 1 | **One tap to eat.** Under 40 % the button Bag turns into the food: its picture, "Eat bread", "3 slices". It is there in a seat, too | The red tape says "Eat from your bag", and in a seat there is no bag. The van is where players spend the longest time | `BackpackSystem`: `_BackpackViewSetup/BackpackButton` and `init`, a rule with a spec that picks the food (what is begun first, then the cheapest). In a seat there is room left of Stop, on the smallest phone as well | 100 lines. The server allows it already |
| 2 | **The first bread** | Without food in the bag nobody can learn to eat | `Shared/Sim/Needs.forNewPlayer` (hunger 75), `BackpackSystem/_BackpackSetup` (one bread at the very first start), `StorySystem/NoteCatalog` (one line) | 25 lines |
| 3 | **The dead battery says so** | A new player fits it, the card still says 0 of 2, and later the new one doesn't go in | `PartSystem`: a page for a broken part in `_PartSetup` and `_NoteCard`, and "Take the old one out first" in `_Offers` for "This spot is taken". A broken part that was fitted must not count as fitted once, or the new battery has no page | 40 lines |
| 4 | **The second line on the card** | Says where and how, at every goal, and needs no new picture | `StorySystem`: `NoteRules` and `_StorySetup` write a second attribute beside `StoryLine`, and "Lower the car" stands alone. `HudSystem`: `HudClientService:SetGoal(words, more)` and `_GoalNote` | 100 lines |
| 5 | **Yellow marks for places** | A child who can't read finds the house, the wheels and the shop | `JobSystem/MarkRules` moves to a shared place and keeps the marks away from gauges and buttons. `StorySystem` writes the place of the goal beside its line, and one small view draws the mark | 120 lines |
| 6 | **Done with the bolts** | The close view stays when all is tight, and the card says "four nuts" where everything else says bolts | `PartSystem/_Hud`: a red ring around Back. `StorySystem/NoteRules`: one word | 15 lines |
| 7 | **The pointer** and its five uses | Explains the thermometer, the slice, the bag, the lights and Get out | `Shared/Look/Pointer` (the part), a new small system `FirstStepsSystem` with a drawer `firstSteps` in the player's record | 120 lines for the part, 180 for the system |

Pieces 1 to 3 are small, and they mend the two traps: hungry with bread in the bag, and the dead battery. Pieces 4 and 5
answer "where do I go". Piece 7 is the nicest and can come last.

- **Files that belong to somebody tonight:** `_StorySetup` and `NoteCatalog` are coder-c's, the driving screen is coder-d's,
  `PartSystem` is coder-b's.
- **Words:** the glossary gets **Place mark** (piece 5) and **Pointer** (piece 7). Tutorial and hint stay words to avoid.
- **No upload.** Everything is tape, the arrow is drawn from frames, and the ring and the pictures of food are there.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| A tutorial level, or help inside the real game? | Inside the real game | The first hour is good already. It only doesn't say where things are |
| Does the game wait until somebody has read? | Never | Children tap it away, and friends don't wait |
| Who gets the second line and the marks? | New players only | "Only for new" |
| Who gets one tap to eat? | Everybody | It is no lesson, and in a seat nobody can eat without it |
| New players start hungry? | Yes, at 75 % | A lesson about eating works only when the slice on the screen changes. At 60 % the red tape would come in the middle of the first wheel |
| Where does the first bread come from? | It is in the bag, and Halvor says so | There is no food in the house |
| May somebody fit the dead battery? | Yes, as today | Taking it out again is part of the game. It only has to say that it is dead |
| Marks along the road? | None | The road signs say Village, and they are easy to read |
| How long is somebody new? | 45 minutes, as the cold and `hunger-warning` have it | One number for all |

## Not tried

- A real child and a real phone. The phone was Studio's, 844 x 390 and 568 x 320, only for the village and the van.
- The other five letters, and everything after them. I came back to the barn with a jump and not over the road, only to see
  what the new battery says there.
- Nothing of what is **new** here has run in the game. The sheets are drawn over pictures of it.
