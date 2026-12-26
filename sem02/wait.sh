#!/usr/bin/env bash
pidwait() {
    [[ ${1:-} =~ ^[1-9][0-9]*$ ]] || return 2
    while kill -0 "$1" 2>/dev/null; do
        sleep 0.2
    done
}
