#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")"
b=$(mktemp -d); trap 'rm -rf "$b"' EXIT
c=${CXX:-c++}
"$c" -std=c++17 -Wall -Wextra -pedantic -Istarter tests.cpp -o "$b/tests"
"$b/tests"
for d in starter checkpoints/*; do
 "$c" -std=c++17 -Wall -Wextra -pedantic "$d/main.cpp" -o "$b/lab"
 for mode in fps clock fall loop load; do "$b/lab" "$mode" > /dev/null; done
 echo "PASS $d"
done
