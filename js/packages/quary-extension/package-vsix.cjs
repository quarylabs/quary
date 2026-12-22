const fs = require('node:fs/promises')
const os = require('node:os')
const path = require('node:path')
const { createVSIX } = require('@vscode/vsce')

async function packageExtension() {
  const stage = await fs.mkdtemp(path.join(os.tmpdir(), 'quary-vsix-'))
  try {
    for (const entry of [
      '.vscodeignore',
      'CHANGELOG.md',
      'LICENSE',
      'README.md',
      'dist',
      'images',
      'media',
    ]) {
      await fs.cp(entry, path.join(stage, entry), { recursive: true })
    }

    const manifest = JSON.parse(await fs.readFile('package.json', 'utf8'))
    // Bazel has already built the bundles that the prepublish script would build.
    delete manifest.scripts['vscode:prepublish']
    await fs.writeFile(
      path.join(stage, 'package.json'),
      JSON.stringify(manifest, null, 2),
    )

    await createVSIX({
      cwd: stage,
      packagePath: path.resolve('quary.vsix'),
      dependencies: false,
      useYarn: false,
      allowUnusedFilesPattern: true,
    })
  } finally {
    await fs.rm(stage, { recursive: true, force: true })
  }
}

packageExtension().catch((error) => {
  console.error(error)
  process.exitCode = 1
})
