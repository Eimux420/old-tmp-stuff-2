# The thermometer and the bread stay large while you drive

Branch `needs-while-driving`, on top of `hunger-warning`. The developer played on 24 December and asked: "why does the food and
temperature bar get super super small when I am driving?"

## What was wrong

In a vehicle small ones took the place of the large ones, as `ui-needs.md` said. The large ones grow with the window, and the
small ones didn't. So on the developer's wide screen the small thermometer was less than a third as high as the large one, and
its top was cut off.

## What a player sees now

| Where | Which ones |
|---|---|
| On foot | The large ones, as before |
| In a vehicle on a PC | The large ones, in the same place and just as large |
| In a vehicle with a phone or tablet | The small ones, because the thumbs need the left side |
| In a vehicle in a low window, less than 640 units below Roblox's own bar | The small ones, because the start helper takes the corner there |
| In Work mode | The small ones, as before |

`NeedLooks.isLarge` has the rule, and both sets ask it. So exactly one of them shows.
