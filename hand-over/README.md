# Cold Start moves to the developer's PC

You are the new main chat of Cold Start, on the developer's PC. The old chats stay on the laptop,
because the Claude app can't move a chat to another computer. This folder holds what they knew. The
code, the plan files and every branch are in this repository.

1. Do "Set up this PC" below, in order. Each step ends with a check.
2. Read [state.md](state.md): where each piece of work stands and what comes next.
3. Tell the developer in two or three short sentences that the PC is ready and what you do first.

This folder is only on the branch `move-to-pc`, which is never merged. Read it with
`git show origin/move-to-pc:hand-over/state.md`, or check the branch out in a folder of its own with
`git worktree add ../cold-start-hand-over move-to-pc`, so that `cold-start` itself stays on `main`.

If you have memory tools, the memories about Cold Start can be there on this PC too, because they belong
to the repository. Look with `memory_list`. They were written on the laptop, so their paths, and their
numbers for memory and Studio windows, are the laptop's.

## Set up this PC

Windows may ask for a yes in a window of its own while a program installs. Tell the developer before
each one, because you can't click it. The developer types every password and every sign-in code.

The app doesn't know a program that was installed after the app started, and each of your commands gets
a new shell. So until the restart in step 4, put this line in front of every PowerShell command:

```powershell
$env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User');
```

`--source winget` keeps winget away from the Microsoft Store, which asks about its terms first. If
winget still asks, show the terms to the developer and wait for a yes.

1. **Git and GitHub.** You have done this already if this file is in front of you:
   `winget install --id Git.Git -e --source winget` and
   `winget install --id GitHub.cli -e --source winget`, then
   `gh auth login --hostname github.com --git-protocol https --web --scopes workflow`, then
   `gh auth setup-git`. Without the scope `workflow`, GitHub refuses a push that changes CI.
   Check: `gh repo view Eimux420/cold-start --json isPrivate` answers `true`.
2. **The name on commits.** Read it from the repository, `git log -1 --format='%an <%ae>' origin/main`,
   and set it with `git config --global user.name` and `user.email`. The address is GitHub's own
   "noreply" one. Keep it that way, because the developer's real address is private.
   Check: `git config user.email` ends in `users.noreply.github.com`.
3. **Python**, for the scripts in this folder:
   `winget install --id Python.Python.3.12 -e --source winget`, then
   `python -m pip install numpy pillow`, which the model scripts need.
   Check: `python -c "import numpy, PIL; print('ok')"`.
4. **Rokit and the tools.** In PowerShell, as Rokit's own page says:
   `Invoke-RestMethod https://raw.githubusercontent.com/rojo-rbx/rokit/main/scripts/install.ps1 | Invoke-Expression`.
   Then in `cold-start`:
   `rokit trust rojo-rbx/rojo lune-org/lune JohnnyMorganz/StyLua Kampfkarren/selene JohnnyMorganz/luau-lsp`
   and `rokit install`. Check: `rojo --version` says 7.7.1.
   **Then ask the developer to close the Claude app completely, open it again and write "go on" here.**
   After that you have the Bash tool, and both shells know every program.
5. **Packages.** Steps 5 to 7 run in the Bash tool, because PowerShell finds no `bash` and its `curl` is
   another command. `bash tools/get-packages.sh` in `cold-start`. It needs only `gh`, and it works for
   7 days after the last run of CI. Check: `roblox_packages`, `roblox_server_packages` and
   `test_packages/roblox_packages` are there. Every new worktree needs it once.
   `pesde` itself is only needed to change a package. On the laptop Windows Smart App Control blocks
   it, and the developer chose to keep Smart App Control on. Leave that setting as you find it here.
6. **Roblox's types**, once for each checkout: the `curl` line in `CLAUDE.md`, under "Commands".
7. **The five checks** from `CLAUDE.md`, each as its own command. Check: all five pass on `main`.
8. **The Rojo plugin.** With Studio closed: `rojo plugin install`.
   Check: Studio's Plugins tab shows Rojo 7.7.1.
