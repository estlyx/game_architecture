#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
pack_root="$PWD"
verify_dir=$(mktemp -d "${TMPDIR:-/tmp}/coin-pack-check.XXXXXX")
trap 'rm -rf "$verify_dir"' EXIT
cp -R student "$verify_dir/student"
cd "$verify_dir/student"
bash build.sh 00 > baseline.txt
bash build.sh 01 > checkpoint.txt
bash build.sh demo > before.txt
if ! grep -q 'free slot was not reused' before.txt; then
  echo 'FAIL: initial demo must expose the no-reuse policy'; exit 1
fi
if bash build.sh check > negative.txt 2>&1; then
  echo 'FAIL: initial implementation unexpectedly passed final checks'; exit 1
fi
if ! grep -q 'FAIL: reuse reconstructs a new coin' negative.txt; then
  cat negative.txt; echo 'FAIL: unexpected initial failure'; exit 1
fi
echo 'PASS: initial policy rejected by final checks'
cp "$pack_root/teacher/solutions/02_reuse/coin_pool.hpp" src/coin_pool.hpp
bash build.sh demo > after.txt
if ! grep -q 'create coin 99 -> slot 1, value=5' after.txt; then
  cat after.txt; echo 'FAIL: corrected policy did not reuse the slot'; exit 1
fi
bash build.sh check
bash build.sh sanitize
echo 'PACK VERIFIED: initial failure and corrected behaviour confirmed'
