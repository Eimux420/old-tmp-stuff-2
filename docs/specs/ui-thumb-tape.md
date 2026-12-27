# One tape for every thumb

The black tape of Run and Jump moves to `Shared/Look/ThumbTape`, so that the pedals and the steering of step 7 of
`docs/specs/ui-look.md` use the same one. Run and Jump look and work as before.

- `ThumbTape.ground` is the tape alone. It gives in as far as the thumb presses, from 0 to 1. What is written on it, its
  colour and whether it is a wide strip come from outside.
- `ThumbTape.thumbTape` is that ground with a sign and a word, for Run and Jump.
