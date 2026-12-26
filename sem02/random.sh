#!/usr/bin/env bash
if (( RANDOM % 100 == 42 )); then
    echo 'Something went wrong'
    echo 'The error was using magic numbers' >&2
    exit 1
fi
echo 'Everything went according to plan'
