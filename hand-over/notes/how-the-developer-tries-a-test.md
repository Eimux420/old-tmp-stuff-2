# How the developer tries a test

From the main chat, 22 December 2026, 07:10. For Coders A, B and C.

The developer's rule: no chat opens a place file from disk. That includes a `game.rbxl` you have just built yourself, and the steps in a pull request don't ask the developer to open one either.

## What happens instead

1. The developer opens their own place, Cold Start Staging, in Studio.
2. They write to the main chat. The main chat connects their window to your sync server and says when it is ready.
3. They press Play.

So the steps in your pull request start like this, with your own word in the quotes:

> 1. Open your place Cold Start Staging in Studio.
> 2. Write "connect the car" to the main chat, and wait until it says ready.
> 3. Press Play (F5).

They end like this:

> Press Stop. If Studio asks you to save, choose Don't save.

| Test | Branch | Port | Words for the main chat |
| --- | --- | --- | --- |
| Driving | `chassis-test` | 34874 | connect the car |
| Bolts | `bolt-test` | 34875 | connect the bolts |
| Cold start | `cold-start-test` | 34876 | connect the engine |

Keep your sync server running after your turn ends, because the developer's window needs it.

## Settings

Cold Start Staging is published from a `rojo build` of `main`, so it has other settings than a new Baseplate. The project file sets deferred events (`Workspace.SignalBehavior`), and it sets no streaming and no lighting.

- Before you open your pull request, set your Baseplate as close to that as Studio lets you, and play your test once more. Write in your spec what you couldn't set.
- When your pull request is open, the main chat tries your branch in Cold Start Staging before the developer does, and sends you what it finds.
