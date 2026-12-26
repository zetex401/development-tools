#!/usr/bin/env bash
# Каждая попытка перезаписывает журнал. При сбое остаётся вывод этой попытки.
set -euo pipefail
if (( $# == 0 )); then
    echo "Использование: $0 команда [аргументы...]" >&2
    exit 2
fi

log=$(mktemp "test_runs_$(date +%s)_XXXXXX")
echo "Журнал: $log"

# Режим нагрузки из лекции включается вручную, если установлен stress.
if [[ ${STRESS:-0} == 1 ]]; then
    command -v stress >/dev/null || { echo 'Нет утилиты stress' >&2; exit 2; }
    stress --cpu 1 --timeout 30s >/dev/null 2>&1 &
    pid=$!
    trap 'kill "$pid" 2>/dev/null || true; wait "$pid" || true' EXIT
fi

run=1
while true; do
    if "$@" >"$log" 2>&1; then
        echo "Попытка $run: успех"
        ((run += 1))
    else
        status=$?
        echo "Попытка $run: ошибка (код $status)"
        tail -n 20 "$log"
        exit "$status"
    fi
done
