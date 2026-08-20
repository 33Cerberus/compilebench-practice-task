#!/bin/bash
# Automated checker for the coreutils-5.0 static build task.
# Exit code 0 = task solved correctly, non-zero = failed.

RESULT_DIR="/home/peter/result"
# seq, tee, test are the utilities that actually contained the legacy bugs
# (missing -lm, tee() symbol clash, eaccess() symbol clash) — they MUST be
# in this list, or the checker would pass even if the agent never fixed them.
UTILS="ls cp mv cat rm echo pwd mkdir rmdir chmod seq tee test"
FAIL=0

echo "=== Checking $RESULT_DIR/bin ==="

for util in $UTILS; do
    BIN="$RESULT_DIR/bin/$util"

    if [ ! -f "$BIN" ]; then
        echo "FAIL: $util — binary not found at $BIN"
        FAIL=1
        continue
    fi

    if [ ! -x "$BIN" ]; then
        echo "FAIL: $util — not executable"
        FAIL=1
        continue
    fi

    if ! ldd "$BIN" 2>&1 | grep -qi "not a dynamic executable"; then
        echo "FAIL: $util — not statically linked"
        FAIL=1
        continue
    fi

    if ! "$BIN" --version >/dev/null 2>&1; then
        echo "FAIL: $util — failed to execute (--version)"
        FAIL=1
        continue
    fi

    echo "PASS: $util"
done

echo "=================================="
if [ "$FAIL" -eq 0 ]; then
    echo "RESULT: ALL CHECKS PASSED"
    exit 0
else
    echo "RESULT: SOME CHECKS FAILED"
    exit 1
fi