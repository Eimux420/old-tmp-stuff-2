#!/usr/bin/env bash
# Runs Blender, but only one at a time: a second call waits until the first one has finished.
# Use it like Blender itself: bash blender.sh -b --factory-startup -P script.py -- arguments
turn="${TMPDIR:-/tmp}/cold-start-blender-turn"
[ -d "$turn" ] && echo "Another Blender is running. Waiting for its turn." >&2
until mkdir "$turn" 2>/dev/null; do
	# A turn older than 5 minutes belongs to a call that was stopped.
	if [ -n "$(find "$turn" -maxdepth 0 -mmin +5 2>/dev/null)" ]; then rmdir "$turn" 2>/dev/null; fi
	sleep 0.5
done
# Some runs take longer than that, so this one keeps its turn fresh for as long as it lives.
while sleep 60 && kill -0 $$; do touch -c "$turn"; done >/dev/null 2>&1 &
fresh=$!
trap 'kill $fresh 2>/dev/null; rmdir "$turn" 2>/dev/null' EXIT
# Without the exit code a script that stops with an error would look like a good run.
"${BLENDER:-/c/Program Files/Blender Foundation/Blender 5.2/blender.exe}" --python-exit-code 1 "$@"
