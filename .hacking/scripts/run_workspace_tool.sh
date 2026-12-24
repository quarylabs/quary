#!/usr/bin/env bash
set -euo pipefail

tool="$PWD/$1"
shift
cd "${BUILD_WORKSPACE_DIRECTORY:?Run this command with bazel run}"
exec "$tool" "$@"
