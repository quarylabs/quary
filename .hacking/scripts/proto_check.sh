#!/usr/bin/env bash
set -euo pipefail

buf="$PWD/$1"
export BUF_CACHE_DIR="$TEST_TMPDIR/buf-cache"
mkdir -p "$TEST_TMPDIR/proto"
cp -L buf.work.yaml "$TEST_TMPDIR/"
cp -L proto/buf.yaml "$TEST_TMPDIR/proto/"
cp -RL proto/quary "$TEST_TMPDIR/proto/"
cd "$TEST_TMPDIR"
"$buf" lint
"$buf" format --diff --exit-code proto
