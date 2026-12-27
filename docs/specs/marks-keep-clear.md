# Marks and the button keep off the gauges

Two things that lay on each other on a phone, found when I played the first half hour as a new player on 27 December
(`docs/specs/new-player-hints.md`, pull request 163):

- The yellow marks of the letters lay on the button Drive and on the thermometer.
- The house door's button "Close" lay on the thermometer and hid the slice of bread. This one also on a PC.

## What a player sees now

| Where | Before | Now |
|---|---|---|
| A mark at the place of the button Drive | It covered the word | It stands on the button's upper edge, and is always behind buttons and gauges |
| A mark that waits at the left edge of a phone | On the thermometer | Under the thermometer, over the stick. On the smallest phone right of them |
| A mark for something far away in the top right corner | Hidden behind the buttons Bag and View | Under or beside them |
| A mark on a phone with a notch | All marks stood as far to the left as the notch is wide, so none was over its mailbox | Over its mailbox |
| A button of something at the left edge, such as the house door | On the thermometer and the bread | Right beside them, as it was with Halvor's card for a part |

A mark goes to the nearest place that is free, also into the corner between two things. On foot that can be further down,
because the stick and the buttons Run and Jump are among the things that it keeps off. In a seat it never goes down, because
the pedals are there. Where nothing is free it stays, behind the button.

## The files

| File | What changed | Whose it is tonight |
|---|---|---|
| `Shared/Look/ScreenThings` (new) | Knows where the gauges, the card for a part and the big button are, and whether they show | ui-designer |
| `Shared/Look/KeepClear` (new) | Finds the nearest free place beside such things. It has a spec | ui-designer |
| `JobSystem/SystemPackage/MarkRules`, `JobSystem/Implementation/_MailboxSetup` | The marks use both, lie behind everything, and count from inside the notch, as the camera does | Nobody's |
| `UseSystem/…/UseClientService/_RunButton`, `_RobloxThumbs`, `PartSystem/…/_Hud`, `BackpackSystem/…/BackpackButton` | One line each: here is Run, Jump, the stick, View, Bag | coder-b, and coder-c for the bag |
| `UseSystem/…/UseClientService/_Button`, `_ButtonPlace` | The button keeps off all that is to read at the left, one after the other, and not only off one card | coder-b |
| `SurvivalSystem/…/_WarmthViewSetup/NeedsView` | One unseen frame around the thermometer, the bread and the strip under them | coder-c |

`UseClientService:KeepOffCard` stays as it is for `PartSystem`.

## Chosen while the developer slept

- **The marks lie behind buttons and gauges.** What you press or read comes first. A mark is large and yellow, so half of
  it is enough to see where to go.
- **The button moves, and not the thermometer.** Everybody knows by now where the thermometer is.

## For somebody else

`PartSystem`'s small wrench marks (`_WorkMarks`) count from the edge of the glass too. On a phone with a notch they should
stand too far to the left by as much as the letters did. I didn't change them, because `PartSystem` is coder-b's.

## What was tried

Not tried in Studio yet. The specs of both rules are written.
