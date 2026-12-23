# Black tape for every thumb

The black tape of Run and Jump moves to `Shared/Look/ThumbTape`, so that the pedals and the steering of step 7 of
`docs/specs/ui-look.md` use the same one. Run and Jump look and work as before.

- `Words` can be left out, such as on the steering arrows. The sign is larger then.
- `Pressed` says how far it is pressed, from 0 to 1, for a pedal. The tape gets darker and smaller by as much.
  `IsPressed` stays for a button.
- For left and right there are the signs `Left` and `Right`, which are the same arrow, mirrored.
