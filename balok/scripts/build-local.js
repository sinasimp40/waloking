const fs = require('fs')
const path = require('path')
const { build, Arch, Platform } = require('electron-builder')

const projectDir = path.resolve(__dirname, '..')
const pkg = JSON.parse(fs.readFileSync(path.join(projectDir, 'package.json'), 'utf8'))
const outputDir = path.join(projectDir, 'dist-electron-local')

// A normal `npm run dist` writes to dist-electron. That directory may be
// locked while an installed/older launcher is running. Local starts build to
// their own folder so they can always replace the previous local package.
fs.rmSync(outputDir, { recursive: true, force: true })

const config = {
  ...pkg.build,
  directories: {
    ...(pkg.build && pkg.build.directories),
    output: outputDir,
  },
  win: {
    ...(pkg.build && pkg.build.win),
    target: ['dir'],
  },
}

build({
  projectDir,
  config,
  publish: 'never',
  targets: new Map([
    [Platform.WINDOWS, new Map([[Arch.x64, ['dir']]])],
  ]),
}).catch((error) => {
  console.error(error && error.stack ? error.stack : error)
  process.exitCode = 1
})
