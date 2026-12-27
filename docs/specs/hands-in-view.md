# Hands in view

Branch `hands-in-view`, from `day-base-26`. The developer wrote on 27 December: "adding hands to the game, a little bit of The
Long Drive mechanics". This is the first of three small steps. It is about what you carry. The wrench comes after it.

## What was there

A part that you carry hangs in the air, 2 studs before your belly. Your arms swing beside you as if you had nothing. In first
person Roblox hides your whole body, so you see a part that floats, and most of it lies below the picture.

## What you see now

- You carry a part with both hands. Your arms reach out and hold it at its sides. A wide part lies on your hands, and a door
  leans on them. Your friends see that on their screens too.
- In first person you see your own two arms on the part.
- In first person the part stays at the lower edge of the picture, however far up or down you look. So you see its top and
  your hands while you walk, and it leaves the middle of the picture free.
- Put it down, load it or fit it, and the arms go back.
- With empty hands, in a seat and in Work mode everything is as before.

## How

- The server does what it did: it keeps the part fast to the body, where every device sees it in the same place. It checks
  what you may pick up, and it knows nothing of arms.
- Each device looks ten times a second who has a part in their hands (`At` is `hands:<user id>`). For each of them it puts two
  `IKControl`s into the body, one for each arm. Roblox then bends the shoulder, the elbow and the wrist by itself.
- Where the hands go is not written down for each part. The device sends a ray at the part from the left and from the right,
  and the hand goes where the ray hits. So a new part needs no numbers. A part that is too wide for that is held from below,
  and one that also hangs too low for that (a door) gets both hands flat on its near side.
- The server holds a part up to 2.2 studs before the body, and a Roblox arm reaches 1.6. So each device brings the part just
  so much nearer that both hands reach it, and no nearer than the belly.
- Roblox hides the whole body in first person. `_OwnView` shows the two arms again right after it, only while you carry
  something. It stops in the same moment the part leaves the hands, because Work mode opens then and notes how the body looks.
- That the part comes nearer and goes up and down with your view is only on the screens. For the server it stays where it was,
  so reaching, fitting and putting down work by the same places as before.

New files, all in `ItemSystem/SystemPackage`: `ArmsClientService` (who carries what), `_Arms` (two arms on one part), `_OwnView`
(first person) and `HandPlaces` (the sums). No old file changes.

## Chosen while the developer slept

- The arms go to the part, and not the part to a hand. A hand swings while you walk, and a wheel on it would swing along.
- No animation yet. That would need an upload, and this looks right without one.
- Two hands for everything, small things too. One hand for light ones can come later.
- No arms with empty hands. Roblox's arms hang at the sides, where first person shows them only as stumps at the edge.

## The next two steps

1. `hand-on-the-wrench`: in Work mode your own hand holds the wrench and goes round with it.
2. `heavy-in-the-hands`: the part swings after your view and dips with your steps, more for a heavy one.
