#!/usr/bin/env bash
set -euo pipefail

buf="$PWD/$1"
rustfmt="$2"
workspace="$3"
output="$PWD/$4"
export BUF_CACHE_DIR="${TMPDIR:-/tmp}/buf-cache"

(
    cd "$workspace"
    "$buf" lint
    "$buf" generate --output "$output"
)

rust_package="$output/proto/gen/rust/src"
mv "$rust_package/quary.service.v1.rs" "$rust_package/lib.rs"
"$rustfmt" --edition 2021 --config-path .rustfmt.toml "$rust_package/lib.rs"
