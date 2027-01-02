#!/usr/bin/env bash
set -euo pipefail

sqruff="$PWD/$1"

for template in rust/core/src/init rust/core/src/init_duckdb; do
    # sqruff skips symlinked SQL files when walking a directory.
    cp -RL "$template" "$TEST_TMPDIR/"
    (cd "$TEST_TMPDIR/${template##*/}" && "$sqruff" lint .)
done
