use assert_cmd::Command;

pub fn quary() -> Command {
    if let Some(binary) = std::env::var_os("QUARY_TEST_BINARY") {
        // Resolve the runfiles path before the command switches to a temporary project.
        Command::new(std::path::absolute(binary).expect("resolve Bazel CLI binary"))
    } else {
        Command::cargo_bin("quary").expect("find Cargo CLI binary")
    }
}
