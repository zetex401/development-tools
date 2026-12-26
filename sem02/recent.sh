#!/usr/bin/env bash
set -euo pipefail
cd -- "${1:-.}"
find . -type f -printf '%T@ %p\0' | sort -zrn |
while IFS= read -r -d '' entry; do
    printf '%q\n' "${entry#* }"
done
