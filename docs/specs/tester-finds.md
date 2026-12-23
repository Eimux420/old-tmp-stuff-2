# Small things the testers found

Branch `tester-finds`, on top of `live-save`. Five small things from the test rounds of 23 December.

| What the testers saw | What it is now |
|---|---|
| The job board says "Take 6 letters" while you have them | The button is away for as long as you still have letters |
| The cold warning lies over the line of the radio | The radio's line hides while a warning shows |
| "Add a log" shows from 7.7 studs, where the stove hardly warms you | The button shows only where the stove warms you, up to 6 studs from its front |
| When the first player leaves, their friend is on another farm and reads nothing | They read "Anna has left. Now you are on your own farm.", or whose farm it is, for 10 seconds from when they stand on it |
| The sign TEST GROUNDS stands opposite the shop | It is gone. The way there is on the test panel: "Go to", "Old tests". The sign back to the village stays |

New for other systems: `UseClientService:HideWhen(id, isHidden)` leaves a button of the server's away on one device, and the
warning kind `News` says something that isn't wrong, only new. It is the least important kind.

## How it was tested

Played in Studio: the button on the job board was there before the letters and away with six of them. "Light the stove" came
at 5.6 studs from the stove's front and not at 6.7. The sign in the village is gone. The radio's line hid behind a warning.

Specs for the words of the line about a friend. The line itself needs two players and was not tried.
