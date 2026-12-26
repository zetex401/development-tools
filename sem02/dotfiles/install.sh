#!/usr/bin/env bash
set -eu
src=$(cd -- "$(dirname -- "$0")" && pwd)
for file in .tmux.conf .bash_aliases; do
    target=$HOME/$file
    if [[ -e $target || -L $target ]]; then
        echo "Сохранён существующий $file"
    else
        ln -sT "$src/$file" "$target"
        echo "Подключён $file"
    fi
done
