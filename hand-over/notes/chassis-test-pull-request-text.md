## Summary

A stand-in Kettu that you drive on asphalt, snow, slush and ice, with keys, a gamepad or by touch. The screen shows what each wheel stands on and how much grip it gets. You can switch the tyres and the driving assists while you drive.

```text
before every physics step, on the driver's own device
  read the keys, the gamepad or the thumbs
  one ray per wheel          -> which ground, how far away, how much grip
  VehicleSim.step            -> pure: numbers in, numbers out
    driving assists          -> steer, brake and shift for the driver
    engine and gears         -> how hard the wheels are driven
    chassis                  -> springs, tyres, brakes, weight
  one force and one turn     -> on the car's invisible weight block
```

```text
Modules/
├── Shared/Sim/Chassis.luau, EngineSim.luau   # the physics, with no Roblox parts in it
└── Systems/Gameplay/VehicleSystem/
    ├── SystemPackage/                        # any car: driver, server, camera, controls, screen
    └── Implementation/                       # this test: the stand-in Kettu and the test ground
```

`docs/specs/chassis-test.md` answers the test's two questions, and has every choice and why, and all the numbers.

## Evidence

**Before:** `main` has no car. Play gives you an empty Baseplate.

**After:** a laptop with the left wheels on asphalt and the right wheels on packed snow, and a small phone with the left wheels on packed snow and the right wheels on fresh snow.

![A laptop, left wheels on asphalt and right wheels on packed snow](https://github.com/Eimux420/cold-start/blob/277aeba0cc644e233330081bfbe20f00760eb4e5/docs/specs/chassis-test-laptop.jpg?raw=true)

![A small phone, left wheels on packed snow and right wheels on fresh snow](https://github.com/Eimux420/cold-start/blob/277aeba0cc644e233330081bfbe20f00760eb4e5/docs/specs/chassis-test-phone.jpg?raw=true)

How far the car needs from 50 km/h to a standstill, measured in Studio:

| | Winter tyres | Studded tyres |
|---|---|---|
| Ice | 51.3 m | **25.1 m** (file 01 asks for about 25 m) |
| Packed snow | 21.5 m | 19.2 m |
| Fresh snow | 24.2 m | 21.5 m |
| Slush | 19.4 m | 19.2 m |
| Dry asphalt | 12.7 m | 13.7 m |

- All 161 specs pass in Studio, and the five checks are clean.
- After a jump at 60 km/h and after a 3 m drop the car bounces 42 mm and stays down.
- A parked car stands still, on the flat and on the hill.
- The driving code takes 0.34 ms a frame on this PC. File 04 allows 2 ms there.
- Touch: on a simulated Galaxy A06 I walked from the spawn to the car, got in, drove, braked, backed up, changed the tyres and got out, all with one finger.
- Gamepad: every button works on the Xbox and PlayStation 5 gamepads that Studio simulates. In your place Cold Start Staging a gamepad can't steer yet. A small pull request for the project's settings fixes that.
- The car lets go of every key when another window comes to the front, and when a gamepad goes away.
- The main chat has played it in Cold Start Staging, together with the other two tests.
- Not tried: two players at once, and a real gamepad in the hand.

## What you decided

You said that the **Grip helper** feels better on in a turn on snow. So a drive with keys starts with it on now. A gamepad starts without help and a phone with all of it, as file 01 says. Steps 8 and 9 show the difference. If you like it better off after all, write that to the main chat.

## Merge Danger

**Door:** two-way. Nothing is saved, and no shared code changes. Three shared pages do: new words in `GLOSSARY.md`, the Grip helper's row in file 01, section 12.7, and your answer in `Questions to decide.md`.

**Blast Radius:** small.

Merging publishes the car and its test ground to Cold Start Staging, east of the spawn. Anybody there can drive the car.

## Try it in Studio with mouse and keyboard

1. Open your place **Cold Start Staging** in Studio. If Studio asks about a recovery file, click **Ignore**.
2. Write "connect the car" to the main chat, and wait until it says ready.
3. Click the blue triangle at the top left to play (or press F5).
4. Hold the right mouse button and drag to the right, until you see the blue board "DRIVE THE KETTU" and the orange car. Hold W to walk to the car. It takes about 15 seconds.
5. Press E at the car's door. You sit behind the wheel now.
6. Hold W to drive, and steer with A and D. When the screen says "E: gear up" or "Q: gear down", press that key.
7. Drive faster than 50 km/h, then hold S until the car stands. The screen shows how many metres it took.
8. Drive to the right, onto the snow. The four boxes at the top show what each wheel stands on. Turn with full gas: the car slides a little and goes where you steer.
9. Click **Setup** at the top right if you don't see the list at the left. Set **Grip helper** to **Off** and do the same turn again: the back of the car swings round. Then set it back to **On**.
10. Drive on to the right, onto the ice. Pick **Studded**, drive faster than 50 km/h and brake. Do it once more, but pick **Winter** just before you brake. The stop gets about twice as long.
11. Press V to see the car from behind. Hold the right mouse button to look around. Press X to get out.
12. Click the red square at the top left to stop. If Studio asks you to save, choose **Don't Save**.

## Try it again as a phone

Stay in the same window. If you closed it, do steps 1 and 2 above again first.

1. Look right above the 3D view and click the small phone at the left. Click the phone's name beside it, scroll down to **Entry level** and pick **Samsung Galaxy A06**.
2. Click the blue triangle to play. The mouse is your finger now, and you have only one. So you can steer or give gas, but not both at once.
3. Drag on the sky, a little to the right, until you see the orange car. Then drag the round stick at the bottom left upwards, and hold it there until you stand at the car. Tap **Drive**.
4. Hold **GAS**. The higher up you press, the more gas you give. Steer with the two arrows.
5. Hold **BRAKE** until the car stands. Keep holding it, and the car backs up.
6. Drive on the snow and the ice with full gas. All the help is on here, so the car should not spin round.
7. Tap **Setup** and pick **Studded**. The list closes by itself. Try **HANDBRAKE**, **View** and **Get out** too.
8. Click the red square to stop. Then click the small laptop beside the phone's name to get your normal screen back.
9. If Studio asks you to save, choose **Don't Save**. Nothing gets lost, because the test is in Git.

If both work and the driving feels good to you, merge this pull request. If something feels wrong, write what, and don't merge yet.

## Still needs a real phone

The simulator shows a phone's screen size and takes touches. It can't show these:

- Two thumbs at once: steering with one while the other is on the gas.
- Whether your thumbs find the arrows and the pedals while you look at the road.
- Frame rate, heat and memory on a cheap phone.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
