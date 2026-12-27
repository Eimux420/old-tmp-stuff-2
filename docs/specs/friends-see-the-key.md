# Friends see the hand on the key

Branch `friends-see-the-key`, on top of `hand-on-the-key`. That one shows the driver their own hand on the key and the choke. This
one is for everybody else: for a friend in the seat beside them, both arms of the driver stayed on the steering wheel.

## What you see

- **Somebody starts the van, and their right arm goes to the key.** It stays there while the starter turns. You see it from the
  seat beside them, through the windows, and on your own body when you press V.
- **They move the choke, and the arm goes to its knob.** It goes out and in with it.
- Then the hand is back on the wheel. The left one never leaves it.
- **The right arm is straighter on the wheel too.** Its elbow pointed over the wheel, and now it points to the middle of the van.
- An arm that is too short for the dashboard ends a little before it.

## How

- `DriverArmsClientService:Reach` takes the arm there. It is the same call as the one for the driver's own glove, and
  `DriverHand` makes both.
- `HandWay` is the way of a hand from the wheel to a thing and back, and the time it takes. It was in `SteeringHands`, and the arms
  use it too now.
- Both elbows point at the same place now, over the middle of the car.
- Nothing new is sent. Everybody's device knows already whether the starter turns and how far out the choke is.
- The choke helper pushes the choke in by itself, a little at a time. A friend's device sees only the choke. So a step of 3 or
  more, out of 100, is the driver's hand, and a smaller one is the helper.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Does the body lean over to the dashboard? | No | It leans to the wheel already. The arms of most bodies reach the key from there |
| Reduce motion? | The arm of the body still moves | That setting is about your own picture. A friend's arm is like any other movement of a body |
| Does the server say when the hand is on the choke? | No | The server would have to send one more thing for a look. A very slow pull shows no hand, and nobody misses it |

## Try it

1. Get into the van, press **V**, and turn the view so that you see yourself through the side window.
2. Hold **F**. Your right arm goes from the wheel to the key, and back once you let go.
3. Press **C** a few times. The arm goes to the choke.
4. With two players: one sits beside the driver and looks at them while they start the engine.

## How it was tried

Played on 27 December in Studio by one player. The camera stood where the eyes of a friend in the next seat are.

- **The first try found the elbow.** The arm went to the key, but its elbow stood up in front of the driver's face. I tried ten
  directions for it, on the wheel, at the key and at the knob. The one that the left elbow has already is the best: the arm is
  straight, and nothing jumps while it goes. Further down than 20 degrees under level the elbow flips by almost a stud.
- **Three bodies:** the developer's own, a tall thin one and a small one. The hand of the small one ends just before the key.
- **Getting out in the middle of it** leaves nothing behind.
- **With Reduce motion on** the arm still goes, and your own glove stays on the wheel.

Not tried: two real players. One Studio window has only one.

## Found on the way

Whoever joins in the van often **stands** in the seat, with straight legs through the floor, for everybody to see. Roblox's own
script bends the legs when it hears that its body sits down. It starts a moment too late to hear that. After getting out and in
again they sit. That is a small piece of its own.
