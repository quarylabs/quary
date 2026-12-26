#!/usr/bin/env bash
set -euo pipefail

browser="$PWD/$1"
extension="$PWD/$2"
shift 2
if [[ -n "${TEST_TMPDIR:-}" ]]; then
    cache="$TEST_TMPDIR"
    set -- --quality=stable --extensionTestsPath="$extension/test/activation.js" "$@"
else
    cache="${BUILD_WORKSPACE_DIRECTORY:?Run this command with bazel run}/js/packages/quary-extension/.vscode-test-web"
fi

exec "$browser" \
    --extensionDevelopmentPath="$extension" \
    --testRunnerDataDir="$cache" \
    "$@"
