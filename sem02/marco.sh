#!/usr/bin/env bash
marco() { saved_dir=$PWD; }
polo() {
    if [[ -z ${saved_dir:-} ]]; then
        echo 'Сначала выполните marco' >&2
        return 1
    fi
    cd -- "$saved_dir" || return 1
}
