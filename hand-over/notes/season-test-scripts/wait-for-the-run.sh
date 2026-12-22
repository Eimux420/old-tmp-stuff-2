# Run it in the background right after you pressed "Start season test". It waits
# for the end (about 6.5 minutes) and prints all lines, also red errors.
# Give it the log of your own window when more than one Studio is open.
LOG="${1:-$(ls -t "$LOCALAPPDATA/Roblox/logs/"*Studio*_last.log | head -1)}"
FROM=$(date -u +%Y-%m-%dT%H:%M:%S)
new() { awk -v f="$FROM" 'substr($0,1,19) > f'; }
for _ in $(seq 1 120); do
	[ "$(grep -a "\[Season test\] line 5 is" "$LOG" | new | wc -l)" -gt 0 ] && break
	sleep 5
done
grep -a "\[Season\|CreatorError" "$LOG" | new
