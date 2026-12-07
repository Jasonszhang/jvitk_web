import { defineConfig } from 'astro/config';

export default defineConfig({
  site: 'https://www.jvitk.com',
  build: {
    format: 'directory',
  },
  compressHTML: true,
  vite: {
    build: {
      cssCodeSplit: true,
    },
  },
});