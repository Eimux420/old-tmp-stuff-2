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
  the button is always about what the player looks at, also from the end of the counter.
- What they buy is in their hands at once, wherever at the counter they stand.
- Who puts a part down and presses again within 20 seconds is asked first: "You have the battery. Press again for another
  one." The shop did that for food already.

## Where it is

| File | What |
|---|---|
| `UseSharedService`, `UseServerService`, `_Uses` | `StandsOn`: the block that a use stands on together with others. Its reach counts from there, on the device and on the server. For the button all of them are as far away as the block, so only the look decides |
| `ShopServerService` | The goods stand on their counter. The shop asks before it sells the same thing again, for parts too |
| `ItemServerService:Give` | Puts a loose thing into somebody's hands, wherever it is |
| `putOut` | Gives the part that was sold |

## Chosen while the developer slept

- **7 studs from the counter, and not 10 from each thing.** It is the reach of every other button, and about where the
  customers stood anyway. The button comes one step later than before.
- **The whole counter counts, also from its end.** Who stands at the left end and looks at the coffee at the right end can buy
  it. They look at it, so that is what they mean.
- **The shop asks once, for 20 seconds.** Later a second battery is sold without a word, because then somebody means it.

## How it was tried

In Studio, alone, on 27 December 2026: on a PC, on a phone of 568 x 320 with a notch and on one of 844 x 390. The file had
this branch, 216, 217 and 218 on top of `order-1`. A test script placed the player and turned the view, and the presses
were real keys and real taps.

- From 8 studs there is no button. From 6.8 studs all seven goods have one, and each has the name of the thing in the
  middle of the screen. That was right from nine places on the PC, also at both ends of the counter, and from seven on the
  phones.
- The first try found a fault at the ends: who looked at the coffee from the other end of the counter read "Buy cinnamon
  bun", because that was nearer. Since then only the look counts between the goods of one counter.
- One press on the battery from almost 7 studs: it is in the hands, and 120 D are gone. With full hands **E** sells nothing.
- Put down and pressed again after a few seconds, the shop asks "You have the battery. Press again for another one." and
  takes no money. The next press sells one. After 30 seconds it sells without a question. The question fits on the small
  phone.

Not tried: two customers at one counter.

## Try it

1. Press Play. Press **T** and **Village**, and walk into Mirja's shop.
2. Walk to the counter slowly while you look at the rye bread. The first button that you see says **Buy rye bread 12 D**.
3. Take one step back and forward again, and look at the battery. The button says **Buy battery 120 D**, and never another
   thing.
4. Press **E**. The battery is in your hands.
5. Put it down with **Q** and press **E** at the battery on the shelf. The shop asks first.
