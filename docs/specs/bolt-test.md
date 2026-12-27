# Bolt test

Phase 0, order 2 (`docs/game-design/05_ai_team_workflow.md`, section 8). Branch `bolt-test`. A small
playable test that asks one question: can you fit one part and tighten its bolts by touch in Work
mode, and is it fun?

In Studio you start in the village now. The board "TEST GROUNDS" beside the start takes you to the
old start, and the directions here count from there.

West of the spawn stands a car on blocks without its front wheels, and a bench with loose parts. You
pick up a wheel, carry it to the car and fit it on the green ghost. Work mode opens, and you hold a
ring for each bolt until it is green.

The car, the wheel and the front corner are stand-ins made of plain parts. Their points have the
same names as in the model maker's models (`Mount`, `Bolt1` to `Bolt4`), so the real ones can take
their place later. Two things differ from the branch `kettu-models-1` today: it has no front corner
yet, and the bolts of its wheel sit 0.1 studs nearer to the car.

## The answer

Yes, it works by touch. On the smallest phone in Studio's simulator, a Samsung Galaxy A06, one thumb
is enough for the whole job: pick up, fit, tighten, loosen, take off. Every ring is 54 pixels wide
there and no two rings overlap. Whether it is fun was for you to say, because I can't feel or hear
it. You played the three tests on your PC on 22 December 2026, and your answer was "All three feel
good". A real phone is still open.

What works well:

- The ring jumps up from under your thumb and grows, so you see its eight pieces fill one by one.
- Nothing is lost when you let go. A short tap gives one click, and the bolt stays where it is.
- You notice a better tool at once. The four bolts of a wheel take 9.6 seconds with the wrench, 5.6
  with the socket set and 3.2 with the ratchet.
- After three wheels, one press tightens all four bolts of the next one.

What works less well:

- Holding is mostly waiting. A front corner has five bolts, so with the wrench you hold for 12
  seconds and do nothing else. That is fine for one part, but the whole car has 200 bolts. They take
  8 minutes with the wrench, and less than 3 with the ratchet.
- Taking a wheel off is four bolts by hand every time. The plan has Tighten all, but no Loosen all.
- The four bolts of a wheel sit so close together that their rings stand beside them. A thin line
  leads from each ring to its bolt.

What I would change. You decide each of them in `docs/game-design/Questions to decide.md`, and the
number is its row there:

- 36: Add Loosen all, with the same rule as Tighten all: after 3 fits.
- 39: Let players get the socket set early. The wrench is right for the first few parts and slow for
  a whole car.
- 37: If holding gets dull on a whole car, let quick taps in the rhythm of the clicks go a little
  faster than holding. Then your hands have something to do, and holding still works for everyone
  else.

## What you can do

| What | Phone | Mouse and keyboard | Gamepad |
|---|---|---|---|
| Pick up, fit, work on a part | Tap its button | E | X |
| Drop | Drop button | Q | B |
| First or third person, outside Work mode | View button | V | D-pad up |
| Tighten a bolt | Hold its ring | Hold the left mouse button on the ring, or scroll up | Hold RT |
| Loosen a bolt | Switch to Loosen, hold the ring | Hold the right mouse button, or scroll down | Hold LT |
| Tighten all, after 3 fits | Hold the button for 1 second | Hold F | Hold Y |
| Undo, for 10 seconds after fitting | Undo button | Z | Tap Y |
| Lift off, when all bolts are loose | Lift off button | E | X |
| Look around in Work mode | Drag, pinch to zoom | A and D turn, W and S zoom, or drag | Right stick turns, RB and LB zoom |
| Change the tool | Tap it | 1, 2, 3 | Press the left stick |
| Leave Work mode | Back button | Q or Backspace | B |

Since `shiver-bolts` you can't change the tool: everybody has the wrench in Phase 1. The three tool buttons, the keys 1,
2 and 3 and the press of the left stick are gone, and so is step 7 under "Trying it in Studio".

## How it is built

Everything is in `Modules/Systems/Gameplay/PartSystem`, and the bolt rules are in
`Modules/Shared/Sim/Bolting.luau`.

- The server decides. `PartServerService` holds every part's record, who carries it, what is in
  each slot and how far each bolt is. It checks the distance, the tool, the part and the slot for
  every request, and drops a request that is not possible.
- The server times every bolt. `Bolt` sends `tighten`, `loosen`, or `stop1` to `stop8`, which
  says after how many steps the player let go. A stop can only end a turn earlier, so a changed
  client can't make a bolt faster. The server also stops a turn by itself: at the end of the bolt,
  when the player walks away, or when they leave.
