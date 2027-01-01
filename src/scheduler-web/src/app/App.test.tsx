import { render, screen } from '@testing-library/react'
import { epic, feature, issue, story } from 'allure-js-commons'
import { expect, test } from 'vitest'
import { App } from './App.tsx'

test('shows the application name as the page heading', async () => {
  await epic('E1: Project foundation & CI/CD')
  await feature('Web shell')
  await story('Layered solution')
  await issue('SCRUM-40')

  render(<App />)

  expect(screen.getByRole('heading', { level: 1, name: 'Scheduler' })).toBeVisible()
})
