const vscode = require('vscode')

exports.run = async function run() {
  const extension = vscode.extensions.getExtension('Quary.quary-extension')
  if (!extension) {
    throw new Error('VS Code did not discover the Quary web extension')
  }

  await extension.activate()
  if (!extension.isActive) {
    throw new Error('The Quary web extension failed to activate')
  }

  const commands = await vscode.commands.getCommands(true)
  for (const name of ['quary.init', 'quary.runTests']) {
    if (!commands.includes(name)) {
      throw new Error(`Quary did not register ${name}`)
    }
  }
}
