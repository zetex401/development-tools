#!/usr/bin/env bash
set -euxo pipefail
price=150
count=3
total=$((price * count))
echo "Итого: $total"
