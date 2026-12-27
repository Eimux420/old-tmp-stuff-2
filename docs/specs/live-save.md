# Real saves

`live-save`, order 7 of Phase 1. It comes in small steps, each with a pull request of its own.

## Step 1: the shape of a save is settled

Nobody has a real save yet, so this was the last cheap moment to change its shape.

- **Ten drawers are in every save from now on:** money, needs, backpack, know-how, jobs and engine for the player, and ids,
  parts, vehicles and story for the farm. A save that lacks one is broken. It doesn't open, and what is stored stays as it
  is. Before, the player would have got an empty drawer, and lost what was in it.
- **The place of a loose thing may have a fourth number:** how far it is turned. Nobody writes it yet. Older servers refuse
  a save with it, so it would have cost a new schema later.
- **The example save in the tests is a farm of today**, with every drawer, all 55 parts, the van, and each kind of place.
  From the first real save on it stays as it is, and every later version of the game has to open it.

### For the other coders

- A new drawer is still free: older saves get a blank one. Leave `IsAlwaysThere` away for it.
- Another shape or meaning of what is in a save needs a new schema. `SaveSchema.luau` says how.
- coder-b: `ItemServerService` may write the turn of a loose thing as the fourth number of `p`, and has to read a save without
  it.

### How it was tested

Specs at GitHub. Nothing of it shows in the game.

## Step 2: what happens when something goes wrong, and what comes home

| What happens | What the player gets |
|---|---|
| A save can't load | They are sent out with "Your save could not load, please rejoin." Never an empty farm. What is stored stays as it is |
| A save from a newer version of the game | "The game was just updated. Please rejoin to get your farm." |
| A save from an older version | The original is put away first, then it is brought up step by step. When the original can't be put away, the farm doesn't open |
| A write fails once | Nothing. The next try comes after 8 seconds, then after 16, then every 32 |
| A player joins while saving is switched off | The amber line, as soon as their farm is open |
| A write fails twice in a row, or a check finds a mistake in the save | An amber line: "Your farm is not being saved. We keep trying." It goes away with the next good write |
| The switch that stops all writing is off | The same line. What is stored stays as it is, also when the player leaves. Once it is on again, the next write stores everything since then |
| A system failed to load on a server | No save opens there, because it would be written without that system's drawer |
| Something lies away from the farm, or was in somebody's hands | It lies beside the barn door next time, each thing in a free place of its own |

`SaveServerService:SetSwitch` takes the switch. Step 3 connects it to the live settings.

### Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Where is "beside the barn door"? | To the right of the big door as you come from the gate, in rows of four, 3.5 studs apart. Before, things from your hands lay at the gate | The plan says the barn door. The way in stays free |
| How important is the line about saving? | Under a storm and over hunger. Since `hunger-warning.md` under hunger, too | A storm can cost you the way home now. Hunger also has its gauge, but that was not enough |
| Does the switch stop every single write to Roblox? | It stops every change of a save. ProfileStore still notes which server has the save, and an original may still be put away | Without the note, two servers could have one farm |
| Is the van's engine still warm when you join again? | No. It is a cold van with a full battery, as after "Leave and come back" now | The van's engine has no values in the save yet. That is for whoever builds its battery and petrol |

### How it was tested

Specs at GitHub, for every line of the table. What was played is under "What was played" below.

## Step 3: settings that change while the game runs

Roblox has a page for this, **Experience configs**, on the Creator Dashboard. A change there reaches every running server
by itself. `Shared/Data/LiveValues` has the list:

| Name on the page | Usual value | What it does |
|---|---|---|
| `SaveWritesEnabled` | true | `false` stops all writing of saves, on every server. For when an update harms them |
| `ColdPercent` | 100 | How fast a body gets cold. 50 is half as fast. From 0 to 300 |
| `HungerPercent` | 100 | How fast a player gets hungry, in the same way |

- Nothing has to be on the page. A name that isn't there, a value of the wrong kind or one out of its range counts as the
  usual value.
- When the page can't be read, the usual values count, and the server asks again every 30 seconds.
- In Studio the page isn't asked, so a test is always the same. The button "Saving on, off" on the test panel, in the group
  Farm, tries the switch there.
