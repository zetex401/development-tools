#!/usr/bin/env bash
set -eu
src=$(cd -- "$(dirname -- "$0")" && pwd)
logs=$(mktemp -d ./attempts.XXXXXX)
n=1
while bash "$src/random.sh" >"$logs/out.txt" 2>"$logs/err.txt"; do
    ((n+=1))
done
echo "Попыток до ошибки: $n"
echo "stdout: $(cat "$logs/out.txt")"
echo "stderr: $(cat "$logs/err.txt")"
echo "Журнал: $logs"