- The client shows a turn at once. It runs the same rules, so the ring, the click and the tool
  don't wait for the server. The server's answer wins in the end.
- What clients see is on the parts. Each part has the attributes `At` (where it is), `Bolts`
  (one digit from 0 to 8 for each bolt) and `Turn1`, `Turn2`, ... (whose hands are on that bolt).
- No bolt is an instance. A ring is drawn over the bolt's point, as file 01, section 5.2 says.
- Work mode's camera and rings, and the buttons that float over things, move in every frame, right
  before it is drawn. They are the only two loops outside the scheduler. It runs after the drawing,
  so there they would lag behind the camera.
- `Implementation/_PartSetup` says which slots are one area and what the sides are called.
  `Implementation/_BoltTest` builds the car, the bench and the signs. Take the second one out and
  the rest still works.

## What I picked, and why

The design files leave these open, or the test needs something else than the game.

### Different from the design files

| Choice | Why |
|---|---|
| Buttons in Work mode are 60 pixels high on the Galaxy A06. File 04, section 10.3 says no button is smaller than Roblox's jump button, which is 70 there | Four of them stand above each other at each side, and that phone has 280 pixels for them. A bigger screen gets up to 70. With a mouse they are 48 |
| Every fit counts for Know-how | File 01, section 5.4 counts the same part once per in-game hour, which is 75 seconds by day. Here you fit the same two wheels again and again, and would stand and wait |
| Three tools to switch between in Work mode | In the game you buy them, and the fastest is used by itself. Here you compare 2.4, 1.4 and 0.8 seconds with one tap |
| On a gamepad, tapping Y is Undo and holding it is Tighten all | File 01 gives Y to Tighten all and names no button for Undo |
| Lift off is one button, without tapping the part first | One spot of the car has one part on top, so there is nothing to choose |
| A part under another one shows as a line of text at the top, not as a lock on each bolt | The wheel hides the bolts behind it, so there is no place for the locks |
| Owner's switches for loosening and lifting off are not in it | This test has no farms and no owners |

### Left open by the design files

| Question | Choice | Why |
|---|---|---|
| Which part comes first? | A wheel, then the front corner under it | Everyone knows what to do with a wheel. Its four nuts are only 0.28 studs apart, which is the hardest case for the rings |
| What happens when you let go halfway? | Steps that are done stay, and the step that has begun still finishes | A short tap always gives one click, and no work is lost |
| What if you scroll on one bolt and go on to the next too soon? | The first one gets every step you scrolled, then the next one starts. A third one has to wait | You have one pair of hands, and no step gets lost |
| What is a carried part's `at` in the record? | `hands:` and the player's user id | File 04 has no word for it yet. It is never saved like this: a part goes back to `world` when its player leaves |
| Can a wheel go on a corner whose bolts are loose? | Yes. Those bolts are behind the wheel then, so you take the wheel off again to reach them | The plan only says that the corner goes on first |
| Which car does `FitPart` mean? | The nearest one with that slot | The remote names no car, and two cars can stand side by side |
| How does Undo work? | The player who fitted the part can take it back for 10 seconds, bolted or not. The server allows 11, for a slow connection | A wrong part costs one tap |
| Lift off or Undo? | Undo while its 10 seconds run, then Lift off. E does nothing in those 10 seconds and says "Use Undo to take it off again" | Both would do the same thing, and a small phone has no room for both. E also fits the part, so a second quick press would take it off again |
| Where is Undo when you have left Work mode? | At the bottom in the middle, until its 10 seconds are over | You may see the mistake only once you stand back |
| What about the chat window? | Work mode closes it, and opens it again when you leave | On a PC it lies over the Back button and takes the clicks |
| Which way does the switch on a phone stand? | On Loosen when the part is tight, else on Tighten | It is what you came to do |
| Where does the ring go under a thumb? | It hops out from under it, up or to the side, and grows | The thumb would cover the steps you want to see. The tool's handle shows them too |
| Which thing gets the button when two are near? | The one you look at. A spot where the part fits wins over one that turns it down | Two wheels lie side by side on the bench, and the spots at the front of the car are close together |
| What if a part falls off the world? | It comes back to where it started, also when it falls with the player or Roblox deletes it down there | File 01, section 5.7: parts are never lost |

First person is the view when you start, and third person is one press away, as you decided. The
switch is part of this test, because the other two tests only have their view from the seat.

When you sit in a car, this test sleeps. Its buttons are gone and its keys do nothing, because the
car needs the screen, the keys and the camera. You can't sit down with a part in your hands or in
the middle of a bolt: the button to get in shows again once you drop the part or step back.

A press that can't work says why: "That bolt is tight", "Someone else has that bolt", "Comes after 3
fits of this part". Players who asked their device for less motion get no pulse and no flying
camera, and the ring appears above their thumb without sliding there.