- When the switch changes, every save is tried at once, so players read within a second that nothing is saved.

### For the other coders

```luau
-- Ask every time, and don't keep it.
LiveConfigServerService:GetNumber("ColdPercent")
```

Only the server knows these values. For a new one, add a line to `LiveValues`.

### Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Which numbers are live at first? | Cold and hunger, as a percentage of the plan | They are what testers will feel first, and only the server uses them. Prices and pay are also shown on the device, so they need a message to it first |
| What counts when a server can't read the page? | Saving is on | The page being down is much more likely than an update that harms saves at that moment |

## Step 4: real saves in the published place

- **In a published place every farm goes to Roblox's data stores**, through ProfileStore, into the data store `Saves`. That
  is once a minute, when you leave, and when a server closes. Each experience (staging, later production) has saves of its own.
- **In Studio a farm stays in memory**, whatever place is open there. ProfileStore isn't even loaded, because it writes a key
  of its own as soon as Studio loads it. So no test can harm a real farm.
- Each save says whose it is, so that Roblox finds it when a player asks to have their data deleted.

**From the first published version with this on, players have saves.** Another shape of a save then needs a new schema.

### Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Does the staging place save for real too? | Yes | It is the place where the developer tries it with a phone and a second device |
| What if the same account joins on a second device? | The first device is sent out with "Your farm is not open on this server any more. Please rejoin.", and the farm opens on the second | One farm is never on two servers. The first server writes a last time before that |

### What was played

In Studio, on a new Baseplate, all steps together with `order-1` of 12:05. Commands put the player and the things in place,
and pressed the panel's buttons.

- Two wheels outside the gate and one in the hands, then "Leave and come back": all three lay in a row to the right of the
  barn door, and nobody held anything.
- "Saving on, off": the amber line came, the radio's line hid behind it, and a second press took it away. The first words
  took two rows and touched "PULL CHOKE", so they are shorter now.
- The farm was closed and opened again, through the store in memory: 32 things of 32 were the same, with a wheel at bolts
  8830, a battery on the van, and the money.
- No red line on the server or the device.

Not played: a phone, and everything in the list below.

### What only the developer can try

Nothing here was tried on real servers. It needs the staging place with this version in it. Play it in the Roblox app, not
in Studio.

1. **Close and join again.** Fit two wheels, leave one bolt half done, put a battery into the van, take a wheel in your
   hands. Close the app. Wait ten seconds and join again. The bolt is still half done, the battery is in the van, and the
   wheel lies to the right of the barn door.
2. **Money and food.** Buy something, close the app, join again. The money and the backpack are as you left them.
3. **Two devices.** Join on the PC. Then join with the same account on your phone. The PC is sent out, and the phone has the
   farm. Nothing is missing.
4. **A server that closes.** Play for two minutes, then close all servers: Creator Dashboard, the staging experience,
   Servers, "Shut down all servers". Join again. Everything is there, also what you did in the last minute.
5. **The switch.** Creator Dashboard, the staging experience, Experience configs. Add `SaveWritesEnabled`, a boolean, with
   the value false, and publish it. In the game the amber line about saving comes by itself. Set it to true again
   afterwards. The line goes away.
6. **How long it takes.** Look at how many seconds pass from joining to standing on your farm.

If a farm doesn't come back, close nothing and tell the main chat the time. Roblox keeps older versions of every save
for 30 days.

## Step 5: a farm can stay after its owner has gone

`SaveServerService:SetStay(seconds)` lets a farm stay on the server for a while, so that friends can get out of its cars.
Without it everything is as before, and a farm closes at once.

- The farm is saved in the moment its owner leaves, and the save is let go of. So the owner can open it on another server
  right away.
- What stays is a copy. Nothing that happens to it is saved.
- `FarmLeft` fires when the owner has gone, and `FarmClosed` when the time is over. `HasLeft` answers in between.
- When the owner is back earlier, the copy closes first, and then the farm opens from its record. So nothing is there twice.
- A farm that another server has taken over still closes at once. So does one that is not worth staying for, such as one that
  could not be built (`SkipStay`).

Tested by specs, with a store that can fail.
