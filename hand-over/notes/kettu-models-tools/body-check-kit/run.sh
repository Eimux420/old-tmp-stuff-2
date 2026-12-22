#!/usr/bin/env bash
# Runs the checks that need no Blender, four at a time, and keeps what each one says in logs/.
# bash run.sh [names, such as tools/c5 h5/t3]       AT_ONCE=8 in front runs eight at a time
kit="$(cd "$(dirname "${BASH_SOURCE[0]}")" && { pwd -W 2>/dev/null || pwd; })"
export kit PYTHONUTF8=1 PYTHONDONTWRITEBYTECODE=1 PYTHONHASHSEED=0 PYTHONWARNINGS=ignore
[ -f "$kit/kettu_shell.npz" ] || { echo "First: bash prepare.sh \"<folder of the repo>\""; exit 1; }
mkdir -p "$kit/logs"

one() {
	name="$1" log="$kit/logs/$(basename "$1").log" start=$SECONDS more=()
	[ "$name" = mine/places ] && more=("$kit/mine/blocks.txt")
	[ "$name" = mine/slivers ] && more=("$kit/kettu_shell.npz")
	if python "$kit/$name.py" "${more[@]}" >"$log" 2>&1; then said="ran"; else said="STOPPED WITH AN ERROR"; fi
	echo "$name $said, $((SECONDS - start)) s"
}
export -f one

# The slow ones first
[ $# -gt 0 ] || set -- h5/t3 h5/t2c h5/t2b h5/t2 h5/t9 h5/t9b h5/t5 h5/t4 h5/t10 tools/c5 tools/c7 tools/thin tools/c8 \
	h5/t1 h5/t1b h5/t6 h5/t8 h5/t12 mine/slivers mine/places mine/strut
printf '%s\n' "$@" | xargs -P "${AT_ONCE:-4}" -I {} bash -c 'one {}'
echo "Compare: diff -r \"$kit/expected\" \"$kit/logs\""
