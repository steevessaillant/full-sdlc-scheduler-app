import { displayName, epic, feature, issue, story } from 'allure-js-commons'
import { createBdd } from 'playwright-bdd'

const { Before } = createBdd()

// Gives each scenario its epic, feature, rule and Jira link in the Allure report (ADR-007).
Before(async ({ $tags, $testInfo }) => {
  const [, featureTitle, ruleTitle, scenarioTitle] = $testInfo.titlePath // every scenario is inside a Rule
  await feature(featureTitle)
  await story(`Rule: ${ruleTitle}`)
  await displayName(scenarioTitle) // or each line of a Scenario Outline would be called "Example #1"
  for (const tag of $tags) {
    if (tag.startsWith('@epic:')) await epic(tag.slice('@epic:'.length).replaceAll('_', ' '))
    else if (/^@SCRUM-\d+$/.test(tag)) await issue(tag.slice(1))
  }
})
