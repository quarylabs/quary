#!/usr/bin/env bash
set -euo pipefail

sqlfluff="$PWD/$1"
cd "${BUILD_WORKSPACE_DIRECTORY:?Run this command with bazel run}"

for template in rust/core/src/init rust/core/src/init_duckdb; do
    (cd "$template" && "$sqlfluff" fix .)
done
