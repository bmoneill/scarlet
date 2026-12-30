#!/bin/sh
# Boot bzImage and initrd.img in QEMU, use the shell on the serial console and
# check that leaving it powers the machine off.
# usage: test/boot.sh [timeout in seconds]

log=$(mktemp)
trap 'rm -f "$log"' EXIT

fail() {
	echo "FAIL: $1"
	exit 1
}

# QEMU exits with 0 on SIGTERM, so use SIGKILL to make a timeout an error.
# The quotes keep the echoed command from matching. Repeat it until the shell is up.
{
	until grep -q shell-ok "$log"; do
		echo "echo shell-'ok'"
		sleep 1
	done
	echo exit
} | timeout -s KILL "${1:-120}" qemu-system-x86_64 -kernel bzImage \
	-initrd initrd.img -append "console=ttyS0 panic=-1" -no-reboot \
	-display none -serial stdio >"$log"
status=$?

cat "$log"
echo
grep -q "Kernel panic" "$log" && fail "kernel panic"
grep -q shell-ok "$log" || fail "no shell"
[ $status -eq 0 ] || fail "QEMU timed out or failed (status $status)"
grep -q "reboot: Power down" "$log" || fail "no clean power off"
echo PASS
