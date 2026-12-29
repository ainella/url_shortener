import process from 'node:process'
import { defineConfig, loadEnv } from 'vite'
import react from '@vitejs/plugin-react'

export default ({ mode }) => {
  const env = loadEnv(mode, process.cwd(), '')
  const allowedHosts = env.VITE_ALLOWED_HOSTS || process.env.VITE_ALLOWED_HOSTS

  return defineConfig({
    plugins: [react()],
    server: {
      allowedHosts: allowedHosts
        ? allowedHosts.split(',').map((host) => host.trim()).filter(Boolean)
        : [],
    },
  })
}