9. **Studio and Claude.** The developer opens Studio, signs in and opens a new Baseplate. Then they
   click **Assistant**, **...**, **Manage MCP Servers**, and turn on **Enable Studio as MCP server**.
   Under **Quick connect** they turn on Claude, then they close the Claude app and open it again.
   Check: the tool `list_roblox_studios` names the window. If the tool is missing, this entry belongs
   under `mcpServers` in the app's `claude_desktop_config.json` (Settings, Developer, Edit Config):
   `"Roblox_Studio": { "command": "cmd.exe", "args": ["/c", "%LOCALAPPDATA%\\Roblox\\mcp.bat"] }`.
   The first time a chat uses Studio, Studio or the app asks for permission. That is the developer's
   click.
10. **Skills.** The work needs `roblox-dev`, `mattpocock-skills` and `pages`. The repository's
    `.claude/settings.json` turns them on and doesn't download them. Look at your list of skills. What
    is missing, the developer adds in the app with **+**, **Add plugins**. The marketplace of
    `roblox-dev` and `pages` is `Crusherfire-Media/roblox-skills` on GitHub, at `v0.1.7`.
    Check: `roblox-dev:luau-strict-typing`, `mattpocock-skills:tdd` and `pages:html-kit` are in the list.
11. **Blender 5.2**, for the model maker:
    `winget install --id BlenderFoundation.Blender -e --version 5.2.3 --source winget`.
    The build scripts were written with 5.2. Winget's newest is 5.3, which nobody has tried them with.
12. **Measure the PC:** memory, processor and graphics card. Then tell the developer how many Studio
    windows fit. One takes 4 to 6 GB, and one in Play takes most of a small graphics chip. The laptop
    (31.4 GB, no graphics card of its own) could hold two coder windows and the developer's, with one
    of them in Play. A test with two players needs about 8 GB more.

The number of chats depends on the Claude limit, which belongs to the account and is shared by the
laptop and the PC. On the laptop, three coders, the model maker and the main chat at the highest effort
used up a five-hour limit in 1.5 to 3 hours. So more chats at once only make it run out sooner. Look at
the limit before you start chats, and tell the developer when the work will stop and go on.

## What the main chat does

The developer is the boss and the tester. You lead the rest:

- **Start the other chats**, one piece of work each, with `start_session`. Give it `cwd` with the full
  path of `cold-start` and `use_worktree: true`, because your own folder is no Git repository. Before the
  first one, ask the developer to open `cold-start` once in the app (new chat, **Open folder**), so that
  the app knows it, and look that the new chat has really started. The way that worked on the laptop is
  the second choice: the chat starts in the project folder, like you, and its first message tells it to
  make its own worktree beside `cold-start`, for example
  `git -C cold-start worktree add ../cold-start-models kettu-body`, and to work only in there, after
  reading the `CLAUDE.md` in it. Each has its own worktree and branch,
  its own Studio window with a new empty Baseplate, and its own Rojo port: Coder A 34874, Coder B 34875,
  Coder C 34876, your joined copy 34877. Section 4 of `docs/game-design/05_ai_team_workflow.md` has the
  other rules. The ports in it are older.
- **Check a finished pull request** before the developer hears about it. Read it, join all open
  branches in a throwaway clone, run the five checks, and play the joined game in Studio, with mouse
  and with touch. Playing the branches together found faults that no single branch showed.
- **Merge** after the developer's yes, one at a time. From this folder, in the Bash tool:
  `COLD_START="<full path of cold-start>" bash tools/merge_one.sh <number> <full sha>`.
  It merges the commit you tested and waits until Roblox has the new version. Start the next one after it
  prints PUBLISHED, because runs on `main` cancel each other. The developer's window of Cold Start
  Staging has to be closed while a merge publishes.
- **Report** what is new, what was not tried, and what the developer can click.

## The developer's rules

These are the developer's own words or decisions. A yes counts for the one thing it was given for.

- Every chat and every helper uses Opus 5.6 (`claude-opus-5-6`).
- Code first. Show each playable step early, with a picture and one or two short sentences.
- Never open an old place file (`.rbxl`) or one of the developer's other games. A coder works in a new
  empty Baseplate. A test for the developer runs in their own window, Cold Start Staging. Nobody saves
  or publishes from Studio.