## What the specs check

92 tests in 5 files, next to the ones that were there.

| File | What it checks |
|---|---|
| `Bolting` | The eight steps and their times, loosening, letting go early or late, bolts that wait for the one before, and the words Resting, Loose, Snug and Tight |
| `FitRules` | Which answer a part gets at a spot, what sits on top of what, and the bolt sizes |
| `RingLayout` | Rings never overlap, also for the four bolts of a wheel and the eight of a cylinder head, and they stay on the screen |
| `PartSharedService` | How a place on the car and a stop are written and read back |
| `PartServerService` | Picking up, dropping, fitting, bolting, taking off, Undo, Know-how and two players at one part. Parts that fall off the world, and players who die or leave with one in their hands. Also what the server turns down: too far away, a dead player, someone else's bolt, a part under another one, a stop that claims too much |

I tried each rule the other way round once, to see that a test notices it. Falling parts, the look
of the screen and a real second player can't be tested like this, so I played those.

## What I tried in Studio

| Screen | What |
|---|---|
| PC, mouse and keyboard | Everything in the table above. It all fits in windows from 1365 by 768 down to 639 by 479 pixels |
| Samsung Galaxy A06, by touch | The walk from the spawn to the car, the whole job with both kinds of part, Undo, Tighten all, dragging, pinching, and two thumbs at once |
| iPhone 7 and iPad | Work mode fits on the screen, also when the screen changes while you work |
| Gamepad | The whole job with Studio's Controller Emulator, which sends the buttons and sticks of a controller. I have no real one |
| Two players at one car | One server and two players on this PC, played by a script. Both turned bolts on the same wheel side by side, and each saw the other's name on the ring. A bolt that one had did nothing for the other. One left in the middle of a bolt, and the other one finished it. This was before my last fixes. I haven't played it with two players since, because that needs three more Studio windows and the PC had no memory left for them |
| Two players press the same bolt at the same moment | The slower one's ring lets go right away and says "Someone else has that bolt". I tried this one alone, with a script in place of the second player |
| All three tests in one game | The main chat played them together in your place Cold Start Staging. Four bolts went green there, with no errors. This test stayed awake in the driver's seat, so its View button lay over the car's "Get out", and Work mode could open while you drove. That is why it sleeps in a seat now |

I play in an empty Baseplate that Rojo keeps up to date with this branch. For the last round I gave
it the settings of Cold Start Staging: no streaming, its flat light under Roblox's plain sky, and
its player settings. No script can set the old kind of light, so that can look different there. The
chat is the same kind since the branch `place-settings`.

## Trying it in Studio

### With mouse and keyboard

1. Open your place **Cold Start Staging** in Studio. If Studio asks about a recovery file, click
   **Ignore**.
2. Click the blue triangle at the top left to play (or press F5). You stand on grey ground.
3. Look around with the mouse and walk with W, A, S and D. Turn left at the sign BOLT TEST and go to
   the orange car. The bench with the loose parts stands to the left of it.
4. Look at a wheel on the bench and press E. Now you carry it.
5. Carry it to the front of the car. A green wheel shows where it goes. Press E.
6. The camera moves close. Hold the left mouse button on a ring until all its pieces are green. Do
   all four.
7. (Gone since `shiver-bolts`: there is only the wrench now.) Press 3 for the ratchet. Hold the right
   mouse button on a ring to loosen that bolt, then tighten it again. Do the same with 1 (wrench)
   and 2 (socket set), and feel the difference.
8. Press Q to step back. On the other side of the car the front corner goes on first, and then the
   second wheel. Bring the wheel first and its shape is orange.
9. Take a wheel off again: loosen its four bolts and press E for Lift off. In the first 10 seconds
   after you fit a part there is a red Undo button too. Z puts the part back in your hands.
10. Fit it again and make it tight. That is your third wheel, so the screen says that Tighten all
    works now. Loosen its bolts, then hold F for one second. All four turn by themselves.
11. Press Q to step back if you are still at the bolts. Then press V to see yourself from behind,
    and V again to go back.
12. Click the red square at the top left to stop. If Studio asks you to save, choose **Don't Save**.

### As a phone

1. Look right above the 3D view and click the small phone at the left. Click the phone's name
   beside it, scroll down to **Entry level** and pick **Samsung Galaxy A06**.
2. Click the blue triangle to play. The mouse is your thumb now, and you have only one.
3. Drag on the sky to the left until you see the orange car and the bench beside it. Then drag the
   round stick at the bottom left upwards, and hold it there until you stand at the bench.
