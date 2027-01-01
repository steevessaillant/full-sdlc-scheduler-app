import react from '@vitejs/plugin-react'
import { defineConfig } from 'vitest/config'

export default defineConfig({
  plugins: [react()],
  test: {
    environment: 'jsdom',
    setupFiles: './src/test-setup.ts',
    reporters: [
      'default',
      [
        'allure-vitest/reporter',
        {
          resultsDir: '../../TestResults/allure-results',
          links: { issue: { urlTemplate: 'https://steevessaillant.atlassian.net/browse/%s' } },
        },
      ],
    ],
  },
})
