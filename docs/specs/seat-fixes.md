# Small fixes round the Kettu's seat

Branch `seat-fixes`, from `order-1`. A review of `d70a5fe..d7421e5` found four small things.

- **Picking up after a seat.** Roblox can leave `SeatPart` set after somebody got up. The items asked for it, so that
  player got no button for any thing until they sat down again. They ask for `Humanoid.Sit` now, as the parts do.
- **Two players at the Kettu's door.** Both pressed "Open door" at once, and the second press shut it again. A press
  within half a second after the door moved does nothing now, as at the doors of the house and the barn. A loose seat
  still opens the door at once.
- **The Kettu's seat.** "Sit down" goes away while somebody sits there. It used to stay for the others and did nothing.
  A device that sits its player down without asking the server gets thrown out one step later, as in the van.
- **The start of a device.** The seat's module waited for the player's humanoid and could hold up every module after it.
  It waits on its own now.

## How it was tried

The specs try the door, and the button while somebody sits. Not tried: a device that cheats, two real players, and a
`SeatPart` that stays set, which Roblox does only now and then.
