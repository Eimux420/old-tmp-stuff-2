# Whoever arrives in the van sits in it

Branch `sits-when-it-arrives`, from `day-base-36`. Found while playing `friends-see-the-key`: whoever joined in the van often
**stood** in the seat, with straight legs through the floor. Friends saw it, and you saw it yourself after V. It stayed so until
they got out and in again.

## What you see

- **Whoever arrives in the van sits in it with bent legs**, from the first moment.
- In every other seat all is as before.

## Why it was so

Roblox puts a script named Animate into every body. It bends the legs when it hears that its body sits down. `ArrivalSystem` puts
a new body into the seat at once, and that script starts a little later. So it never heard it, and played the way a body stands.
In Studio that went wrong on 2 of 3 joins.

## How

- `_SeatPoseSetup` runs on the player's own device. First it waits until Roblox's script has started, because that script ends
  every animation of its body when it starts. The sign that this is over is the first animation that it plays itself, the way a
  body stands.
- Then it uses `watchSeat`, which knows the seat of a body also when it sat before anybody asked. Nothing runs in a loop. It hears
  when the seat changes, and the animation stops when the body gets up.
- `bendLegs` plays the sitting animation that Roblox keeps in the same script. It is a little stronger than the way a body stands,
  and weaker than what the game plays itself, such as lying in a bed.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Only for the seat of the arrival? | No, for every seat | It is one rule with no guess about time. In the other seats Roblox plays the same animation too, and you see no difference |
| Does the server wait with the seat until the script listens? | No | The server can't know when that is. On a slow phone you would stand beside the van for a moment |

## Try it

1. Press **Play**. You arrive in the van.
2. Press **V**, hold the right mouse button and turn the view, until you see yourself through the side window. You sit on the seat.
3. Press **X**. You stand beside the van and walk as before.
4. Get in again. You sit.
5. With two players: both look at each other in the van right after joining.

## How it was tried

Played on 27 December in Studio by one player.

- **The first try did not work.** The body still stood in the seat. Roblox's script ended my animation a hundredth of a second
  after it began. Now mine waits for that script.
- **Five fresh joins, ten more arrivals and one join on a small phone:** the body sat every time, 16 of 16. In 4 of them Roblox's
  own animation was missing, so there the body would have stood.
- **All four seats of the van:** the body sits, and getting out leaves nothing behind. Walking looks as before.
- **The arms** still go to the wheel, and to the key while F is held.
- **In a bed** the legs lie at the same angles with this piece and without it.
- The server has the same animation on the body, and that is what friends see.

Not tried: two real players, and a real phone.

## Found on the way

Somebody who lies in a bed looks around and lifts both arms, as if they were awake. Friends in the room see it. `_SleepBodySetup`
takes the first standing animation that it finds in the body. Roblox puts two there, and one of them looks around. It was so before
this piece, and it is not mended here. The calm one has the name `Animation1`.
