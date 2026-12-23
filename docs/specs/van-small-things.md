# Small things in the van that the testers found

Branch `van-small-things`. It stands on `friends-move-car`.

| What was wrong | What happens now |
| --- | --- |
| A friend on foot shoved the van 2.9 studs while somebody sat at the wheel | The van stays where it is, and the friend still stops at its side |
| "Bring the van home" took the van from a friend who had just got out far away | It says "A friend needs the van out there", and the van stays |
| The steering help on touch only turned the van back along a road up to 40 degrees away | It works up to 50 degrees. A van that points farther away still crosses the road |
| On a phone START lay over the temperature dial | START is smaller there, 108 instead of 132, and the dial is free |
| With the choke at 100 % the line still said "Pull the choke out" | The line changes with the choke, as the big words and the light do |
| Shift + C pushed the choke in for somebody who still held Shift from running | Shift only counts once it was let go in the seat |

## How it works

- **The shove.** Each player's own device moves their body, so on the driver's device nothing could stop a friend, and
  the brakes lost. `FriendBodies` lets friends go through the van on the driver's device only. On their own device the
  van is still a wall, and that device says where they stand.
- **The van home.** The post at the gate asks the rule that a faint asks already, `VanRules.isNeeded`: a friend keeps the
  van while they are nearer to it than to the farm. Whoever asks at the post doesn't count.

## Chosen without asking

- **50 degrees and not more.** Somebody who drives straight across a road must not be pulled into it.
- **Shift + C stays.** It is the only key that pushes the choke in, and the big words name it.
- **A van on a tow rope can still be shoved.** Only the van with the driver was tried.

## What was tried

Specs for the bodies, the choke's words and a road 45 degrees away. Played alone in Studio, with a body that the server
walked into the van's side for 2 seconds, engine on:

- Without the mend the van moved 4.26 and 4.17 studs, with it 0.00 and 0.00. The body stopped at the side.
- Choke at 0, 100 and 75 %: "Pull the choke out", "Push the choke in a bit" and "Hold Start to start the engine".
- Sat down with Shift held: C pulled the choke out to 25 %. Pressed in the seat, Shift + C pushed it in to 75 %.
- On a simulated phone START stands beside the dial.

Played with two players on one PC, 23 December:

- A real friend pushed the van's side for 2 seconds, engine on and somebody at the wheel: 0.00 studs, 3 of 3.
- The van stood in the village with a friend beside it. At the gate "Bring the van home" said "A friend needs the van out
  there", and the van stayed.
- One player fainted in the village. The van stayed with the friend at the wheel, and with the friend beside it. With the
  friend at home it came home.
