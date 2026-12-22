#!/usr/bin/env bash
set -euo pipefail

prettier="$PWD/$1"
shift
workspace="${BUILD_WORKSPACE_DIRECTORY:?Run this command with bazel run}"

if [[ "$#" -eq 0 ]]; then
    set -- .
fi
paths=()
for path in "$@"; do
    paths+=("$workspace/$path")
done

exec "$prettier" --write --config prettier.config.mjs \
    --ignore-path "$workspace/.gitignore" \
    --ignore-path "$workspace/.prettierignore" \
    "${paths[@]}"
