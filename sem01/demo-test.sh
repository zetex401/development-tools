#!/usr/bin/env bash
# Повторяемый пример сбоя. Файл счётчика хранится в каталоге эксперимента.
set -eu
counter=$1
n=0
if [[ -f $counter ]]; then
    read -r n < "$counter"
fi
((n += 1))
echo "$n" > "$counter"
if (( n == 3 )); then
    echo "Тестовый сбой на третьем запуске" >&2
    exit 7
fi
echo "Успешный запуск $n"
