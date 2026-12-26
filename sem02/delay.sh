#!/usr/bin/env bash
set -eu
src=$(cd -- "$(dirname -- "$0")" && pwd)
# shellcheck source=wait.sh
source "$src/wait.sh"
cd "$src"
sleep 60 &
child=$!
echo "sleep 60, PID $child"
SECONDS=0
bash -c 'source ./wait.sh; pidwait "$1"; echo "pidwait завершён"' bash "$child" &
observer=$!
wait "$child"
echo "wait завершён через $SECONDS с. Список файлов:"
ls -1 -- *.sh
wait "$observer"
