# The starter job

Earn your first 80 D: six letters from the board beside Mirja's door for six mailboxes in the village, on foot or by
van.

## What the player gets

- **At the board:** "Take 6 letters, 80 D".
- **A mark** with an envelope stands over each mailbox that still waits. It shows from anywhere in the village and
  through houses, and only you see your marks. One that is behind you waits at the edge you have to turn to.
  It goes away only while you can really post there. Beside a mailbox in the van it says "Get out to post it".
- **At a mailbox:** "Post letter", with how many are left. It works with something in your hands, but not from a seat.
- **Whoever takes the letters** reads "You have 6 letters. Follow the yellow marks." for six seconds. The board looks as it
  did before, and the marks can stand at the edge of the screen.
- **The last letter** pays 80 D. Whoever is done before 90 seconds sees "All posted. Pay in 20 s" there first.
- **The next morning** at 07:00 the board has new letters. Until then it says "No more letters today. New ones come at
  07:00". On another server, whose clock shows something else, it names that server's hour.

## What other systems call

On the server:

```luau
JobServerService:HasDone(player, "starter") -- whether they were ever paid for it. False while their save isn't open
JobServerService:GetLetters(player) -- the houses that still wait, or nil when none does
JobServerService.Paid:Connect(function(player, jobId, pay) end)
```

`halvors-notes` can hang note 11 on `Paid`.

The rules are in `JobSystem/SystemPackage/LettersRules`, and the pay and the 90 seconds in `Shared/Data/Jobs`. The
letters a player still has are only in the server's memory. The player's save has the drawer `jobs`: by the job's id, how
often it was paid (`n`), when the board has it again (`back`), and when pay is due (`due`), both in Unix time. A job
that a server doesn't know stays in the save as it is.

## What the server checks

A device only says "I post the letter for house 4". The server looks whether this player has that letter, is on their
feet and at most 11 studs from that mailbox. It alone counts the time and pays.

## Chosen while the developer slept

- **Who is faster than 90 seconds waits for the pay.** File 03 says that a job done sooner pays nothing. The village is
  small: a round is about 860 studs, 50 seconds for a runner who knows the way. So the pay comes when the 90 seconds are
  over. A small sign at the top counts down, and you can walk on meanwhile. Leaving the game doesn't lose it.
- **"Once every day in the game" means until the next 07:00**, as for deliveries. The save keeps it in real time too, so
  going to another server brings no new letters (once `live-save` keeps the saves).
- **Leaving the game puts letters you didn't post back on the board.** You can take all six again.
- **Each player has their own six letters.** Doing them together, with pay for both, comes with the second player's
  pieces.
- **A crew's shares are rounded down to whole dalers**, in `Shared/Data/Jobs`.
- **The goal line stays free for Halvor's notes.** The marks and the button already say what is left.

## How it was tested

Specs for the rules, the save, the pay and the marks. Played in Studio, with keys: the whole round on foot, the first
letter posted with E and the others by the same request from a script that walked the character. It took 90 seconds at
walking speed without stopping, and warmth fell from 55% to 43%. From the van: starting it, driving on with letters,
getting out and posting. On the screen of an iPhone 13: a tap on "Post letter", the refusal at the board, the first cold
warning and the countdown.

Not tried: a whole round by van, a real phone, two players, and another server.

## Not in this piece

- The firewood bundle, the second kind of starter job. Phase 2 has it.
- The daily favour of 100 D.
- A bag or letters that you see in the player's hands.
