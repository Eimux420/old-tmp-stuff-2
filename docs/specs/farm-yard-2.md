# Leave and come back

Branch `farm-yard-2`, on top of `farm-yard`. It is the second of the two pull requests of `farm-yard` in
`docs/game-design/07_phase_1.md`, order 3.

A farm can go and come back while the game runs. That is what happens when a player leaves and joins again, and
every piece after this one is tried with it.

## What you can do

Two buttons on the test panel, in the group "Farm":

- **Leave and come back.** Your farm goes: the house, the barn, both cars and everything that lies there. Two seconds
  later it stands again, from its record. A wheel that you moved lies where you left it.
- **Van home.** The van stands at the gate again, with its load. It does nothing while somebody sits in it.

## One place that builds

`_FarmSetup/FarmBuilder` is the only code that puts a farm into the world and takes it out. It always goes the same
way:

| Step | Coming | Going |
|---|---|---|
| 1 | House and barn, with their doors | `FarmServerService.Gone` |
| 2 | The van | The things, which go into the farm's record first |
| 3 | The things that lie around | The van |
| 4 | The Kettu, which looks at the things to know its parts | House, barn and Kettu |
| 5 | `FarmServerService.Ready` | |

So a thing always has a floor under it, and a load finds its van. A new farm gets its start kit before the van comes.
Whoever stands where the van comes is set down at the start place beside it. A farm that broke while it was built still goes
away whole.

## For the other systems

```luau
-- Put your things on the farm here, and take them away here.
FarmServerService.Ready:Connect(function(farmId) ... end)
FarmServerService.Gone:Connect(function(farmId) ... end)

FarmServerService:ComeBack(farmId) -- the button
FarmServerService:BringVanHome(farmId) -- true when the van is home

VehicleServerService:Move(uid, place) -- sets a car down at another place, at rest
```

- "Leave and come back" fires `SaveServerService.FarmSaving` first, so each system writes its drawer as it does before
  a real save. `FarmOpened` and `FarmClosed` don't fire, because the record stays open.
- So a system that puts something on the farm listens to `Ready` and `Gone`, and not only to `FarmClosed`. Otherwise
  its things stay when the farm goes.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| How long is the farm away? | 2 seconds | Long enough to see that it is really gone |
| Where is the van when you come back? | At the gate | The plan keeps no place for the van in the record. You never lose it this way |
| What if you sit in the van? | You get up, and the farm goes | It is the same when the owner of the farm leaves |
| Is the engine still warm when you come back? | No, it is the same cold van as at the start, with a full battery | Real saves decide that, in order 7 |
| Are the doors as you left them? | No, they are shut | Nobody keeps a door in a record yet |

## What was tried

In Studio, with keys and as a Galaxy A06 with taps:

- The farm goes and stands again with all 30 things, and a wheel that I had moved lies at its new place.
- It works from the panel with a finger, while I stand in the house, while I sit in the van, twice in a row, and while
  I am at the other end of the map.
- The van comes home from the barn. It stays when I sit in it.
- After the review: I sit in the van at the gate while the farm goes, I stand where the van comes back, and I stand
  there when it is brought home. Each time I stand beside it afterwards, unhurt.
- Specs: a load that is fixed to the van goes with it, and a farm can stand again after it was gone.

Not tried: a second player, and a load of coder B's `hands-cargo` in the van, because that branch isn't in `order-1`
yet.
