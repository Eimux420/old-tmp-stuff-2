#!/usr/bin/env bash
# merge_one.sh <number> <full sha of the branch>: merges one pull request and waits for its run on main
n="$1"; sha="$2"
cd "${COLD_START:?set COLD_START to the cold-start folder}" || exit 1
now=$(gh pr view "$n" --json headRefOid,state,mergeStateStatus --jq '"\(.headRefOid) \(.state) \(.mergeStateStatus)"')
echo "before: $n $now"
case "$now" in "$sha OPEN "*) ;; *) echo "STOP: not the tested commit or not open"; exit 2;; esac
if ! gh pr merge "$n" --merge --match-head-commit "$sha"; then
  if [ "$(gh pr view "$n" --json state --jq .state)" != "MERGED" ]; then echo "STOP: merge failed"; exit 3; fi
fi
merge=$(gh pr view "$n" --json state,mergeCommit --jq '"\(.state) \(.mergeCommit.oid)"'); echo "after: $n $merge"
oid="${merge#* }"
run=""
for i in $(seq 1 30); do
  run=$(gh run list --branch main --limit 5 --json databaseId,headSha --jq ".[] | select(.headSha==\"$oid\") | .databaseId" | head -1)
  [ -n "$run" ] && break
  sleep 2
done
[ -z "$run" ] && { echo "STOP: no run found for $oid"; exit 4; }
echo "run $run"
for i in $(seq 1 90); do
  s=$(gh run view "$run" --json status,conclusion,jobs --jq '"\(.status) \(.conclusion): " + ([.jobs[] | "\(.name)=\(.conclusion)"] | join(", "))' 2>/dev/null)
  case "$s" in completed*) break;; esac
  sleep 4
done
echo "$s"
case "$s" in "completed success"*) echo PUBLISHED;; *) echo "STOP: the run is not green"; exit 5;; esac
date +%H:%M:%S
