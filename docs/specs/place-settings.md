# Place settings

Branch `place-settings`. Three settings in `places/main/default.project.json`. The three Phase 0
tests were made in new Baseplates, and Studio gives a new Baseplate some settings that a place built
by Rojo doesn't get. No script and no sync can change these three in an open place, so they have to
come with the file that CI publishes.

## What changes

| Setting | From now on | Until now | What a player notices |
|---|---|---|---|
| `Workspace.PlayerScriptsUseInputActionSystem` | Enabled | Not in the file, and Cold Start Staging ran Roblox's older walking scripts | With a gamepad, the left stick steers the car. The older scripts keep the stick and the A button for themselves, so our controls never hear them. Keys and touch feel the same |
| `TextChatService.ChatVersion` | TextChatService | Not in the file, and Cold Start Staging ran the older chat in Studio | In Studio, the chat window of new games. On Roblox most likely nothing, see "The older chat" |
| `MaterialService.Use2022Materials` | On | Not in the file, which means off | Snow, ice, asphalt, metal and wood look as they do in the pictures of the three tests. Off gives the textures from before 2022 |

`StreamingEnabled` and the lighting stay as they are. They belong to Phase 1.

## Why each one

**The walking scripts.** All our controls use Roblox's Input Action System. The older scripts take
their keys in another way that always comes first, so no priority of ours helps. The week 2
`authority-test` needs the newer ones too: Roblox's page on
[Server Authority](https://create.roblox.com/docs/projects/server-authority) asks for them.

**The older chat.** Roblox's [chat rules](https://create.roblox.com/docs/chat/guidelines) want all
chat between players to go through TextChatService, and a game that gets round it can be taken down.
In May 2025 Roblox's staff wrote in the
[developer forum](https://devforum.roblox.com/t/yellow-warning-triangle-next-to-chat-item-in-roblox-studio/3666905/3)
that they move games with the older chat over by themselves. Such a game runs the new chat, and the
setting still shows the old one. So players on Roblox most likely have the new chat already. I found
no page that says so for every place. In Studio the older one did run in Cold Start Staging. Our
three tests close the chat window while you drive or work, and that was made with the new chat.

**The materials.** The real snow and ice will be looks of our own (file 04, section 5.8). Roblox's
page on
[MaterialService](https://create.roblox.com/docs/reference/engine/classes/MaterialService) says that
those cost extra speed together with the terrain textures from before 2022.

## How I checked it

- A place built from `main` has none of the three in its file. Built from this branch, it has all
  three.
- The publish step reads the built file and writes it again without the specs. All three are still
  in it after that.
- The Baseplates of all three coders have the same three values. I read them in Studio's recovery
  files.
- Rojo connects a window to this branch without a warning. When a window has another chat setting
  than the file, Rojo leaves it as it is and syncs everything else.

## Not checked

- Cold Start Staging with these settings. It has them only after the merge has published the place.
  A window that was open before keeps the old ones, until you close it and open the place again.
- A real gamepad in the hand.

To see it there, press Play and open StarterPlayer in the Explorer. `PlayerModule` is in it only
with the newer walking scripts.
