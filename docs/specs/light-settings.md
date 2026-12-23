# Light settings

Branch `light-settings`. A `Lighting` block in `places/main/default.project.json`, a shadow for the
Kettu, and a small spec for each. Until now the file that CI publishes had no `Lighting` at all.
Roblox then takes an old light called Compatibility, which it has switched off. So each time you
open Cold Start Staging, Studio moves it to the next light and shows the pop up "Lighting Technology
Migration". It also means that nothing in that place throws a shadow.

## What changes

| Setting in `Lighting` | From now on | Until now | What a player notices |
|---|---|---|---|
| `GlobalShadows` | On | Off | The sun throws shadows |
| `TimeOfDay` and `GeographicLatitude` | 06:43 and 45 | 14:00 and 41.7 | The sun stands 10 degrees high, as at noon in winter. A shadow is almost 6 times as long as the thing is tall. Before, the sun stood 55 degrees high |
| `LightingStyle` | Realistic | Soft | Finer light and shadows. Car lights can throw real shadows once the cars have lights |
| `PrioritizeLightingQuality` | Off | Off | A weak phone gives up shadows first and still sees far down the road |
| `Brightness`, `Ambient`, `OutdoorAmbient`, `EnvironmentDiffuseScale`, `EnvironmentSpecularScale`, `ShadowSoftness` | As in a new Baseplate | Roblox's oldest values | More difference between sun and shade, and metal that mirrors a little of the sky |
| `Technology` | Future | Not in the file | No pop up in Studio |
| The attribute `RBX_LightingTechnologyUnifiedMigration` | On | Not in the file | Nothing. Roblox keeps the style and the quality from this file |

## Why each one

**The style.** Your own car's lights throw shadows (file 04, section 8.4). With Soft, a lamp has no
clear shadows. Roblox's
[page on outdoor light](https://create.roblox.com/docs/tutorials/use-case-tutorials/lighting/enhance-outdoor-environments)
says that a game has to pick Realistic for them.

**The cheap phone.** A device that gets slow falls back to the cheaper Soft light by itself, most
often a weak phone, says Roblox's
[page for artists](https://create.roblox.com/docs/onboarding/artists). `PrioritizeLightingQuality`
says what goes first then: the light or the view distance
([page on light](https://create.roblox.com/docs/environment/lighting)). Off means the light. At 100
km/h the car covers about 100 studs a second, and at the lowest quality a device may draw no more
than 500 studs ([page on design](https://create.roblox.com/docs/performance-optimization/design)). So
the road ahead is worth more than a shadow.

**What that means for the long shadows.** Roblox turns shadows off by itself at its three lowest
quality levels
([page on performance](https://create.roblox.com/docs/performance-optimization/improve)). So on the
cheapest phones the low sun is there, but its long shadows can be missing.

**What the phone test has to measure.** One builder in the
[developer forum](https://devforum.roblox.com/t/let-there-be-unified-light-unified-lighting-is-fully-live/3401512/360)
saw Realistic take about 200 MB more memory than the old ShadowMap, and didn't say on which device.
So the memory test on the cheap phone runs once with each style. No script can switch it: when
`clock-and-panel` tried on 23 December 2026, Studio answered "The current thread cannot write
'LightingStyle' (lacking capability PluginOrOpenCloud)". So the test place is published once with
each style, and if Realistic is too much for a cheap phone, the whole game gets Soft.

**The sun.** `Lighting` can't put the sun this low in the south at 12:00. The branch `season-test`
found the way round it: an early hour on another latitude. These two numbers put the sun where that
branch has it at noon in winter. It stands still there until the clock moves it (file 04, section
8.4).

**The Kettu's shadow.** Every part you see of the car had its shadow switched off. In the new light
the driver threw a shadow on the road and the car didn't, so it looked as if it floated. Now its 17
big parts throw one: the nose, the tail, the wings, the doors, the roof, the pillars and the tyres.
The small ones stay off, because only big objects cast shadows (file 04, section 13.2).

**The old setting.** `LightingStyle` and `PrioritizeLightingQuality` replace `Technology`, and
Future is the old name for Realistic. It is still in the file because Studio reads a missing
`Technology` as Compatibility, the light that the pop up is about.

**The mark.** Studio puts a hidden attribute on `Lighting` in its own files. It says that the place
already uses the two new settings. Without it Roblox takes the place for an old one, and sets both
from `Technology` while it loads, whatever the file says. The spec found that on Roblox's own
server:

| In the file, beside Realistic and Off | What the server made of it |
|---|---|
| `Technology` on Future, no mark | Realistic and On |
| `Technology` on Unified or left out, no mark | Soft and Off |
| `Technology` on Future, with the mark | Realistic and Off |

I found no page of Roblox about the mark, and names that start with RBX belong to Roblox. If it
ever stops working, the spec goes red.

## What stays out

The haze, the clouds, the weather and the colours of each hour belong to the season and the weather.
`season-test` sets those itself. It leaves the style, the quality and `GlobalShadows` alone, so it
gets the ones from here.

## How I checked it

- A place built from `main` has no `Lighting` in its file. Built from this branch, it has all the
  settings, and they are still there after the publish step has written the file again.
- The new spec, `Specs/Place/Light.spec.luau`, runs on Roblox's own server in CI. It asks for the
  height of the sun, the shadows, the style and the quality.
- A second spec, `buildStandInKettu.spec.luau`, counts the parts of the Kettu that throw a shadow:
  those 17 and no other. It failed before the change.
- Rojo's plugin can set all of them in an open window except `Technology` and the mark, and it skips
  those two without a warning. So the look can be tried before the merge, and the pop up only after
  it.

## What to look at before the merge

The main chat looked at it in your window on 22 December, joined with pull requests 11, 14, 16 and
17. The last column says what it saw. To look again:

1. Connect the window to this branch with Rojo, and accept the changes in `Lighting`.
2. In Cold Start Staging, delete `ColorGradingEffect` and `BloomEffect` under `Lighting`. Studio
   made them when it moved the place to the next light. They change the colours, and the published
   place won't have them.
3. Press Play, press Esc, and open Settings. Set Graphics Mode to Manual and Graphics Quality to 10.
   At the lowest levels Roblox draws no shadows, so you would look for them in vain.

| Try this | This should happen | Seen on 22 December |
|---|---|---|
| Stand on the test ground | The sun is low in the south east, and your shadow is long | Yes. The signs, the van and the engine on its stand throw long shadows too |
| Look at the Kettu from the side | Its shadow starts at the tyres, and light falls through the windows | It looks right, with the shadow of those 17 parts switched on by hand in the running game |
| Drive the Kettu towards the sun and away from it | You see the road and the panel well both ways | Not yet |
| Walk round the car of the bolt test | The bolts on its dark side are easy to see. If not, `OutdoorAmbient` has to go up | Easy to see at the front corner on the right, so `OutdoorAmbient` stays |
| Look through the windscreens | You see what is behind them | The road and the signs, a little paler than outside |
| Set Graphics Quality to 1, as a weak phone has it | The shadows go, and you still see the far end of the lanes | Yes, both |

## What to try right after the merge

First close Cold Start Staging without saving. After the merge, wait until "Publish to staging" is
green, and open the place again. The pop up about the light stays away. For the long shadows, set
Graphics Quality to 10 as above.

## Not checked

- The pop up, because it reads the published file.
- The Kettu's shadow as this branch builds it. The main chat switched the same parts on by hand.
- The view while you drive towards the sun.
- A real phone.
- Car lights with shadows, because no car has lights yet.
