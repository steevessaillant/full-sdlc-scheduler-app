// Tests the page of open questions (SCRUM-145): scripts/questions-page.sh, with a small imitation of Jira.
// Usage: node --test tests/scripts/*.test.mjs
import assert from 'node:assert/strict'
import { spawn } from 'node:child_process'
import { mkdtempSync, readFileSync, rmSync } from 'node:fs'
import { createServer } from 'node:http'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { after, before, beforeEach, describe, test } from 'node:test'

const SCRIPT = join(import.meta.dirname, '../../scripts/questions-page.sh')
// Jira's REST API gives a description in its own markup: *bold*, and # for a numbered list.
const DESCRIPTION = `*Acceptance criteria*

* \`POST\` returns 201

*Questions for the owner*

# Can a user book in the past? Suggested answer: no
# Is {{title}} limited to <100> characters?

*Depends on* SCRUM-14

# Not a question`

describe('SCRUM-145: questions-page.sh', () => {
  let server, folder, issues, jql, refuse

  const comment = (body) => ({ author: { displayName: 'Jane Doe', emailAddress: 'jane@example.com' }, created: '2027-01-02T10:00', body })
  const issue = (description, comments = []) => ({
    summary: 'As a user, I want to book', description, comment: { comments }, parent: { fields: { summary: 'E2 – Book and manage appointments' } },
  })
  const page = (env = {}) => new Promise((resolve) => {
    const jira = { JIRA_SITE: `http://127.0.0.1:${server.address().port}`, JIRA_EMAIL: 'a@b', JIRA_API_TOKEN: 'token' }
    const child = spawn('bash', [SCRIPT, join(folder, 'questions')], { env: { ...process.env, ...jira, ...env } })
    let output = ''
    child.stdout.on('data', (data) => (output += data))
    child.stderr.on('data', (data) => (output += data))
    child.on('close', (code) => resolve({ code, output, html: readFileSync(join(folder, 'questions/index.html'), 'utf8') }))
  })

  before(async () => {
    server = createServer((request, response) => {
      const url = new URL(request.url, 'http://jira')
      const key = url.pathname.split('/')[5]
      if (refuse) return response.writeHead(401).end('{}')
      if (url.pathname.endsWith('/search/jql')) {
        jql = url.searchParams.get('jql')
        return response.end(JSON.stringify({ issues: Object.keys(issues).map((key) => ({ key })) }))
      }
      response.end(JSON.stringify({ key, fields: issues[key] }))
    })
    await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve))
  })
  after(() => server.close())
  beforeEach((t) => {
    folder = mkdtempSync(join(tmpdir(), 'questions-'))
    t.after?.(() => rmSync(folder, { recursive: true, force: true }))
    refuse = false
    issues = { 'SCRUM-15': issue(DESCRIPTION) }
  })

  test('shows each question with its suggested answer, its feature and its Jira link', async () => {
    const { code, html } = await page()
    assert.equal(code, 0)
    assert.match(html, /href="https:\/\/steevessaillant\.atlassian\.net\/browse\/SCRUM-15"/)
    assert.match(html, /E2 – Book and manage appointments/)
    assert.match(html, /Can a user book in the past\?/)
    assert.match(html, /Suggested answer:<\/b> no/)
    assert.match(html, /2 questions in 1 ticket/)
    assert.doesNotMatch(html, /Not a question|POST/)
  })

  test('links each ticket to the page that builds a story, and says what to type there', async () => {
    const { html } = await page()
    assert.match(html, /href="https:\/\/github\.com\/steevessaillant\/full-sdlc-scheduler-app\/actions\/workflows\/ai-developer\.yml"/)
    assert.match(html, /Run workflow<\/b> and type <code>SCRUM-15<\/code>/)
  })

  test('asks Jira only for open tickets with the label', async () => {
    await page()
    assert.match(jql, /labels = question/)
    assert.match(jql, /statusCategory != Done/)
  })

  test('shows the last questions that the pipeline asked in a comment, and no other comment', async () => {
    issues['SCRUM-15'] = issue('* A criterion', [
      comment('The pipeline cannot build this story yet. Answer in a comment.\n\n1. An old question?'),
      comment('The pipeline cannot build this story yet. Answer in a comment.\n\n1. Which color?'),
      comment('1. Blue, says Jane'),
    ])
    const { html } = await page()
    assert.match(html, /Which color\?/)
    assert.doesNotMatch(html, /old question|Blue/)
  })

  test('shows no name and no email address, and never runs the text of a ticket as HTML', async () => {
    issues['SCRUM-15'] = issue('*Questions for the owner*\n\n# Ask jane@example.com? <script>alert(1)</script>', [comment('Hello')])
    const { html } = await page()
    assert.doesNotMatch(html, /jane|<script>/i)
    assert.match(html, /&lt;script&gt;/)
  })

  test('still shows a ticket whose questions cannot be read', async () => {
    issues['SCRUM-15'] = issue(null)
    assert.match((await page()).html, /SCRUM-15[^]*Read the question in Jira/)
  })

  test('says so when no question is open', async () => {
    issues = {}
    assert.match((await page()).html, /No open question/)
  })

  for (const [name, env] of Object.entries({ 'Jira refuses': {}, 'the token is missing': { JIRA_API_TOKEN: '' } })) {
    test(`does not fail when ${name}: the page says that it could not be updated`, async () => {
      refuse = true
      const { code, html, output } = await page(env)
      assert.equal(code, 0)
      assert.match(html, /could not be updated/)
      assert.doesNotMatch(html, /No open question/)
      assert.match(output, /::warning::/)
    })
  }
})
