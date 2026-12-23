# One button

Branch `one-button`, order 2 of Phase 1. The piece is described in `docs/game-design/07_phase_1.md`. It is
built and was played alone on a computer. The last parts of this page say what was tried and what was not.

One list of everything a player can use where they stand, and one button for the best choice. One place that
knows what the player is doing, and one that sets how fast they walk. Doors that open, with a room behind
three of them.

![A door with a wheel in both hands, the shop inside, a button that is held, and the phone](one-button.jpg)

## Why

A seat and a part could both show E, and only the seat heard it. Each system switched Roblox's camera,
thumbstick and chat by itself. Nobody set the walking speed, so it was Roblox's own 16.

## What the player gets

- **One button with words** on the best thing in reach. E, X on a gamepad, or a tap on it. It does what it
  says.
- Other things in reach show a small dot without words. A tap on a dot brings the button there.
- **Some things have to be held**, such as lowering a car. The key or the finger stays down, and the button
  fills up from the left. A short tap says "Hold it for 3 seconds".
- **With something in the hands** the button offers only what works with full hands: the spot where the part
  fits, or a door. At a seat, or anything else that needs empty hands, it says "Put the battery down first".
- **Running:** hold Shift, press the left stick, or tap the Run button. With a big part in both hands you walk
  slower, and can't run or jump.
- **Doors** that open away from you: Mirja's shop and two houses in the village. Behind each one is a room
  with a floor, walls, windows and a lamp. No snow falls in there.

## The new system

`Modules/Systems/Core/UseSystem`. The rules are files without any Roblox objects in them, with specs:

| File | What it answers |
|---|---|
| `UseRules` | Which use wins |
| `StateRules` | What a player may do while they walk, carry, sit, bolt or read |
| `SpeedRules` | How fast they go |
| `RunSwitch` | Whether they want to run |
| `LongPress` | Whether a button was held for long enough |

### Which use wins

The nearest one the player looks at. Looking a quarter turn away from a thing counts like 30 studs more, half
a quarter turn like 15, and so on. So also in an engine bay, where parts are half a stud apart, the one in the
middle of the screen wins. The button stays where it is until something else is better by one stud, so it
doesn't jump between two things. What is behind the camera is not on the list.

Of the seats of one car only the nearest can win, whatever the player looks at, because people get in at the
door they stand at. So at the driver's door it says Drive, also to somebody who looks at the seat in the
middle. A tap on another seat's dot still brings the button there.

![At the van's driver's door with empty hands, and with a wheel](one-button-van.jpg)

A thing is in reach when its nearest side is, so a barn door can be used from as far away as a small one. The
dot is on its middle, and on something taller than 8 studs it is 4 studs over the foot, where a handle would
be. The button floats 1.5 studs higher than the dot.

The button never lies on View and Note in the top right corner. It goes below them, or beside them on a small
phone. On a touch screen it never lies on Jump or Run either, and a dot that would lie there is hidden.

A button that is held stays where it is until the player lets go, walks out of reach or turns away.

### What the player is doing

The strongest one counts, from the top:

| State | The button offers | Walk | Run | Taken from Roblox |
|---|---|---|---|---|
| Down (knocked out) | nothing | no | no | thumbstick, jump |
| Reading | nothing | no | no | thumbstick, chat, jump |
| Bolting | nothing, Work mode has its own keys | no | no | camera, thumbstick, chat, jump |
| Sitting | nothing, the car has its own keys | no | no | nothing, the car does that |
| Carrying | what works with full hands | yes | yes, unless it is heavy | nothing |
| Walking | everything | yes | yes | nothing |

A weaker state keeps what it has taken. So the close camera of Work mode stays while the player reads there.
Nobody has to say that a player sits or is dead: the device and the server see it. A dead player loses
nothing.

### How fast

| | Studs a second |
|---|---|
| Walking | 12 |
| Running | 18 |
| Walking on ice | 10 |
| Running on ice | 15 |

A slow-down is a part of that speed, such as 0.8. Several of them multiply, and nobody gets slower than 5.
Something of 5 to 25 kg makes 0.8 of it, and something heavier 0.7. Both stop running and jumping (file 01,
section 3). The numbers are in `Implementation/_UseSetup`.

## What other systems call

### On the server

```luau
UseServerService:Add({
	Id = "shop-counter", -- at most 32 letters
	At = counter, -- the part or attachment that the button floats over
	Text = "Buy battery",
	Note = "120 D", -- a few words in small, or nil
	Reach = 9, -- studs to its nearest side, 7 unless it says so
	WithFullHands = true, -- or nil
	Hold = 3, -- seconds that the button has to stay down, or nil for a tap
	Weight = 2, -- studs that count against it, below 0 for it, or nil
	FarmId = farmId, -- for Permissions, or nil
	OnUse = function(player) end,
})
UseServerService:SetText("shop-door", "Close") -- other words for the same thing
UseServerService:Remove("shop-counter") -- or destroy the part

UseServerService:SetHands(player, 11) -- kg, or nil for empty hands
UseServerService:SetState(player, "Bolts", "Bolting") -- nil when it is over
UseServerService:GetState(player)
UseServerService:SlowDown(player, "Hunger", { Factor = 0.85 }) -- nil when it is over
```

