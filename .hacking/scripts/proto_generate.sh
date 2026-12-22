#!/usr/bin/env bash
set -euo pipefail

buf="$PWD/$1"
rustfmt="$PWD/$2"
cd "${BUILD_WORKSPACE_DIRECTORY:?Run this command with bazel run}"

staging="$(mktemp -d)"
trap 'rm -rf "$staging"' EXIT
"$buf" lint
"$buf" generate --output "$staging"

generated="$staging/proto/gen"
rust_package="$generated/rust/src/quary/service/v1"
mv "$rust_package/quary.service.v1.rs" "$rust_package/lib.rs"
"$rustfmt" --edition 2021 --config-path .rustfmt.toml "$rust_package"/*.rs

# Replace the generated sources after all generators and formatters succeed.
# The Cargo manifest and Bazel package definition stay beside the Rust sources.
for path in es json_schema ts rust/src; do
    source_path="$generated/$path"
    if [[ "$path" == rust/src ]]; then
        source_path="$rust_package"
    fi
    rm -rf "proto/gen/$path"
    cp -R "$source_path" "proto/gen/$path"
done

rm -rf js/packages/proto/src/generated
cp -R "$generated/ts" js/packages/proto/src/generated
