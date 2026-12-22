#!/usr/bin/env bash
# Makes the kit ready. It copies the models, the plan and the car's code out of the repo, and writes the body
# and the finished parts as files that the checks can read. Run it again after each change of the body.
# bash prepare.sh "<folder of the repo>"
set -e
kit="$(cd "$(dirname "${BASH_SOURCE[0]}")" && { pwd -W 2>/dev/null || pwd; })"
repo="${1:?say in which folder the repo is}"
scripts="$kit/frozen/assets/models/scripts"
[ -f "$repo/assets/models/scripts/part_shell.py" ] || { echo "No part_shell.py in $repo. Is it on the branch kettu-body?"; exit 1; }

rm -rf "${kit:?}/frozen" "$kit/plan" "$kit/code"
mkdir -p "$kit/frozen/assets" "$kit/code"
cp -r "$repo/assets/models" "$kit/frozen/assets/models"
cp -r "$repo/docs/game-design" "$kit/plan"
for name in Chassis DrivingCamera Parts VehicleCatalog VehicleSharedService WheelRig _WorkCamera buildStandInKettu; do
	find "$repo/places/main/src" -name "$name.luau" -exec cp {} "$kit/code/" \;
done

# Blender talks a lot, so its words go into a file. It is shown only when something went wrong.
blender() {
	bash "$scripts/blender.sh" -b --factory-startup "$@" >"$kit/prepare.log" 2>&1 || { cat "$kit/prepare.log"; exit 1; }
	grep "bytes\|closed blocks" "$kit/prepare.log" || true
}
blender -P "$kit/make_file.py" -- "$scripts" "$kit"
blender -P "$kit/parts_file.py"
echo "Ready. Now: bash run.sh"
