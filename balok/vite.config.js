import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'
import path from 'path'
import { readFileSync, copyFileSync, mkdirSync } from 'fs'
import igdbPlugin from './vite-igdb-plugin.js'

const pkg = JSON.parse(readFileSync(new URL('./package.json', import.meta.url)))

// Dash.js ships as a pre-bundled library. Loading its UMD build separately
// prevents its internal declarations from colliding with Vite's renderer bundle.
function copyDashScript() {
  return {
    name: 'copy-dash-script',
    writeBundle() {
      const targetDir = path.resolve(__dirname, 'dist', 'vendor')
      mkdirSync(targetDir, { recursive: true })
      copyFileSync(
        path.resolve(__dirname, 'node_modules/dashjs/dist/modern/umd/dash.all.min.js'),
        path.join(targetDir, 'dash.all.min.js'),
      )
    },
  }
}

export default defineConfig({
  plugins: [react(), igdbPlugin(), copyDashScript()],
  define: {
    __APP_VERSION__: JSON.stringify(pkg.version),
  },
  resolve: {
    alias: {
      '@': path.resolve(__dirname, 'src'),
    }
  },
  server: {
    port: 5174,
    host: '0.0.0.0',
    allowedHosts: true
  },
  base: './',
})