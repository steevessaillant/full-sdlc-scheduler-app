import { epic, feature, issue, story } from 'allure-js-commons'
import { expect, test } from '@playwright/test'

test('the application loads in a browser', async ({ page }) => {
  await epic('E1: Project foundation & CI/CD')
  await feature('Web shell')
  await story('Layered solution')
  await issue('SCRUM-40')

  await page.goto('/')

  await expect(page.getByRole('heading', { level: 1, name: 'Scheduler' })).toBeVisible()
})
