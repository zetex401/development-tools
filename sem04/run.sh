#!/usr/bin/env bash
# Быстрая проверка исправленных программ без нагрузочных тестов и сетевых служб.
set -euo pipefail
cd -- "$(dirname -- "$0")"
work=$(mktemp -d /tmp/sem04-check.XXXXXXXX)
trap 'rm -f -- "$work/id" "$work/text" "$work/fast" "$work/slow"; rmdir -- "$work"' EXIT
python3 merge_sort.py
gcc -Wall -Wextra -g corruption.c -o "$work/id"
"$work/id"
gcc -Wall -Wextra -g -fsanitize=address uaf.c -o "$work/text"
"$work/text"
gcc -g -O2 slow.c -lm -o "$work/slow"
gcc -g -O2 -DREUSE slow.c -lm -o "$work/fast"
original=$("$work/slow")
optimized=$("$work/fast")
[[ $original == "$optimized" ]]
echo "Both versions: $original"
