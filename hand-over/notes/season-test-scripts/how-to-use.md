# Scripts that play the season test

`../season-test-findings.md`, section "How to play the test by script", says when to use which.

| File | Where it runs |
|---|---|
| `1-set-the-window.luau` | Edit, once in each new window |
| `2-walk-to-the-board.luau` | Server, in Play |
| `3-look-at-the-board.luau` | Client, right after it |
| `4-read-the-light.luau` | Client, before the lake and after it |
| `5-held-car-client.luau`, then `5-held-car-server.luau` | Client, then server, at the lake |
| `wait-for-the-run.sh` | Git Bash, in the background, while the whole test runs |
| `map-plan/draw.luau`, `rides.luau`, `shore.luau` | `lune run <file> .` from the folder of the repository |
| `map-plan/draw.py` | `python draw.py <folder with the two .bin files>`. It needs numpy and Pillow |
| `read-a-crash-dump.py` | `python read-a-crash-dump.py <file.dmp>` |
| `crash-by-slot-material.luau` | Edit, only in an empty window of your own. **It crashes Studio** |
