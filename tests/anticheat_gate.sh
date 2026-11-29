#!/bin/sh
set -eu

cd "$(dirname "$0")/.."
BIN="${1:-./bin/omega-lockstep-macos}"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "=== 1. Built-in anti-cheat red-team selftest ==="
"$BIN" selftest

echo "=== 2. Live 60-tick client proof generation & server verification ==="
"$BIN" prove 20261129 60 "$TMP_DIR/match.ols1"
"$BIN" verify "$TMP_DIR/match.ols1"

echo "=== 3. Negative control: 1-bit forgery on OLS1 proof file ==="
cp "$TMP_DIR/match.ols1" "$TMP_DIR/forged.ols1"
python3 -c '
p = "'"$TMP_DIR"'/forged.ols1"
b = bytearray(open(p, "rb").read())
b[42] ^= 0x01
open(p, "wb").write(b)
'
set +e
"$BIN" verify "$TMP_DIR/forged.ols1"
rc=$?
set -e
[ "$rc" -eq 2 ] || { echo "FAIL: expected exit 2 (CHEAT_DETECTED), got $rc" >&2; exit 1; }
echo "NEGATIVE_CONTROL_PASS: forged proof rejected with exit=2"

echo "=== 4. 60-tick (1 second of 60 FPS gameplay) server verification latency benchmark ==="
"$BIN" bench

echo "ALL_ANTICHEAT_GATES_PASS"
