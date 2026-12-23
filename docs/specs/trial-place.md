# Trial place

Branch `trial-place`, from `main`. Order 1 of Phase 1. One branch at a time can be played in a published place
before it is merged.

## Why

Real saves, streaming and a phone show only in a published place, and Cold Start Staging gets a branch only
after its merge.

## How it works

- The trial place is the place of our third experience, where the specs run. They only save versions there and
  never publish one, so what we publish stays what players join.
- `.github/workflows/trial.yml` starts only by hand: `gh workflow run trial.yml --ref <branch>`. It asks GitHub
  first whether the specs passed for exactly this commit, and stops if not. Then it does what the publish to
  staging does.
- `lune run tools/ci/publish trial` is the new word of the publish script. It takes the `ci` ids of
  `places.json`, so there is no new setting and no new secret.
- `tools/ci/README.md`, "The trial place", has the steps.

## Chosen while the developer slept

- **It never starts by itself.** Publishing needs the developer's yes each time.
- **Only a commit with green specs goes in.** A place that doesn't start would cost the developer an evening.

## Tried, and not tried

- Tried on the PC, without a key, so nothing could go out: a wrong word stops with the list of words, `trial`
  takes the place 131975499479818, and the script stops at the missing key before it sends anything. The question
  about the specs says yes for a green commit and no for one that CI still checks.
- **Not tried: a real publish.** GitHub starts this workflow only once `main` has it, and it needs the
  developer's yes. Nobody knows yet whether the developer's account may join that place. If it may not, the
  owner opens it for themself in the Creator Dashboard, or these things are tried after the merge, as today.
