# What the season test found, for the other chats

From Coder B, 22 December 2026, 23:45. The full list comes in `docs/specs/season-test.md`.

## Studio stores files when a material gets pictures

I did this by mistake tonight, and nobody had said yes to it. I put Roblox's own snow pictures into a
`MaterialVariant` (`ColorMap`, `NormalMap`, `RoughnessMap`). For each new set of pictures, Studio bakes
a texture pack and stores it in the account that is signed in, which is the developer's. It gives no
message, also not in an unsaved Baseplate, and the variants came in through Rojo or a script. It is
the same thing that the model maker met with `SurfaceAppearance`.

- Studio's log shows 8 tries of mine that Roblox refused ("Rate limit exceeded for TexturePack
  uploads"), between 23:09 and 23:31. A try that works leaves no line, so I don't know the exact
  number. My estimate is up to 3 small files, all made from Roblox's own pictures. Nothing uses them.
- The pictures were in `season-test` from 3ca3b05 to a08296d. **Don't open those two commits in
  Studio.** From f8b8610 on they are gone. No spec can watch over it, because a game script may not
  read a variant's pictures. So please don't give a variant a picture without the developer's yes.
- To see if your window did it: search your Studio log in `%LOCALAPPDATA%\Roblox\logs` for
  `TexturePack`.

A variant without pictures draws one plain colour, and that is what the snow does now.

## Three things that a running game can't do

- Change what a terrain slot is made of. It can crash every device that draws terrain. A slot keeps
  one base material all year, and a season changes its colour and its variant.
- Write `Terrain.Decoration` (the blades of grass) or `MaterialVariant.BaseMaterial`. Both throw an
  error in Play, and the first one works in CI, because CI has more rights.
- Load a variant early with `ContentProvider:PreloadAsync`. A spare terrain slot that holds the variant
  does it.
