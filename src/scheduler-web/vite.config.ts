import react from '@vitejs/plugin-react'
import { defineConfig } from 'vitest/config'

export default defineConfig({
  plugins: [react()],
  test: {
    environment: 'jsdom',
    setupFiles: './src/test-setup.ts',
    coverage: {
      // Every file counts, tested or not, except the start-up code and the tests themselves.
      include: ['src/**/*.{ts,tsx}'],
      exclude: ['src/main.tsx', 'src/test-setup.ts', 'src/**/*.test.{ts,tsx}'],
      reporter: ['text', 'cobertura'],
      reportsDirectory: '../../TestResults/scheduler-web',
    },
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
