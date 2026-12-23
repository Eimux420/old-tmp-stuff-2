# One button

Branch `one-button`, on top of `order-1`. Order 2 of Phase 1. One list of everything a player can use where
they stand, and one button for the best choice. One place that knows what the player is doing, and one that
sets how fast they walk.

## Why

Today a seat and a part can both show E, and only the seat hears it. Each system switches Roblox's camera,
thumbstick and chat by itself. Nobody sets the walking speed, so it is Roblox's own 16.

## What the player gets

- **One button with words** on the best thing in reach. E, X on a gamepad, or a tap on it. It does what it
  says.
- Other things in reach show a small dot without words. A tap on a dot brings the button there.
- **With something in the hands** the button only offers what works with full hands: the spot where the part
  fits, or a door. It never says Sit.
- **Running:** hold Shift, press the left stick, or tap the Run button. With a big part in both hands you walk
  slower, and can't run or jump.

## The new system

`Modules/Systems/Core/UseSystem`. The rules are three files without any Roblox objects in them, with specs:

| File | What it answers |
|---|---|
| `UseRules` | Which use wins |
| `StateRules` | What a player may do while they walk, carry, bolt, read or sit |
| `SpeedRules` | How fast they go |

### Which use wins

The nearest one the player looks at. Looking a quarter turn away from a thing counts like 30 studs more. That
rule comes from the bolt test. The button stays where it is until something else is better by one stud, so
it doesn't jump between two things.

### What the player is doing

The strongest one counts, from the top:

| State | The button offers | Walk | Run | Taken from Roblox |
|---|---|---|---|---|
| Sitting | nothing, the car has its own keys | no | no | nothing, the car does that |
| Bolting | nothing, Work mode has its own keys | no | no | camera, thumbstick, chat, jump |
| Reading | nothing | no | no | thumbstick, chat, jump |
| Carrying | what works with full hands | yes | yes, unless it is heavy | nothing |
| Walking | everything | yes | yes | nothing |

### How fast

| | Studs a second |
|---|---|
| Walking | 12 |
| Running | 18 |
| Walking on ice | 10 |
| Running on ice | 15 |

A slow-down is a part of that speed, such as 0.8. Several of them multiply, and nobody gets slower than 5.
Something of 5 to 25 kg makes 0.8 of it, and something heavier 0.7. Both stop running and jumping (file 01,
section 3).

## What other systems call

On the server:

```luau
UseServerService:Add({
	Id = "shop-door", -- at most 32 letters
	At = door, -- the part or attachment that the button floats over
	Text = "Open",
	WithFullHands = true,
	OnUse = function(player) ... end,
})
UseServerService:SetText("shop-door", "Close")
UseServerService:Remove("shop-door")

UseServerService:SetHands(player, 11) -- kg, or nil for empty hands
UseServerService:SetState(player, "Bolts", "Bolting") -- nil when it is over
UseServerService:GetState(player)
UseServerService:SlowDown(player, "Hunger", { Factor = 0.85 }) -- nil when it is over
UseServerService.Used:Connect(function(player, id) ... end)
```

On a player's device, for uses with a remote of their own, and for keys:

```luau
UseClientService:Offer("Parts", { { Key = "wheel1", Place = wheel, Text = "Pick up wheel", Act = pickUp } })
UseClientService:SetState("WorkMode", "Bolting") -- nil when it is over
UseClientService:AddKeys(context, { "Carrying" })
UseClientService.StateChanged:Connect(function(state) ... end)
```

The server checks each use again: that it exists, that the player lives and doesn't sit, bolt or read, that
they are at most 3 studs farther away than the button's reach of 7, and that `Utilities/Permissions` lets
them. Net limits it to 5 a second.

## Seats and boards

Every `ProximityPrompt` (the seats of both cars, the rowboat and the boards) keeps working underneath. The
server takes its look and its key away, and the device puts it on the list. Our button then presses it. So
`VehicleSystem` and `EngineSystem` stay as they are, and `van-on-the-road` can take the prompts out.

## The bolts

`PartSystem` puts its parts on the list, and Work mode says that the player bolts. Its own markers, colours
and copy of the screen facts go: it uses `UseSystem`, `Shared/Theme` and `Utilities/Screen`.

## The door

A door is a leaf with a hinge. The server says whether it is open and to which side, always away from the
player. Every device turns the leaf by itself, so it is smooth. While it moves, nobody gets stuck in it.
`DoorServerService.Moved` tells other systems that a door opened or closed.

The shop and the houses are solid blocks so far, so their doors have nothing behind them. The door is ready,
and one stands in the test grounds.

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

## Not in this piece

- The doors of the shop and of two houses, until they have an inside.
- A use that has to be held. `kettu-on-blocks` needs the first one.
- `VehicleSystem` and `EngineSystem` still switch the prompts and the thumbstick by themselves.
