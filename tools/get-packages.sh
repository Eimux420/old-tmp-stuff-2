#!/usr/bin/env bash
# Puts the packages CI installed into roblox_packages/, roblox_server_packages/
# and test_packages/roblox_packages/, for a machine where pesde can't run, such
# as Windows with Smart App Control on. CI's Checks job saves them as the
# "packages" artifact for 7 days. Run it from the repo root with gh signed in.
set -euo pipefail

repo=$(gh repo view --json nameWithOwner --jq .nameWithOwner)
branch=$(git rev-parse --abbrev-ref HEAD)

# Prints "<run id> <commit>" for the newest unexpired packages artifact made on
# branch $1, or nothing.
newest() {
	gh api "repos/$repo/actions/artifacts?name=packages&per_page=100" --jq "
		[.artifacts[] | select(.expired | not) | select(.workflow_run.head_branch == \"$1\")]
		| sort_by(.created_at) | last // empty
		| \"\(.workflow_run.id) \(.workflow_run.head_sha)\""
}

found=$(newest "$branch")
if [ -z "$found" ] && [ "$branch" != main ]; then
	found=$(newest main)
fi
if [ -z "$found" ]; then
	echo "CI has no packages from the last 7 days for $branch or main." >&2
	echo "Start a run with 'gh workflow run CI --ref main', then run this again once its Checks job is done." >&2
	exit 1
fi
read -r run commit <<<"$found"

# The packages match this checkout only if its lock files match the run's.
git cat-file -e "$commit^{commit}" 2>/dev/null || git fetch -q origin "$commit"
for lock in pesde.lock test_packages/pesde.lock; do
	if ! git show "$commit:$lock" | cmp -s - "$lock"; then
		echo "CI run $run installed from a different $lock than this checkout has." >&2
		echo "Push this branch and wait for its Checks job, or start a run with 'gh workflow run CI --ref $branch'." >&2
		exit 1
	fi
done

rm -rf roblox_packages roblox_server_packages test_packages/roblox_packages
gh run download "$run" --repo "$repo" --name packages --dir .
echo "Copied in the packages from CI run $run."
