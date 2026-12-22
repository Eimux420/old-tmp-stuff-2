# Cold start test

Branch `cold-start-test`. One of the small playable tests of Phase 0 (file 05, section 8). The
question it answers: do the choke, the crank and the catch feel good, with sound?

In Studio you start in the village now. The board "TEST GROUNDS" beside the start takes you to the
old start, and the directions here count from there.

You sit in half a van in the snow, 60 studs straight ahead of the spawn, next to a blue sign. Its
engine stands on a stand in front of you, so you see it shake. You pull the choke out and hold
Start. The engine turns over, coughs, and catches or it doesn't, by the rules of file 01, section
7.3. The engine drives no wheels.

![A laptop, with the engine running](cold-start-test-laptop.jpg)

![A small phone, right after the engine flooded](cold-start-test-phone.jpg)

## The answer so far

Yes. The developer played it on the PC on 22 December 2026 and said about the three tests: "All
three feel good". A real phone is still open. Claude can't hear, so the sounds were only measured.

What feels good:

- A start has a beginning, a wait and an end. You pull the choke, hold Start, and don't know when it
  catches. On a normal morning half of the starts take under 2 seconds, and one in ten takes over 5.
  On a hard one the starter gets slower and the lights get dimmer while you hold on.
- After a failed start one short line says what to do next.
- Two thumbs are enough on a phone. The left one moves the choke while the right one holds Start,
  and a thumb that slides from Start onto the gas holds both.
- With a weak battery you stop and think before you press Start. That is what the battery is for.

What doesn't yet:

- The starter, the catch and the idle come from different recordings. They may not sound like one
  engine.
- With a full battery and the right choke, the cold alone changes little: even at -35 °C, 39 of 40
  starts work. A weak battery is what makes a morning hard. At 50% charge one start in six fails at
  -20 °C, half of them fail at -25 °C, and all of them at -30 °C.
- On a small phone the Start button covers a corner of the temperature dial.

What to change next:

- One set of sounds from one old engine. Whether today's sound like one engine is row 41 of
  `docs/game-design/Questions to decide.md`.
- A short vibration when the engine catches, tried on a real phone (row 42 there).
- Worn spark plugs and an old battery, once the Kettu has them. They are what makes a normal morning
  less certain, so this test can't show that yet.

## The controls

| | Phone | Keyboard and mouse | Gamepad |
|---|---|---|---|
| Choke | Slider on the left | C pulls it out by 25%, Shift + C pushes it in, or drag the slider | D-pad up and down, 10% a press |
| Start | Hold the round button | Hold F, or the button | Hold A |
| Stop | Tap the same button, it now says STOP | F | A |
| Gas | Hold the pedal on the right. The higher the thumb, the more gas | W, or the pedal | Right trigger |
| Start and gas together | Hold Start and slide onto the gas | F and W, or slide with the mouse | A and the right trigger |
| Get out | Button at the top left | X | Y |
| First or third person | View | V | R3 |

The van's seat is on the left, like the Kettu's. You sit down with a prompt (E or a tap) and not by
touching the seat, so nobody gets caught in it by accident. While you sit, Space, A and the jump
button don't throw you out.

## What decides

`Modules/Shared/Sim/ColdStart.luau` holds the rules: state, controls and time in, new state out. It
brings no dice of its own, so the specs can read every chance and check it against the table and the
worked example of section 7.3.

The server runs those rules, owns the battery and has the last word. The driver's own device runs
the same rules with the same dice, so the sound starts the moment you press and not a round trip
later (file 04, section 5.4). When the two disagree for more than 1.5 seconds the engine stalls,
which looks like a start that failed. If only the server's engine caught, after the driver let go,
the driver's device switches it off, so no engine ever starts by itself. Everybody else sees and
hears what the server says.

The driver's device says once a second that Start is still held. After 3 seconds of silence the
server lets go of it, so a phone that freezes in the middle of a crank can't empty the battery.

The driver's device knows the luck of the next crank ahead, because it rolls the same dice. A press
too short to roll uses no luck up, so a cheater who skips to a lucky crank pays for it with the same
battery as everybody else.

The system is `Modules/Systems/Gameplay/EngineSystem`. `SystemPackage` holds what any car with an
engine needs. `Implementation` holds this test: the van, the sounds, the dials, the controls and the
test panel.

## What I picked, and why

The design files leave these open, or the first try felt wrong.

