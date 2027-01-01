import { defineConfig, devices } from '@playwright/test'

const baseURL = 'http://localhost:4173'

export default defineConfig({
  testDir: './specs',
  forbidOnly: !!process.env.CI,
  retries: 0,
  reporter: [
    ['list'],
    ['html', { open: 'never' }],
    [
      'allure-playwright',
      {
        resultsDir: '../../TestResults/allure-results',
        links: { issue: { urlTemplate: 'https://steevessaillant.atlassian.net/browse/%s' } },
      },
    ],
  ],
  use: { baseURL, trace: 'retain-on-failure' },
  projects: [{ name: 'chromium', use: { ...devices['Desktop Chrome'] } }],
  webServer: {
    command: 'npm run build && npm run preview -- --port 4173 --strictPort',
    cwd: '../../src/scheduler-web',
    url: baseURL,
    reuseExistingServer: !process.env.CI,
  },
})
