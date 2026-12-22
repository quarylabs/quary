.PHONY: bump_version_patch
bump_version_patch: ## Bumps the extension version as a patch
	npm version patch --prefix js/packages/quary-extension

.PHONY: proto
proto: proto_fmt ## Generate the proto code
	bazelisk run //:proto_generate

.PHONY: proto_breaking
proto_breaking: ## Check for breaking changes in the proto code
	bazelisk run //:buf -- breaking --against '.git#branch=main'

.PHONY: proto_fmt
proto_fmt: ## Format the proto code
	bazelisk run //:buf -- format -w

.PHONY: sql_fix_template
sql_fix_template: ## Fix the sql code
	cd rust/core/src/init && sqlfluff fix .
	cd rust/core/src/init_duckdb && sqlfluff fix .

.PHONY: sql_lint_template
sql_lint_template: ## Lint the sql code
	bazelisk test //:sql_template_lint

.PHONY: rust_build
rust_build: ## Builds the rust code
	bazelisk build //rust/...
	
.PHONY: rust_build_wasm
rust_build_wasm: ## Builds the rust wasm code
	bazelisk build //rust/wasm-binding:wasm
	mkdir -p js/packages/quary-extension/src/rust_wasm
	cp -R bazel-bin/rust/wasm-binding/wasm/. js/packages/quary-extension/src/rust_wasm/

.PHONY: rust_fmt
rust_fmt: ## Formats the rust code
	bazelisk run @rules_rust//tools/rustfmt:target_aware_rustfmt

.PHONY: rust_lint
rust_lint: ## Lints the rust code
	bazelisk test //:rustfmt_check
	bazelisk build //:clippy_check

.PHONY: rust_test
rust_test: ## Runs the rust tests
	bazelisk test //rust/...

.PHONY: rust_ci
rust_ci: rust_test rust_fmt rust_lint rust_build check_versions_match ## Runs the rust ci commands

.PHONY: markdown_lint
markdown_lint: ## Lints markdown
	docker run -v $(shell pwd):/workdir ghcr.io/igorshubovych/markdownlint-cli:latest "docs/**/*.md"

.PHONY: markdown_lint_fix
markdown_lint_fix: ## Fixes markdown lint errors
	docker run -v $(shell pwd):/workdir ghcr.io/igorshubovych/markdownlint-cli:latest "docs/**/*.md" --fix

.PHONY: ci
ci: bazel_build bazel_test proto_breaking ## Run the Bazel build, tests, and protobuf compatibility check

.PHONY: act
act: ## Runs act which runs the ci locally
	act -P ubuntu-latest=catthehacker/ubuntu:act-latest

.PHONY: ratchet_pin
ratchet_pin: ## Pins all the Github workflow versions
	ratchet pin .github/workflows/*

.PHONY: ratchet_update
ratchet_update: ## Updates all the Github workflow versions
	ratchet update .github/workflows/*

.PHONY: ratchet_check
ratchet_check: ## Checks all the Github workflow versions
	bazelisk test //:ratchet_check

.PHONY: bash_lint
bash_lint: ## Lints all the bash scripts
	bazelisk test //:shellcheck

.PHONY: check_versions_match
check_versions_match: ## Checks the version of the extension matches the CLI
	bazelisk test //:check_versions_match --test_arg="$(GITHUB_RELEASE_VERSION)"

.PHONY: prettier_fmt
prettier_fmt: ## Formats YAML files
	bazelisk run //:prettier_fix -- '**/*.{yaml,yml}'

.PHONY: prettier_lint
prettier_lint: ## Lints all the yaml files
	bazelisk test //:prettier_check

.PHONY: help
help: ## Display this help screen
	@grep -E '^[a-z.A-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'

.PHONY: bazel_build
bazel_build: ## Builds all Bazel targets
	bazelisk build //...

.PHONY: bazel_test
bazel_test: ## Runs all Bazel tests
	bazelisk test //...

.PHONY: bazel_lock
bazel_lock: ## Updates the Bazel module lockfile
	bazelisk mod deps --lockfile_mode=update
