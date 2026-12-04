#!/usr/bin/env bash
root="$(dirname "$(dirname "$(readlink -f "$0")")")"
cd "$root"

ruff check hugegull &&
mypy --strict hugegull
