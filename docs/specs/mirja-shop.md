# Mirja's shop

Branch `mirja-shop`, on top of `order-1`. Order 3 of Phase 1 (`docs/game-design/07_phase_1.md`): money,
the counter where you spend it, and the fixed places on the screen.

## What the player gets

- You start with 300 D. In the shop three samples stand on the counter, each with its price: the battery
  (120 D), the oil pump (140 D) and the head gasket (45 D).
- The button says "Buy battery 120 D". Press it, and you have a real battery in your hands. With something in
  your hands the button says "Put the battery down first", so the same key doesn't buy a second one by mistake.
- Your money is at the top right. It shows for six seconds when it changes, and all the time while you
  stand at a counter. For the first three seconds the change stands under it.
- When something doesn't work, the shop says why: too little money, or no room on the counter.

## Money

`EconomySystem` has the only code that changes money.

```luau
EconomyServerService:GetCash(player) -- nil while the save isn't open
EconomyServerService:TryPay(player, 120) -- false when it isn't enough, and then nothing is taken
EconomyServerService:Earn(player, 80) -- false when the save isn't open
EconomyServerService.CashChanged:Connect(function(player, cash, change) ... end)
```

- An amount is a whole number above 0. Anything else is a mistake in the code, and stops with an error.
- Only the player it belongs to hears how much it is, through the remote `Delta` as `("money", cash)`. Each
  value that only one player may know can go that way: a name, then the value.
- On a device `EconomyClientService:GetCash()` and `CashChanged` say the same. Nothing there can change it.

## A counter

`ShopServerService:AddShop` opens a counter from a list of goods, each with a sample, and a list of spots
where something sold can stand. `_MirjasCounterSetup` does that for Mirja, on the attachment `Counter` of
her room. What she sells is a list of part types in `MirjasShop`, and `Shared/Data/Parts` has the prices.

What is checked when somebody presses the button, all on the server:

1. `UseSystem`: they live, stand, have empty hands and are near enough.
2. Their save is open, and they have enough money.
3. One of the four spots is free. The one nearest to the sample comes first.

Then the thing is put out with `ItemServerService:Add` and goes into the buyer's hands with `PickUp`
(`putOut.luau`), and only then the money goes. Where they can't take it, it stays on its spot. If putting it out
fails, the player still has the money. A second press within a second after a sale does nothing, so a double press
doesn't buy two.

`ShopServerService.Bought` tells other systems who bought what, and in which shop.

## The places on the screen

`HudSystem` owns them, and other systems fill them:

| Place | Where | Who fills it |
|---|---|---|
| Bars | In Roblox's bar at the top, left | `warmth-stove` and later `hunger-food` |
| Goal | The same row, in the middle. One short line | `halvors-notes` |
| Money | The same row, right, beside the button Test | this piece |
| Warning | On foot a little below the middle, in a car a third from the top | everybody, one at a time |

```luau
HudClientService:Fill("Bars", function() return create("Frame")({ ... }) end)
HudClientService:SetGoal("Buy a battery at Mirja's shop") -- nil for none
HudClientService:Warn("cold", "Weather", "It gets colder") -- until EndWarning("cold")
HudServerService:Refuse(player, "The door is locked.") -- four seconds
```

- The top row is the one strip that no other screen uses, also not the van's on a phone while its engine is
  cold. Only Work mode has its title there, so the goal is away while you bolt.
- On foot the warning can't stand at the top: the button on a thing floats above what you look at, and the
  warning hid the button "Drive".
- `WarningRules` says which warning wins, in the order of file 02, section 13: you are down, a friend is
  down, why something you tried doesn't work, the weather, "Pull over", something froze.
- Every warning has a mark and a sound besides its words. One that waits behind another sounds when it
  shows.

## On the test panel

- **Money**: "+ 100 D" and "Take it all".
- **Screen**: "Every place" fills the bars, the goal and the warning, to see them on any screen. A second
  press empties them.

## Chosen while the developer slept

- **The bars stand beside Roblox's buttons, not below them** as file 02, section 13 has it. Below them
  the choke and its lights take the room on a phone.
- **The money shows when it changes and at a counter.** The plan only says that it shows when it changes,
  but at a counter you want to know it before you buy.
- **A refusal covers the weather for its four seconds.** File 02 has no place for it. It answers a press,
  and without it the shop would seem dead in a storm. It never covers that somebody is down.
- **Four spots on the counter.** What nobody carries out stays there, and somebody else can take it. When
  all four are full, the shop sells nothing more until one is free.
- **What you buy belongs to your farm** from the moment you pay, by its id. A guest buys for the farm where they are a
  guest, and it stays there when they leave (since `notes-facts`).
- **The remote `Buy` is not used yet.** The button in the world does it all. `Buy` stays in the list for a
  shop with a list on the screen.

## How it was tested

Specs for the money, the answers of the shop, a sale with a real save, and which warning wins. Played in
Studio: battery, pump, too little money for the gasket, the battery carried out through the door, a double
tap that bought one pump, four gaskets that fill the counter, a refusal during a storm warning, and every
place on the screen of an iPhone 13, on foot and in the van's driver's seat.

Not tried: two players at one counter, a real phone, and the published place.

## Not in this piece

- Mirja herself, food, and the shop's bell and sound of money.
- Snow falls inside the shop too. That is the weather's, and is written down for the main chat.
- When you leave and come back to the same server, what you bought is safe in your save but not in the
  world. `farm-yard` puts a farm's things back out. So no real players before that piece is in.
- A battery jumps back to the counter once it is 90 studs away. `hands-cargo` changes that.
