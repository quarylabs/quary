#!/usr/bin/env bash
set -euo pipefail

buf="$PWD/$1"
export BUF_CACHE_DIR="$TEST_TMPDIR/buf-cache"
cd "$2"
"$buf" lint
"$buf" format --diff --exit-code proto
