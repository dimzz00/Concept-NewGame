#!/usr/bin/env bash
# Perintah test kanonik GATEBREAKER.
# - menjalankan pass import (mendaftarkan class_name walau tanpa .godot/ — fresh checkout/CI)
# - menjalankan suite headless dengan TIMEOUT (tidak boleh menggantung)
# - GAGAL bila ada SCRIPT ERROR, timeout, atau ada test yang gagal
set -uo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
SUITE_TIMEOUT="${SUITE_TIMEOUT:-120}"

timeout "$SUITE_TIMEOUT" "$GODOT" --headless --import >/dev/null 2>&1 || true

out=$(timeout "$SUITE_TIMEOUT" "$GODOT" --headless --script res://tests/run_tests.gd 2>&1)
rc=$?
printf '%s\n' "$out"

if [ "$rc" = "124" ]; then
	echo "FAIL: suite melewati batas waktu ${SUITE_TIMEOUT}s (menggantung?)"
	exit 1
fi
if printf '%s' "$out" | grep -q "SCRIPT ERROR"; then
	echo "FAIL: terdeteksi SCRIPT ERROR saat menjalankan test"
	exit 1
fi
if ! printf '%s' "$out" | grep -q "failed=0"; then
	echo "FAIL: ada test yang gagal"
	exit 1
fi
exit 0