4. Tap **Pick up wheel**, go to the front of the car, and tap **Fit wheel**.
5. Press on a ring and hold it. It jumps up, so your thumb doesn't hide it.
6. Tap **Loosen** at the left and hold a ring to turn the other way. Drag beside the rings to look
   at the wheel from another side.
7. Click the red square to stop. Then click the small laptop beside the phone's name to get your
   normal screen back.
8. If Studio asks you to save, choose **Don't Save**. Nothing gets lost, because the test is in Git.

If there is no such bar above the 3D view, click **File**, **Beta Features**, tick **New Device
Simulator**, and start Studio again.

### What I would like to hear

- Is holding a bolt fun, fine or dull? Is that different with the ratchet?
- Could you always see which ring belongs to which bolt?
- As a phone, did you hit the ring you wanted?

## Still needs a real phone

The simulator shows the size of the screen and takes touches. It does not show these:

- How much memory the test takes on a cheap phone, and whether it runs smoothly.
- The light buzz with each click.
- Real thumbs. Are 54 pixels enough, and does the ring jump far enough?
- The clicks through a phone's small speaker.

## Sounds

All are free recordings by ProSoundEffects from the Creator Store. The game plays a short piece of
each. I chose them by their names and their sound waves, so please listen to them once.

| When | Recording | Asset id |
|---|---|---|
| Each step of a bolt | Ratchet Wrench Gear Winding 3, three single clicks | 9118047781 |
| A bolt is tight | Locking Wrench 7 | 9116321026 |
| The whole part is tight | Synth Sparkle Tone High Pitch Bell Tone Ding 1 | 9126073318 |
| A part goes on | Metal Impacts Hard Clanking Hits 12 | 9116711303 |
| Something can't be done | Chair Drop 2 | 9113767320 |
| You pick a part up | Metal Hatch 6 | 9116643017 |
| You put a part down | Chair Drop 2 | 9113767320 |

## For you to decide later

The questions from this test are rows 36 to 39 of `docs/game-design/Questions to decide.md`: Loosen
all, quick taps, the size of the buttons on a small phone, and when the socket set comes.

## Worth knowing for the real one

- A loose part has to belong to the server from the start (`SetNetworkOwner(nil)`). Roblox gives it
  to the nearest player otherwise, and its first drop hangs in the air for seconds.
- A part that is put down without any speed can stay asleep in the air. A push of 1 stud a second
  wakes it.
- Work mode switches Roblox's own thumbstick and camera off, and puts them back when you leave.
- A finger that slides onto a button also sends that button `InputBegan`. The input's
  `UserInputState` is `Change` then, and `Begin` for a real press.
- While a ring is chosen with a gamepad, Roblox keeps the right stick's press for itself, and left,
  right and down on the D-pad too. The left stick's press still reaches the game, so that is the
  next tool.
- Messages don't all take the same time. When the next bolt cut the one before it, a message that
  came a tenth of a second too soon left a green bolt one step short. So a turn runs to its end, and
  the next one waits.
- Roblox's chat window covers the top left of a PC screen, 475 by 178 pixels, and takes every click
  there. `StarterGui:SetCore("ChatActive", false)` closes it.
- `Net` lets 10 `Bolt` messages a second through. The server stops a turn by itself as well, so a
  message that gets lost never leaves a bolt turning.
- Each of the three tests takes the screen, the keys, the camera and the buttons of the seats
  (`ProximityPromptService.Enabled`) for itself and puts them back later. In one game they got in
  each other's way. The real game needs one place that knows whether a player walks, carries, bolts
  or sits. The server has its own check since `seat-fixes`: nobody sits down with a part in their
  hands, and nobody in a seat gets a part.
- A seat and a part next to each other both show E today, and only the seat hears it. The real game
  needs one list of everything you can use where you stand.

## Not in this pull request

- The other areas of Work mode (engine bay, underside, interior and so on) and the wrench marker
  over each. A button on the part opens Work mode here.
- Tapping the ghost or the part itself. You tap its button.
- The grey shape for an empty slot. You see a shape only with the right part in your hands.
- Throwing a part. You put it down.
- A Tighten all that waits when you step away. Here it stops, and you start it again.
- The setting that keeps Work mode from opening by itself after you fit a part.
- Halvor's note card for a part you never fitted, and a part's tag.
- The torch helper, the "Need part" ping, and the switch that says who may take parts off.
- What cold, gloves and tiredness do to the time for a bolt.
- Parts that take two hands or two players, saving, and the Lost and Found crate.
- A setting that turns holding into one tap to start and one to stop (file 04, section 10.3).
- Bigger buttons on a TV. They are small there now.
- A test with less motion switched on. A script can't switch that setting, so I only read the code.