- Each merge needs a yes in chat for that pull request. So does closing the developer's Studio window.
- Chats may clear pop ups in Studio with computer use. Saving, publishing, buying, signing in and
  giving permissions stay with the developer.
- The model maker uploads nothing to Roblox before a yes.
- The Roblox key for CI is a secret at GitHub and works from any computer. No chat sees it, types it or
  asks for it.
- Nothing personal goes to outside services: no name, address, account number or project details.
- There is no cheap Android phone to test on yet. A simulated phone in Studio doesn't measure speed or
  memory.

## How to write to the developer

Simple English and short sentences, because English is not their first language and they are new to
Roblox development. Say what to click or type, one step at a time, and ask one question at a time. Use
words like "and", "so" and "because" where a dash would go. When they say that a step is done, look at
it yourself before you go on, and say it kindly if it isn't. They type fast with typos, so read for the
meaning. They test by playing, so show pictures and things to play, not code.

## What the notes hold

| To know | Read in `notes/` |
| --- | --- |
| Playing the driving test by script, with keys and touch | `chassis-test-findings.md`, `chassis-test-studio-scripts/` |
| Playing the bolt test, also with two players | `bolt-test-findings.md`, `bolt-test-studio-scripts/` |
| The cold engine test | `cold-start-test-findings.md` |
| Who works out the car's movement, and cheating | `authority-test-findings.md`, `authority-test-studio-scripts/` |
| Saving, and what ProfileStore writes in Studio | `save-test-findings.md`, `docs/specs/profilestore.md` |
| Winter and summer on one map | `season-test-findings.md`, `season-test-scripts/`, `joining-12-and-19.md` |
| Putting the real car models into the bolt test | `real-parts-in-the-bolt-test.md`, `kettu-models-handover.md` |
| Making, checking and uploading models | `kettu-models-handover.md`, `kettu-models-checkpoint.md`, `kettu-models-next.md`, `kettu-models-tools/` |
| How the developer tries a branch | `how-the-developer-tries-a-test.md` |
| Lines in the specs that are out of date | `spec-lines-after-the-docs.md`, `after-the-five-merges.md` |

Scripts that name `PROJECT_FOLDER` or `LAPTOP_SCRATCH` held a path of the laptop. Put your own there.
`tools/` has the main chat's scripts, `phase-1/` the finished plan for Phase 1, `pages/` the page the
developer reads it on, and `research/` the research on the two car games that the plan grew from.

## Things that cost time

- A part from an `.rbxm` file that arrives while Rojo is connected comes in empty. Disconnect, pull,
  connect again.
- `rojo serve` can crash when a branch switch takes whole folders away under it, and the window then holds
  half of each branch. Stop it, switch, start it again and connect again.
- Shadows show from graphics level 12 up, about half a minute after Play starts. On the stand-in Kettu
  only the parts named in `SHADOW_PARTS` (`buildStandInKettu.luau`) throw one, and a spec counts them.
- A phone test in Studio can leave the picture quality on Manual, for every window of that PC. The
  developer then sees no shadows. End a phone test with `StopSimulationAsync()`. The cure, in Edit:
  `game:GetService("StudioDeviceSimulatorService"):SetSimulatorControlAsync("Performance", "graphics-mode", "Selected device")`.
- The game's own Esc menu is missing in the pictures of Studio's MCP. `tools/shot_window.ps1` takes the
  whole window.
- After the specs ran in Edit, delete the empty folder `Workspace.CarParts`.
- A message to a chat that is busy waits until its turn ends. `stop_session` right after it lets it
  through, but the chat sees that stop as the developer's own, so it pauses and asks for their word.
  Write in the message that you are the one who stops its turn, and stop no chat in the middle of a push.
- When a `MaterialVariant` or a `SurfaceAppearance` gets pictures in Studio, also through Rojo or a script,
  Studio stores a small texture pack in the developer's Roblox account and says nothing. That is an
  upload, so ask first.
