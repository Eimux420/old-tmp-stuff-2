# A hand on the wrench

Branch `hand-on-the-wrench`, on top of `hands-in-view`. It is the second of three small steps to hands in the game. Until now
the wrench turned a bolt by itself.

## What you see now

- In Work mode a hand in a work glove holds the wrench. It goes round with the handle, with the thumb on the side of the bolt.
- A piece of its sleeve points to you, down on the right, and fades out. So it looks like your arm and hides little of the car.
  It has your colour in the crew, the same as your name on a ring.
- A friend who works on the same spot has a hand on their wrench too. Its sleeve has their colour and points to where they
  stand.
- The rings, the clicks and the wrench itself work as before. The hand comes and goes with the wrench.

## How

- Your body stands beside the car in Work mode, and the camera is close to the bolts. Your real arm can't reach there, so the
  hand is a thing of its own: the glove that also carries the parts (`GlovedHand` in `ItemSystem`), closed around a handle.
- Each tool says where its handle is (`HANDLES` in `_HandTool`). The fist goes around that place. The way to the elbow says
  how the fist is turned, so it never flips while the handle goes once round.
- The hand is only on the screens of those who are in Work mode there. The server knows nothing of it.
- The finished tools are loaded when the game starts. Without that the hand on your very first bolt was empty for a moment.

## Chosen while the developer slept

- A glove and not a copy of your own hand. Many Roblox bodies have a plain block for a hand, which would hide the whole
  wrench. A glove has fingers that go round the handle, and everybody has one in this cold.
- The glove is made of plain parts, as the first wrench was. A finished one from the model maker can take its place later.
- A short sleeve that fades out, and not a whole arm. A whole arm covered the wrench at some steps.
- One hand. The other one would only hide more of the bolts.

## How it was tried

Played on 27 December in Studio, by one player.

- The four bolts of a wheel, tight with the left mouse button, loose with the right one, and once more with **Tighten all**. In
  5,700 pictures there was never more than one hand and one tool, never a hand without its tool, and both were gone when the bolt
  was done.
- The very first bolt of a fresh game: the wrench is in the hand at once.
- A small phone in Studio's simulator: the hand holds the wrench beside the ring under your finger, and covers no button.
- Not tried: two players on one part, the socket set and the ratchet in the hand, a real phone.