| Choice | Why |
|---|---|
| The engine never catches in the first second of cranking. A lucky roll before that waits | You always hear the engine turn over. The odds stay the same. The panel can set it to 0, 0.5, 1 or 1.5 seconds |
| A cough on a roll that fails, but only with the choke close to right and not flooded | A cough means "close, keep going". Without one, look at the choke |
| Coughs come up to 0.35 seconds late | The game rolls every half second, and coughs on that beat sound like a clock |
| Start springs back when the engine catches | Holding on for too long can't harm anything |
| A thumb that slides from Start onto the gas holds both | Drying out a flooded engine takes the two at once, and on a phone both are under the right thumb |
| Start reads STOP one second after the catch | A player who hasn't noticed the catch yet would turn the engine off again |
| No separate key. Touching the choke or Start turns the dash lights on | One control less for two thumbs |
| The battery light is green from start power 40, yellow below that while the engine can still fire, and red when it can't | Green means go, yellow means hurry, red means don't bother. Summer oil in hard frost shows red as well |
| Each light has its own shape and word as well as its colour | Some players can't tell red from green |
| One line of plain words says what just happened | Nothing depends on hearing alone |
| With far too little choke the engine splutters for one second before it stalls | The driver has a moment to save it |
| The 10 second rest gives back at most what the cranks took | Otherwise short presses would charge the battery for free |
| A battery that only clicks loses nothing by clicking | A flat battery would only get flatter |
| The choke helper only ever pushes the choke in, by at most 10% a second | It must not fight the driver's hand |
| The second try of the first cold start needs 1.5 seconds, and the engine it starts can't stall from too little choke | The third try can catch with the choke right in, and a promised start that dies at once is worse than none |
| The van's keys stay on while the engine runs, and take W, A and Space away from walking | The choke still needs a hand while the engine warms up, and A or Space would throw you out of the seat. File 04, section 10.1 keeps them on too |
| Roblox's chat window closes when you sit down, and opens again when you get out | On a computer it lies over "Get out" and takes its clicks. The / key still opens it, and typing there doesn't touch the van |
| When you get out, you have the view you walked up with: first person or from behind, and as near as it was | The bolt test locks first person on foot, and the van must not undo that |
| While you sit in the van the seat buttons of other cars are gone, the right trigger is only the gas, and Shift is only for the choke | Those buttons did nothing. The trigger also clicked what lay under the pointer, and Shift turned on Roblox's shift lock for players who use it |
| You get out on your own side of the van. With something in the way there you stand on the other side | The Kettu does the same, and nobody ends up inside a wall |
| When another window comes to the front, Roblox's menu opens or a gamepad goes away, the van lets go of Start and the gas | The game can miss a key that comes up there, and the starter would turn until the battery is empty |
| The server keeps the exact numbers in a table and puts rounded ones on the van | Fewer messages. If the `authority-test` picks Server Authority, the exact ones have to move onto the van too |

Left out, because this van has no parts to wear out yet: battery condition, spark plugs, timing,
compression, a loose terminal, the petrol in the carburettor and fouled plugs. The factors of
section 7.3 for them all count as 1. Halvor's checklist (section 8.7), the block heater, what the
ignition takes from a standing battery and a battery lamp for a broken alternator are out as well.
The helper lights have a switch on the panel here, and don't count your first 10 starts yet.

## The test panel

The button at the top right opens it. Every change brings back a cold engine, so each start is a
fair one. In Studio everybody has the panel. In the published game only its owner has it, and the
server checks that too.

- Six mornings to pick from, from easy to a dead battery.
- Air from 0 to -35 °C, the battery's charge, and winter or summer oil.
- First cold start: works within three tries (section 7.4).
- Helper lights, and whether the choke goes in by itself.
- Start button: hold it, or tap it once.
- The seconds before the engine can start.
- The numbers behind it: crank speed, the chance to catch, and the petrol on the plugs.

## Sounds

All are free sounds by ProSoundEffects in the Creator Store. Nothing was uploaded.

| Sound | Asset id | Seconds used |
|---|---|---|
| Starter turning the engine | 9112931917 | 13.46 to 16.15 |
| Switch of the starter: the click, and the ticks of the choke | 9118138693 | 0 to 0.3 |
| Catch | 9112952489 | 1.46 to 3.25 |
| Stall | 9112952489 | 3.15 to 4.4 |
| Coughs and misfires | 9112952432, 9112952489, 9112952425 | Three short cuts |
| Running | 9112952432 and 9112952425 | Two idles and one faster loop |
| Turning it off | 9112952432 | 45.45 to 46.7 |
| Petrol gurgling in a flooded engine | 9117644373 | 1.8 to 3.35 |
| Heater fan | 9112855597 | 2 to 34 |

The engine has a listener of its own on the camera, in the interaction group `Engine`. So it is
heard exactly once, whatever listener the place already has.

The engine gets louder with the gas, about twice as loud at full gas as when it barely turns. A
limiter keeps a catch right in front of you from crackling.

## What to listen for

Pick each of these on the test panel, and leave the choke where the panel puts it.

| Morning | What should happen |
|---|---|
| Easy, -5 °C | Turns fast and catches, most often within 2 seconds |
| Normal, -20 °C | Turns a bit slower, coughs, and catches after about 2 seconds. One start in ten takes longer than 5 |
| Hard, -30 °C, battery 65% | Turns at half speed. You have about 6 seconds before the battery is too weak, and one start in four fails |
| Too slow, -20 °C, battery 30% | Turns slowly and never fires. The battery light is red |
| Dead battery, -30 °C, 25% | One click, then a fast ticking. Nothing turns |
| Floods, 0 °C, choke 100% | Gurgles more and more, and is flooded after about 8.5 seconds. One time in six it catches first |

Two more to try:

- Normal with summer oil turns half as fast. At -25 °C and colder it never fires, however full
  the battery is.
- Clear a flooded engine: push the choke all the way in, give full gas and hold Start. It is dry
  after about 5 seconds and can catch again.

## Where it was played

In a new Baseplate in Studio, set as close to Cold Start Staging as a script can: deferred events, no
streaming, and none of the Baseplate's own light and sky. It was played with mouse and keyboard on a
1366 x 768 screen and in a small window, with touches on a simulated Samsung Galaxy A06, and with
Studio's virtual gamepad. All of them were also tried with the Baseplate's own settings.

The walking scripts, the chat and the 2022 materials are the same in Cold Start Staging since the
branch `place-settings`. With the older walking scripts, A on a gamepad doesn't turn the engine.

The main chat also played it in the developer's own place, joined with the bolt test and the driving
test. The choke, a start, the gas and both views work there.

Not tried: two players at once.

## Still needs a real phone

Studio's Device Simulator shows the size of a phone's screen and takes touches. It says nothing
about these:

- Memory and frame rate on a cheap phone.
- Whether the starter and the idle are heard well on a phone's small speaker.
- Whether a real thumb hides the choke's number, and whether Start and the gas are in easy reach.
- Vibration. This test has none yet. A short one when the engine catches is worth trying, and that
  is row 42 of `docs/game-design/Questions to decide.md`.
