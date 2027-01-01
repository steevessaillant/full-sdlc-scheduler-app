import { defineConfig } from 'allure'

export default defineConfig({
  name: 'Scheduler test report',
  output: '../../TestResults/allure-report',
  historyPath: '../../TestResults/allure-history.jsonl',
  plugins: {
    awesome: {
      options: {
        singleFile: true,
        groupBy: ['layer', 'epic', 'feature', 'story'],
        charts: [
          { type: 'testingPyramid', title: 'Test pyramid', layers: ['unit', 'integration', 'e2e'] },
          { type: 'currentStatus', title: 'Current status' },
          { type: 'durations', title: 'Durations by layer', groupBy: 'layer' },
          { type: 'statusDynamics', title: 'Results over time' },
          { type: 'durationDynamics', title: 'Duration over time' },
        ],
      },
    },
  },
})
