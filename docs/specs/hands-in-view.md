# Hands in view

Branch `hands-in-view`, from `day-base-26`. The developer wrote on 27 December: "adding hands to the game, a little bit of The
Long Drive mechanics". This is the first of three small steps. It is about what you carry. The wrench comes after it.

## What was there

A part that you carry hangs in the air, 2 studs before your belly. Your arms swing beside you as if you had nothing. In first
person Roblox hides your whole body, so you see a part that floats, and most of it lies below the picture.

## What you see now

- In first person you see your own two hands on the part: work gloves with a piece of sleeve in your crew colour.
- They hold each part as it needs it: at its two sides, around a bar, or flat on the near side of a wide one. A door or a
  bonnet stays beside you, and one hand holds it.
- The part stays at the lower edge of the picture, however far up or down you look. So you see its top and your hands while you
  walk, and the middle of the picture is free.
- Your friends see your whole arms reach out and hold it, and you do too with the view from behind.
- Put it down, load it or fit it, and the hands go with it.
- With empty hands, in a seat and in Work mode everything is as before.

## How

- The server does what it did: it keeps the part fast to the body, where every device sees it in the same place. It checks
  what you may pick up, and it knows nothing of arms.
- Each device looks ten times a second who has a part in their hands (`At` is `hands:<user id>`). For each of them it puts an
  `IKControl` into the body for each arm. Roblox then bends the shoulder, the elbow and the wrist by itself.
- Roblox hides the whole body in first person, and many bodies have a thick white block for an arm. So `_OwnView` doesn't show
  the real arms there. It puts two gloved hands (`GlovedHand`) on the part, made of plain parts. They are made once and used
  again for the next part, and only four places are set for each picture.
- Where the hands go is not written down for each part. `HandPlaces` feels the part with a small ball: from the left and the
  right, and from the body when it is too wide for that. So a new part needs no numbers. A finished model that is one mesh for
  two lamps, or for two drums on a thin rod, has nothing to feel between them. Those say it themselves in the attribute
  `HandsAt`, and `ItemModels` has the list. There are five.
- The server holds a part up to 2.2 studs before the body, and a Roblox arm reaches 1.6. So each device brings the part just
  so much nearer that both hands reach it: first up to the belly, and then the short way to the shoulders. A hose or a pipe on
  its back may go a little into the belly for that, where nobody sees it.
- In first person a part begins 20 degrees under the middle of the picture. `HandPlaces` feels its top from above at seven
  depths for that. So a seat counts with its tall back, and not with the air over its front.
- That the part comes nearer and goes up and down with your view is only on the screens. For the server it stays where it was,
  so reaching, fitting and putting down work by the same places as before.

New files, all in `ItemSystem/SystemPackage`: `ArmsClientService` (who carries what), `_Arms` (two arms on one part), `_OwnView`
(first person), `GlovedHand` (one hand) and `HandPlaces` (the sums). The crew colours move from `PartSharedService` to
`ItemSharedService`, because the sleeves need them too.

## Chosen while the developer slept

- Gloves in first person, and not the arms of your own body. I tried those first: on a plain Roblox body they are white blocks
  that fill a third of the picture. Gloves are slim, they fit the winter, and everybody's look good.
- The arms go to the part, and not the part to a hand. A hand swings while you walk, and a wheel on it would swing along.
- No animation yet. That would need an upload, and this looks right without one.
- Two hands for everything, small things too. One hand for light ones can come later.
- No hands while you carry nothing. They would only cover the picture.

## How it was tried

Played on 27 December in Studio, by one player.

- 22 kinds of part in first person on the last build, and 24 from outside: from a thermostat to a rear axle, a windscreen and a
  door. Both hands are on each of them, or one hand on a door and a bonnet.
- A wheel from the floor to the car: picked up, carried, fitted, lifted off, loaded into the van and taken out again. The hands
  come and go with it, and nothing of them stays behind.
- Looking up, ahead and down, and the view from behind and back.
- A small phone in Studio's simulator: the wheel and the hands cover no button.
- The player dies with a gearbox in their hands. It lies in the world, the hands are gone, and the new body holds the next part.
- Playing it found two mistakes, both corrected. A front seat lay below the picture, and from outside a radiator was held before
  the chin.
- Not tried: two players at once, a real phone, and the rest of the small parts in first person.

## The next two steps

1. `hand-on-the-wrench`: in Work mode your own hand holds the wrench and goes round with it.
2. `heavy-in-the-hands`: the part swings after your view and dips with your steps, more for a heavy one.
