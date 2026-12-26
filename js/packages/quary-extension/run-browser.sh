#!/usr/bin/env bash
set -euo pipefail

browser="$PWD/$1"
extension="$PWD/$2"
shift 2
workspace="${BUILD_WORKSPACE_DIRECTORY:?Run this command with bazel run}"

exec "$browser" \
    --extensionDevelopmentPath="$extension" \
    --testRunnerDataDir="$workspace/js/packages/quary-extension/.vscode-test-web" \
    "$@"