The server checks each use again: that it exists, that the player lives and doesn't sit, bolt or read, that
they are at most 3 studs farther away than its reach, and that `Utilities/Permissions` lets them. Net limits
it to 5 a second. `OnUse` runs only after that.

For a use that has to be held the server checks no more than this. It is there against slips, and somebody who
cheats three seconds away gains nothing. Work that has to take its time needs a clock on the server.

### On a player's device

For uses with a remote of their own, and for keys:

```luau
UseClientService:Offer("Parts", {
	{
		Key = "wheel1", -- stays the same while it is about the same wheel
		Place = wheel, -- a part or an attachment
		Text = "Pick up wheel",
		WithFullHands = false,
		Hold = nil, -- seconds, as above
		Weight = nil, -- studs, as above
		Press = pickUp,
		LetGo = nil, -- when the key or the finger goes up
	},
}) -- in place of what "Parts" offered before
UseClientService:SetState("WorkMode", "Bolting") -- nil when it is over
UseClientService:GetState()
UseClientService.StateChanged:Connect(function(state) end)
UseClientService:AddKeys(context, { "Carrying" }) -- they work in these states and only then
UseClientService:SetHandsReader(function() return "battery" end) -- `_HandsSetup` does this
```

### What to look out for

- **A press names the thing, and not what the button said.** So something that does something else, such as the
  next thing for sale, gets an id of its own.
- **There is one list of ids for the whole server.** The id of something on a farm begins with the farm's id.
- **Say a state on both sides:** on the server, so that it refuses, and on the device, so that it shows. End it
  too when the player dies.
- **Uses work through walls.** The server looks at the distance and not at what is in between.

### Doors

`DoorServerService` in `MapSystem/SystemPackage`. A leaf is the part of a door that turns. It stands where it
belongs while the door is shut, and has an attachment called `Hinge` at the upright edge it turns on.

```luau
DoorServerService:Add({
	Id = "farm1-barn", -- at most 30 letters
	Leaves = { left, right }, -- one, or the two of a gate
	FarmId = farmId, -- for Permissions, or nil
	ShutAfter = 60, -- seconds until it shuts by itself, 10 unless it says so
})
DoorServerService:IsOpen("farm1-barn")
DoorServerService.Moved:Connect(function(id, isOpen, player) end) -- no player when it shut by itself

DoorClientService.Moved:Connect(function(leaf, isOpening) end) -- on a device, for the sounds
```

### Rooms

```luau
SeasonSharedService:IsIndoors(position) -- on the server and on a device
part:AddTag(SeasonSharedService.RoomTag) -- an invisible part that fills a room of your own
```

A house from `Houses.build` with a `DoorId` has a room, a door and that part already.

## Seats and boards

The seats of the cars are on the server's list since `van-on-the-road`. The rowboat and the boards of the test
grounds still have a `ProximityPrompt`, and it keeps working underneath. The server takes its look and its key
away, the device puts it on the list, and our button presses it.

## The bolts

`PartSystem` puts its parts on the list, and Work mode says that the player bolts. Its own markers, colours
and copy of the screen facts are gone: it uses `UseSystem`, `Shared/Theme` and `Utilities/Screen`.

## The doors

- **The server decides** whether a door is open, and to which side: always away from whoever uses it. It
  turns the leaf at once. Each device lets its own copy swing there in 0.6 seconds, so it is smooth.
- **Nobody gets stuck.** An open or moving leaf is air. A door doesn't shut while somebody or something loose
  is in its doorway. If a player presses Close there, it shuts as soon as they are out.
- **It shuts by itself** 10 seconds after the last one went through, because players leave doors open.
- For half a second after it has moved, a door takes no press. So two players who both want to open it don't
  shut it again.
- A leaf is one part, with nothing loose welded to it. `DoorClientService.Moved` comes once for each leaf, so a
  gate tells twice.

## The rooms

- The shop is `Workspace.Map.Village.Shop`, and the two houses are `House3` and `House4`. Each one is one
  model that a device gets whole (`ModelStreamingMode` Atomic). The map around them did not move.
- The doorway is 5 x 7.6 studs, enough for a player with a wheel and for the camera behind them.
- The shop's counter is `CounterBlock`, 16 x 3.2 x 3 studs. The attachment `Counter` is in the middle of its
  top, and its LookVector points at the door. Mirja has 11 studs behind it.
- Snow lies only on models of its own, `SnowOnShop` and so on. The houses themselves carry none.
- Trodden snow lies under and before the three houses, because the white grass of the fields grows through a
  floor.
