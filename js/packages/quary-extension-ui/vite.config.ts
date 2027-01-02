import * as fs from 'fs'
import path from 'path'
import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react-swc'

const OUTPUT_PREFIX = '../quary-extension/src/ui'

// https://vitejs.dev/config/
export default defineConfig({
  plugins: [react()],
  resolve: {
    alias: {
      '@ui': path.resolve(__dirname, './src'),
      '@shared': path.resolve(__dirname, '../quary-extension-bus/src'),
      '@quary/proto': path.resolve(__dirname, '../proto/src/generated'),
    },
  },
  build: {
    emptyOutDir: true,
    outDir: OUTPUT_PREFIX,
    rollupOptions: {
      plugins: [
        {
          name: 'rename js to txt',
          writeBundle: ({ dir }) => {
            const assetsDir = path.resolve(dir ?? OUTPUT_PREFIX, 'assets')
            for (const file of fs.readdirSync(assetsDir)) {
              if (file.endsWith('.js') || file.endsWith('.css')) {
                const asset = path.join(assetsDir, file)
                fs.renameSync(asset, asset + '.txt')
              }
            }
          },
        },
      ],
      output: {
        entryFileNames: `assets/[name].js`,
        chunkFileNames: `assets/[name].js`,
        assetFileNames: `assets/[name].[ext]`,
      },
    },
  },
})
