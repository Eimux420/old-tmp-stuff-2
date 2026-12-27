# Mends at Mirja's counter

Finds 1 and 2 of [the second play](second-play.md). Both cost a new player money: the button sold them another thing than
the one they looked at, and a battery that they had paid for stayed behind on the counter.

## What was wrong

1. Each thing on the counter had a reach of its own, 10 studs. From a step away some were in reach and others not yet, and
   the button took the nearest one that was. So who looked at the bread for 12 D got "Buy battery 120 D".
2. The shop sold from 10 studs, but the hands take a thing from 8. In between, the battery stood on the counter behind the
   button, and one more press bought a second one.

## What the player gets

- All goods of a counter come into reach at the same step: 7 studs from the counter, as for a door or a board. From there on
  the button is always about what the player looks at.
- What they buy is in their hands at once, wherever at the counter they stand.
- Who puts a part down and presses again within 20 seconds is asked first: "You have the battery. Press again for another
  one." The shop did that for food already.

## Where it is

| File | What |
|---|---|
| `UseSharedService`, `UseServerService`, `_Uses` | `StandsOn`: the block that a use stands on together with others. Its reach counts from there, on the device and on the server |
| `ShopServerService` | The goods stand on their counter. The shop asks before it sells the same thing again, for parts too |
| `ItemServerService:Give` | Puts a loose thing into somebody's hands, wherever it is |
| `putOut` | Gives the part that was sold |

## Chosen while the developer slept

- **7 studs from the counter, and not 10 from each thing.** It is the reach of every other button, and about where the
  customers stood anyway. The button comes one step later than before.
- **The whole counter counts, also from its end.** Who stands at the left end and looks at the coffee at the right end can buy
  it. They look at it, so that is what they mean.
- **The shop asks once, for 20 seconds.** Later a second battery is sold without a word, because then somebody means it.

## Try it

1. Press Play. Press **T** and **Village**, and walk into Mirja's shop.
2. Walk to the counter slowly while you look at the rye bread. The first button that you see says **Buy rye bread 12 D**.
3. Take one step back and forward again, and look at the battery. The button says **Buy battery 120 D**, and never another
   thing.
4. Press **E**. The battery is in your hands.
5. Put it down with **Q** and press **E** at the battery on the shelf. The shop asks first.
