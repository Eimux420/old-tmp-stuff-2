# A hand that reaches out

Branch `hand-that-reaches`, from `day-base-29`. It goes on with "adding hands to the game, a little bit of The Long Drive
mechanics".

In first person doors open, the stove lights up and things jump into your arms, and nobody touches them.

## What you see

- Press E or tap the button, and your right hand comes into the picture from below. It wears the same work glove as when you
  carry something. It reaches for the door, the stove or the thing on the floor, touches it and goes back. All of it takes a
  third of a second.
- What you press works at once, as before. The hand shows it, and nobody waits for it.
- Pick something up, and the hand goes out to it. Then both hands hold it.
- For a button that you hold down, such as "Lower the car", the hand comes once it is full.
- No hand comes for a refusal, with the view from behind, in a seat, in Work mode or while you carry something. Whoever has
  **Reduce motion** on in Roblox's settings sees none either.

## How

- `UseClientService` says what was used, with a new signal, `Pressed`. That is the only change outside `ItemSystem`.
- `HandReach` holds the sums: where the hand is at each moment, and how far an arm goes. Something further away than an arm gets
  the hand as far as the arm lets it, in the right direction.
- `_ReachingHand` in `ArmsClientService` moves the glove, for every picture right after the camera. It is made once.
- Only your own screen shows it. The server and your friends know nothing of it.

## Chosen while the developer slept

- **The hand never makes you wait.** A door that opens only once the hand is there would feel slow, on a phone most of all.
- **Only in first person.** From behind you see your whole body, and it would need an arm that moves by itself. That can be a
  step of its own.
- **Always the right hand.** With one hand for everything there is one movement to get used to.
- **No sound of its own.** What you use has its own sound already.

## How it was tried

Played on 27 December in Studio by one player, on a PC and on a phone (Samsung Galaxy A16, on its side).

- **The house door, the stove, the van and a part on the floor.** The hand was there after a tenth of a second and gone after a
  third. What was pressed worked at once.
- **Picking something up.** The hand went out for a moment, and then both hands held the part.
- **No hand** came from behind, for a refusal, or with Reduce motion on. The door opened all the same.
- **On the phone** the hand never lay on the button. A tap on "Drive" left no hand behind in the seat.

Not tried: a button that you hold down. "Lower the car" is the only one, and it needs four wheels on the car first.

## The step after it

In the van the same hand turns the key and pulls the choke, right beside the dials.
