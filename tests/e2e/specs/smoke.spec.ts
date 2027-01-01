import { expect, test } from '@playwright/test'

test('the application loads in a browser', async ({ page }) => {
  await page.goto('/')

  await expect(page.getByRole('heading', { level: 1, name: 'Scheduler' })).toBeVisible()
})
