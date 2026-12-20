#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
mode="${1:-demo}"
mkdir -p build
flags=(-std=c++17 -Wall -Wextra -Wpedantic -Werror -g -O0)
case "$mode" in
  demo) source=src/main.cpp; include=src ;;
  check) source=tests/checks.cpp; include=src ;;
  sanitize) source=tests/checks.cpp; include=src; flags+=(-fsanitize=address,undefined -fno-omit-frame-pointer) ;;
  *) echo 'Usage: bash build.sh [demo|check|sanitize]'; exit 2 ;;
esac
clang++ "${flags[@]}" -I "$include" "$source" -o "build/$mode"
"./build/$mode"
