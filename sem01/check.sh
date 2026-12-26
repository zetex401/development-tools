#!/usr/bin/env bash
set -eu

if (( $# != 1 )); then
    echo "Использование: $0 ПУТЬ" >&2
    exit 2
fi

if [ -f "$1" ]; then
    echo "Файл найден: $1"
else
    echo "Обычный файл не найден: $1"
    exit 1
fi
