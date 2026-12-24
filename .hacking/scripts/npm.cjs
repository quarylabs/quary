const { spawnSync } = require('node:child_process')

const result = spawnSync(
  process.env.JS_BINARY__NPM_BINARY,
  process.argv.slice(2),
  { cwd: process.env.BUILD_WORKSPACE_DIRECTORY, stdio: 'inherit' },
)
if (result.error) {
  throw result.error
}
process.exitCode = result.status ?? 1
