"""Module extension for downloading platform-specific repository tools."""

_RATCHET_VERSION = "0.11.4"
_RATCHET_PLATFORMS = {
    "linux_amd64": {
        "url": "https://github.com/sethvargo/ratchet/releases/download/v{version}/ratchet_{version}_linux_amd64.tar.gz",
        "sha256": "7141236c5500dce440bb764a964c9d9d8130a3a421604c75b7f7fbaa55cf89f5",
    },
    "linux_arm64": {
        "url": "https://github.com/sethvargo/ratchet/releases/download/v{version}/ratchet_{version}_linux_arm64.tar.gz",
        "sha256": "11050a91f2531d65d76d463e710263270a33b5d8b4cc3ec258c58a835a2bb58c",
    },
    "darwin_amd64": {
        "url": "https://github.com/sethvargo/ratchet/releases/download/v{version}/ratchet_{version}_darwin_amd64.tar.gz",
        "sha256": "78756b000dee07e4d32e3c2bf518e81e971a6cef56627d9eafc25afef7644d57",
    },
    "darwin_arm64": {
        "url": "https://github.com/sethvargo/ratchet/releases/download/v{version}/ratchet_{version}_darwin_arm64.tar.gz",
        "sha256": "319f4c35b818f8d0f42467960e50fbd9d62032ae3bb170aa5aec00985e613336",
    },
}

_SQRUFF_VERSION = "0.41.0"
_SQRUFF_PLATFORMS = {
    "darwin_amd64": ("darwin-x86_64.tar.gz", "8e0c88167b47a58fcc89c953df5e92ac7da9c1e33e8263c9433aca71ee84c715"),
    "darwin_arm64": ("darwin-aarch64.tar.gz", "f131fc986360a098807cb385c269e102e25f3143ad0855f3c0e4a68c79e11535"),
    "linux_amd64": ("linux-x86_64-musl.tar.gz", "bec91903368ec57668c70c87cf9e382b227b3978001339ae8597d0a93328672e"),
    "linux_arm64": ("linux-aarch64-musl.tar.gz", "e548e491be0966ee6511c14393803498df58f3d03b9c8426df25130e52a51947"),
    "windows_amd64": ("windows-x86_64.zip", "cf7ffc77a9ce8fb0eeac62b0b43b2adf7733fa42dc49667ebdd25525decaac18"),
}

_BUF_VERSION = "1.76.0"
_BUF_PLATFORMS = {
    "darwin_amd64": ("Darwin-x86_64", "53ebb24b13a1d9073c1b0880d4becf506409188d5a7292c1b093c5fc51e2c4a6"),
    "darwin_arm64": ("Darwin-arm64", "e911a56bc976944429e4435e754a7bcd2431354e797be622eeed891611f2664c"),
    "linux_amd64": ("Linux-x86_64", "a5207dc47826c273d84ce310b803e802c44d5de7d00e999ab3f240905696a0b8"),
    "linux_arm64": ("Linux-aarch64", "fdb1d5ab6aedbc5b87974e6266ac45c34335fc68675682809871185d0df8ed49"),
    "windows_amd64": ("Windows-x86_64.exe", "afa9d3ec29d0cfe48b6e93470b77391fe2416c24ed6428a39840fe55f1361a74"),
    "windows_arm64": ("Windows-arm64.exe", "69fdda804a9d1cd350a40aaa7e5a946ccc8f0745057e10b22c2fcdb72909982b"),
}

def _platform(repository_ctx):
    os_name = repository_ctx.os.name.lower()
    arch = repository_ctx.os.arch

    if "mac" in os_name or "darwin" in os_name:
        os_key = "darwin"
    elif "linux" in os_name:
        os_key = "linux"
    elif "windows" in os_name:
        os_key = "windows"
    else:
        fail("Unsupported OS: {}".format(os_name))

    if arch in ["aarch64", "arm64"]:
        arch_key = "arm64"
    elif arch in ["x86_64", "amd64"]:
        arch_key = "amd64"
    else:
        fail("Unsupported architecture: {}".format(arch))

    return "{}_{}".format(os_key, arch_key)

def _ratchet_repo_impl(repository_ctx):
    platform = _platform(repository_ctx)
    config = _RATCHET_PLATFORMS.get(platform)
    if not config:
        fail("Unsupported platform for ratchet: {}".format(platform))

    repository_ctx.download_and_extract(
        url = config["url"].format(version = _RATCHET_VERSION),
        sha256 = config["sha256"],
    )
    repository_ctx.file("BUILD.bazel", 'exports_files(["ratchet"])')

_ratchet_repo = repository_rule(implementation = _ratchet_repo_impl)

def _sqruff_repo_impl(repository_ctx):
    platform = _platform(repository_ctx)
    config = _SQRUFF_PLATFORMS.get(platform)
    if not config:
        fail("Unsupported platform for sqruff: {}".format(platform))

    archive_suffix, sha256 = config
    repository_ctx.download_and_extract(
        url = "https://github.com/quarylabs/sqruff/releases/download/v{}/sqruff-{}".format(_SQRUFF_VERSION, archive_suffix),
        sha256 = sha256,
    )
    executable = "sqruff.exe" if platform.startswith("windows_") else "sqruff"
    repository_ctx.file("BUILD.bazel", 'filegroup(name = "cli", srcs = ["{}"], visibility = ["//visibility:public"])'.format(executable))

_sqruff_repo = repository_rule(implementation = _sqruff_repo_impl)

def _buf_repo_impl(repository_ctx):
    platform = _platform(repository_ctx)
    config = _BUF_PLATFORMS.get(platform)
    if not config:
        fail("Unsupported platform for Buf: {}".format(platform))

    suffix, sha256 = config
    executable = "buf.exe" if suffix.endswith(".exe") else "buf"
    repository_ctx.download(
        url = "https://github.com/bufbuild/buf/releases/download/v{}/buf-{}".format(_BUF_VERSION, suffix),
        output = executable,
        sha256 = sha256,
        executable = True,
    )
    repository_ctx.file("BUILD.bazel", 'filegroup(name = "cli", srcs = ["{}"], visibility = ["//visibility:public"])'.format(executable))

_buf_repo = repository_rule(implementation = _buf_repo_impl)

def _tools_impl(_module_ctx):
    _buf_repo(name = "buf")
    _ratchet_repo(name = "ratchet")
    _sqruff_repo(name = "sqruff")

tools = module_extension(implementation = _tools_impl)
