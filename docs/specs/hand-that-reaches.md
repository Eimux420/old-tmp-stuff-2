# A hand that reaches out

Branch `hand-that-reaches`, on top of `heavy-in-the-hands`. It goes on with "adding hands to the game, a little bit of The Long
Drive mechanics".

In first person doors open, lamps go on and things jump into your arms, and nobody touches them.

## What you see

- Press E or tap the button, and your right hand comes into the picture from below. It wears the same work glove as when you
  carry something. It reaches for the door, the switch, the stove or the thing on the floor, touches it and goes back. All of it
  takes a third of a second.
- What you press works at once, as before. The hand shows it, and nobody waits for it.
- Pick something up, and the hand goes out to it. Then both hands hold it.
- A button that you hold down, such as "Lower the car", keeps the hand there until it is full or you let go.
- No hand comes for a refusal, with the view from behind, in a seat, in Work mode or while you carry something. Whoever has
  **Reduce motion** on in Roblox's settings sees none either.

## How

- `UseClientService` says what was pressed and where it is, with a new signal, `Pressed`. That is the only change outside
  `ItemSystem`.
- `HandReach` holds the sums: where the hand is at each moment, and how far an arm goes. Something further away than an arm gets
  the hand as far as the arm lets it, in the right direction.
- `_ReachingHand` in `ArmsClientService` moves the glove, for every picture right after the camera. It is made once.
- Only your own screen shows it. The server and your friends know nothing of it.

## The step after it

In the van the same hand turns the key and pulls the choke, right beside the dials.
