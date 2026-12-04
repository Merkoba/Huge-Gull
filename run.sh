#!/usr/bin/env bash
root="$(dirname "$(readlink -f "$0")")"
cd "$root"

exec venv/bin/python -m hugegull.main "$@"
