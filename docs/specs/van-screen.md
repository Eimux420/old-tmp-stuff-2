# A clear windscreen, and a van that stops in R

Branch `van-screen`, from `order-1`. Three things the main chat's tester saw.

## What changed

1. **The test tools are off** until somebody taps **Driving tools** in the test panel (key T): the four grip boxes, the
   Setup, and "50 to 0 km/h in -- m". Another tap hides them. They stay as they are when you leave the car and get in again.
2. **The windscreen is clear.** The speed box is smaller and stands at the top left, off the dials and the road. On a touch
   screen the buttons at the top are less high, and **Unstuck** is only there while it does something. So four are left:
   Stop, Lights, View and Get out.
3. **In R the van stops soon** after you let go of S or BRAKE. With no pedal pressed in R the brake goes down to 30% by
   itself. Going forward it rolls on as before.

## Chosen while the developer slept

- **The small speed box is the same on every screen,** because it lay over the dials on a big one too.
- **The Setup goes with the test tools.** It is the only place to pick the tyres, the steering help and the gears by hand.
  Whether players get some of that in a menu of their own is a question for the morning.
- **With the gears by hand** nothing brakes by itself in R. Somebody who shifts by hand drives by hand.

## What was tried

Two new specs: one backs up, lets go and stands; one rolls on forward with no brake. Not played in Studio yet.