- `SeasonWeather` fades the flakes out while the camera is in a room. They go on falling unseen, so they are
  there at once outside.

## Chosen while the developer slept

- **All prompts join the list, not only the seats.** Otherwise a board and a part could still show two
  buttons.
- **Running costs nothing.** The plan has no bar for it.
- **Shift is held. The left stick's press and the Run button switch running on**, and it ends when the
  player stands still. A thumb can't hold a button and steer at the same time.
- **Running on ice is 15**, the same part slower as walking.
- **Slow-downs multiply, and nobody goes slower than 5 studs a second.**
- **A tap on a dot brings the button there for three seconds.** It could also use the thing at once. But
  then a finger would press something that has not said what it does.
- **Only the device sets the walking speed.** Roblox moves each player's body on their own device, so the
  server would be late. It says how much slower a player is. Checking for cheats is a later piece (file 04,
  section 12).
- **Doors shut by themselves, and everybody may open the village's doors.** The plan says neither.
- **A button that has to be held says so before the first press:** "hold 3 seconds" stands beside the words,
  unless the use has a note of its own. After a short tap it says "Hold it for 3 seconds" for two seconds.
- **At a car the nearest seat wins, and not always the driver's.** Otherwise it would say Drive at the
  passenger's door too.
- **"Put the battery down first" comes to somebody who stands there.** They stand at most 5 studs away for 0.3
  seconds, their body or the camera is turned to it, and they have carried the thing for 5 studs. So nothing
  flashes on the way past, and nobody puts down what they have just bought. It comes at everything that needs
  empty hands, and not only at seats.
- **A dot leaves Jump and Run free on a touch screen.** Otherwise a tap for a jump would go to the dot. The
  player turns a little, and the dot is back.
- **Roblox's own list of players is off.** On a computer it hung over View, Get out and the test panel. The
  Friends and Global boards are the same list, so the board of lap times has to switch it on again.
- **The two houses are numbers 3 and 4,** the nearest ones across the street from the shop. Their rooms are
  empty.
- **The windows are bright panes, and nobody looks through them.** Real ones come with the models.

## What was tried

In Studio, alone, with keys and mouse and as a simulated Galaxy A06:

- The bench of the bolt test: one button and dots, pick up, Fit, Work mode and back, a wheel beside the
  seats, a wheel dropped beside the van.
- In and out of the van and the Kettu, the boards, and a run along the street: 12, 18 with Shift, 12.
- On the lake 10 and 15.
- All three doors, from both sides, by day and at night, with empty hands and with a wheel, in both views.
  On the phone with a tap and the thumbstick. Standing in the doorway for 13 seconds, and pressing Close
  there. Every frame of the swing was written down: no jump in it.
- The barn door of a farm: the button from 7 studs in front, close up at every angle, and Close from inside.
  The doorway is 22 studs wide, so from its middle no open leaf is in reach.
- The van's back: with a wheel in the hands only Load shows, and no seat. The server refuses the seat too when
  a device asks for it. With empty hands the button is on what you look at, and the rest are dots.
- Shift held while sitting down, and while Roblox's menu opens: 12 afterwards. The same when Shift goes up
  while the chat is open.
- A button that has to be held for 3 seconds, with E. It fills evenly and runs once, and nothing more happens
  while the key stays down. Let go after one second, walking out of reach and Roblox's menu all stop it. Looking
  over at another thing doesn't.
- The same with a finger on the phone, also one that slides off the button. When the thing takes only a tap
  after that, lifting the finger doesn't press it.
- On the computer a thing under View and Note, on the phone one on Jump, and one at the right edge of a screen
  as large as a tablet's.
- At the van's driver's door, beside the front wheel: Drive, whether the camera looks at the driver's seat, the
  middle one or the far one. At the other door Ride along. On the phone a tap on a dot, and one back.
- A battery and a wheel carried to the van: the words at its door, nothing on a walk past the whole van, and
  Load at its back. At Mirja's counter the words come for the old battery, and not for the pump just bought
  there. All around the Kettu with a wheel it says Fit wheel or Open door, and never the words.

## What was not tried

- **A real gamepad.** The tools send its buttons as keys of a keyboard, so nobody has pressed X or the left
  stick yet.
- **Two players at one door.** The specs have a second player, but nobody has watched it.
- **A real phone or tablet.** The simulated ones have no real touch and no slow connection. One thing to look
  at there: tap the sky, and then hold a button at once. In the simulator that press was lost now and then, and
  it was lost on Run too. So it looks like the simulator's own fault, but nobody has made sure.
- **No spec loads `UseClientService` itself or its `_Button`.** Their rules have specs, and the rest was only
  played by hand.

## Not in this piece

- In front of the van's nose, on a strip 2 studs wide, the middle seat is the nearest one, so it says Ride
  along there. One line in `VehicleSystem` would end that: `Weight = -0.5` for the driver's seat.
- Seen from the street, flakes still fall in a room behind an open door.
