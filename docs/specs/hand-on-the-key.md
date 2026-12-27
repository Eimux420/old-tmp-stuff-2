# A hand on the key

Branch `hand-on-the-key`, from `day-base-34`. It goes on with "adding hands to the game, a little bit of The Long Drive
mechanics".

In the van both gloves stay on the steering wheel while the choke slides out and the key turns, and nobody touches them.

## What you see

- **Move the choke, and your right hand goes to its knob.** It goes out and in with the knob, for as long as it moves.
- **Hold Start, and your right hand goes to the key.** It turns the key and holds it while the starter turns. It lets go when
  you do, or once the engine runs.
- **Switch the engine off**, and the hand turns the key back.
- Then it goes back to the steering wheel. The left hand never leaves the wheel, and you can steer all the time.
- What you press works at once, as before. The hand shows it, and nobody waits for it.
- No hand goes there with the view from behind. Whoever has **Reduce motion** on in Roblox's settings keeps both on the wheel.

## How

- `HandRules` in `EngineSystem`'s `_EngineViewSetup` says what the hand is on now: the key, the knob or the wheel. `DriverHand`
  beside it tells the rules what the engine does, so keys, buttons, the slider and a gamepad all work without a line of their
  own.
- `EngineClientService` remembers when the player moved the choke last. The choke helper pushes it in by itself as the engine
  warms up, and the hand must not hang on the knob for that whole drive.
- `VehicleClientService:Reach` takes the hand there. It works like `ShakeView`: the engine asks, and the driving moves the
  driver's view.
- `SteeringHands` moves the right hand between the wheel and that thing. It reads where the thing is from the motor that moves
  it, so it needs no numbers of the van.
- `GlovedHand` gets a third shape, `Pinch`: a thing between the thumb and the fingers.
- `VanView` and the start screen stay as they are. Nothing is sent, and only the driver's own screen shows it.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Does the choke wait for the hand? | No | The engine starts by what you press. A wait would feel slow, on a phone most of all |
| Which hand? | The right one | The key and the knob are to the right of the wheel, less than an arm's length away |
| And with Start held down for long? | The hand stays on the key | That is what a cold start looks like, and the other hand can still steer |
| On a phone? | The same | The Start button lies over the key there, so the hand is behind it and never on top |

## Try it

1. Get into the van and sit at the wheel. Look ahead.
2. Press **C** a few times. The right glove goes to the round knob beside the dials and pulls it out.
3. Hold **F**. The glove goes to the key and turns it. It stays there until the engine runs.
4. Let go. The glove goes back to the wheel.
5. Hold **Shift** and press **C**. The glove pushes the knob in again.
6. Press **F** once more. The glove turns the key back, and the engine stops.
7. Press **V** and do the same. From behind there are no gloves.

## How it was tried

Played on 27 December in Studio by one player, on the PC and on a small phone (Galaxy A16).

- **A whole start** goes wheel, knob, key, wheel. The hand is at the knob 0.15 seconds after you press C, and at the key 0.1 seconds
  after the starter begins. It is back on the wheel half a second after you let go.
- **The choke helper** pushed the knob in by itself while the engine got warm. The hand stayed on the wheel.
- **Stopping the engine** takes the hand to the key for a moment.
- **Steering with the key held** works. The left hand goes along with the wheel, and the right one stays on the key.
- **Getting out in the middle of it** leaves no glove behind. With V there are none.
- **With Reduce motion on** the hand stays on the wheel.
- **On the phone** the START pad lies over the key, so you see the arm go under it. The pads always stay on top of the hand.
- By day and in the dark the hand is easy to see, and all four dials stay free.

Not tried: a real phone in a real hand.

## The step after it

Friends still see both of the driver's arms on the wheel. Their right arm goes to the same places in `friends-see-the-key`.
