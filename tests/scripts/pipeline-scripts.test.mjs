// Tests the scripts that the pipeline uses for Jira, for the functional coverage of a story, and to protect the checks.
// Jira is a small imitation that runs in this file. Needs bash, curl and jq, so CI runs it on Linux.
// Usage: node --test tests/scripts/*.test.mjs
import assert from 'node:assert/strict'
import { execFileSync, spawn } from 'node:child_process'
import { cpSync, mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs'
import { createServer } from 'node:http'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { after, afterEach, before, beforeEach, describe, test } from 'node:test'

const SCRIPTS = join(import.meta.dirname, '../../scripts')
const STATUSES = ['À faire', 'En cours', 'En cours de revue', 'Terminé']

function run(script, args, { input = '', env = {} } = {}) {
  return new Promise((resolve) => {
    const child = spawn('bash', [script, ...args], { env: { ...process.env, ...env } })
    let output = ''
    child.stdout.on('data', (data) => (output += data))
    child.stderr.on('data', (data) => (output += data))
    child.on('close', (code) => resolve({ code, output }))
    child.stdin.end(input)
  })
}

describe('jira.sh', () => {
  let server, env, issues, sprint

  const jira = (args, input) => run(join(SCRIPTS, 'jira.sh'), args, { input, env })
  const issue = (summary, status, subtasks = []) => ({ summary, status, subtasks, comments: [], labels: [] })

  before(async () => {
    server = createServer(async (request, response) => {
      const [resource, key, action] = new URL(request.url, 'http://jira').pathname.split('/').slice(4)
      let text = ''
      for await (const part of request) text += part
      const body = text && JSON.parse(text)
      const send = (status, value) => response.writeHead(status).end(value && JSON.stringify(value))

      if (resource === 'search') return send(200, { issues: sprint.map((key) => ({ key })) })
      if (!key) {
        const { summary, labels, parent, assignee, description } = body.fields
        const created = `SCRUM-${900 + Object.keys(issues).length}`
        issues[created] = { ...issue(summary, 'À faire'), labels, assignee, description }
        issues[parent.key].subtasks.push(created)
        return send(201, { key: created })
      }
      const found = issues[key]
      if (!found) return send(404, { errorMessages: ['Issue does not exist'] })
      if (action === 'comment') return send(201, { id: found.comments.push(body.body) })
      if (action === 'transitions' && body) {
        found.status = STATUSES[body.transition.id]
        return send(204)
      }
      if (action === 'transitions') return send(200, { transitions: STATUSES.map((name, id) => ({ id: `${id}`, to: { name } })) })
      send(200, {
        key,
        fields: {
          summary: found.summary,
          description: '* A criterion',
          status: { name: found.status },
          assignee: { accountId: 'owner' },
          subtasks: found.subtasks.map((key) => ({
            key,
            fields: { summary: issues[key].summary, status: { name: issues[key].status } },
          })),
          comment: { comments: [{ author: { displayName: 'Owner' }, created: '2027-01-01T10:00', body: 'An answer' }] },
        },
      })
    })
    await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve))
    env = { JIRA_SITE: `http://127.0.0.1:${server.address().port}`, JIRA_EMAIL: 'a@b', JIRA_API_TOKEN: 'token' }
  })
  after(() => server.close())
  beforeEach(() => {
    sprint = ['SCRUM-1']
    issues = {
      'SCRUM-1': issue('A story', 'À faire', ['SCRUM-2', 'SCRUM-3']),
      'SCRUM-2': issue('Update docs', 'À faire'),
      'SCRUM-3': issue('Bug: old', 'Terminé'),
      'SCRUM-9': issue('A finished story', 'Terminé'),
    }
  })

  test('prints the next story of the sprint, with its criteria and comments', async () => {
    const { output } = await jira(['next'])
    assert.match(output, /^# SCRUM-1: A story\n\n\* A criterion\n\n## Comments\n\n\*\*Owner, 2027-01-01:\*\* An answer/)
  })

  test('prints nothing when the sprint has no story to do', async () => {
    sprint = []
    assert.deepEqual(await jira(['next']), { code: 0, output: '' })
  })

  test('refuses a story that is done', async () => {
    const { code, output } = await jira(['next', 'SCRUM-9'])
    assert.notEqual(code, 0)
    assert.match(output, /SCRUM-9 is already done/)
  })

  test('says what to do when the Jira token is missing', async () => {
    const { code, output } = await run(join(SCRIPTS, 'jira.sh'), ['next'], { env: { JIRA_API_TOKEN: '' } })
    assert.equal(code, 1)
    assert.match(output, /configure-github\.sh/)
  })

  test('SCRUM-117: moves a story and its subtasks, but never reopens a finished subtask', async () => {
    await jira(['move', 'SCRUM-1', 'En cours'])
    assert.deepEqual([issues['SCRUM-1'].status, issues['SCRUM-2'].status], ['En cours', 'En cours'])
    assert.equal(issues['SCRUM-3'].status, 'Terminé')
  })

  test('closes a story when its subtasks are in review or done', async () => {
    issues['SCRUM-1'].status = issues['SCRUM-2'].status = 'En cours de revue'
    await jira(['move', 'SCRUM-1', 'Terminé'])
    assert.deepEqual([issues['SCRUM-1'].status, issues['SCRUM-2'].status], ['Terminé', 'Terminé'])
  })

  test('SCRUM-121: does not close a story while a subtask is open, and says which one', async () => {
    issues['SCRUM-1'].status = 'En cours de revue'
    const { code } = await jira(['move', 'SCRUM-1', 'Terminé'])
    assert.equal(code, 0)
    assert.deepEqual([issues['SCRUM-1'].status, issues['SCRUM-2'].status], ['En cours de revue', 'À faire'])
    assert.match(issues['SCRUM-1'].comments[0], /SCRUM-2/)
  })

  test('creates a bug under the story, then comments on it while it is open', async () => {
    await jira(['bug', 'SCRUM-1', 'Bug: tests fail'], 'First run')
    await jira(['bug', 'SCRUM-1', 'Bug: tests fail'], 'Second run')
    assert.equal(issues['SCRUM-1'].subtasks.length, 3)
    const { summary, labels, assignee, description, comments } = issues[issues['SCRUM-1'].subtasks[2]]
    assert.deepEqual({ summary, labels, assignee, description }, {
      summary: 'Bug: tests fail', labels: ['bug'], assignee: { id: 'owner' }, description: 'First run',
    })
    assert.deepEqual(comments, ['Second run\n'])
  })
})

describe('test results', () => {
  let folder

  const script = (name, args = [], input) => run(join(folder, 'scripts', name), args, { input })
  const result = (name, status, key, layer = 'unit') => ({
    name, status, fullName: `Tests.${name}`,
    links: [{ url: `https://steevessaillant.atlassian.net/browse/${key}`, type: 'issue' }],
    labels: [{ name: 'layer', value: layer }],
  })

  before(() => {
    folder = mkdtempSync(join(tmpdir(), 'pipeline-scripts-'))
    cpSync(SCRIPTS, join(folder, 'scripts'), { recursive: true })
    mkdirSync(join(folder, 'TestResults/allure-results'), { recursive: true })
    const results = [
      result('Passes', 'passed', 'SCRUM-1', 'integration'),
      result('Passes_for_some_cases', 'passed', 'SCRUM-1'),
      result('Passes_for_some_cases', 'failed', 'SCRUM-1'),
      result('Of_another_story', 'passed', 'SCRUM-11'),
    ]
    results.forEach((value, i) => writeFileSync(join(folder, `TestResults/allure-results/${i}-result.json`), JSON.stringify(value)))
  })
  after(() => rmSync(folder, { recursive: true }))

  const coverage = async (test) => {
    const criteria = JSON.stringify([{ criterion: 'A | B', test, note: 'See the README.' }])
    return (await script('story-coverage.sh', ['SCRUM-1'], criteria)).output
  }

  test('a criterion is proven by a test that passed', async () => {
    const output = await coverage('Passes')
    assert.match(output, /1 of 1 criteria proven/)
    assert.match(output, /✅ \| A \\\| B \| `Passes` \| integration/)
  })

  test('a criterion is not proven if one case of its test failed', async () => {
    assert.match(await coverage('Passes_for_some_cases'), /0 of 1 criteria proven[^]*❌/)
  })

  test('a criterion is not proven by a test that did not run', async () => {
    assert.match(await coverage('Unknown'), /0 of 1 criteria proven[^]*❌/)
  })

  test('SCRUM-122: a criterion is not proven by a test of another story', async () => {
    assert.match(await coverage('Of_another_story'), /0 of 1 criteria proven[^]*❌/)
  })

  test('SCRUM-116: a criterion without a test is left to the reviewer', async () => {
    assert.match(await coverage(''), /0 of 1 criteria proven[^]*⚠️ .*See the README\./)
  })

  test('SCRUM-115: a story without acceptance criteria is refused', async () => {
    for (const criteria of ['[]', 'null']) {
      assert.notEqual((await script('story-coverage.sh', ['SCRUM-1'], criteria)).code, 0)
    }
  })

  test('lists each failed test once', async () => {
    assert.deepEqual(await script('failed-tests.sh'), { code: 0, output: '* Tests.Passes_for_some_cases\n' })
  })
})

describe('SCRUM-120: protect-checks.sh', () => {
  const files = {
    'src/scheduler-web/package.json': '{"scripts":{"test":"vitest"},"dependencies":{}}',
    'src/Scheduler.Domain/Rule.cs': 'class Rule;',
    'tests/Scheduler.ArchitectureTests/LayerDependencyTests.cs': 'class LayerDependencyTests;',
  }
  let folder

  // Commits the files above and the scripts, then checks a change to them.
  const check = (change) => {
    const git = (...args) => execFileSync('git', ['-C', folder, '-c', 'user.name=t', '-c', 'user.email=t@t', ...args])
    const write = (path, text) => {
      mkdirSync(join(folder, path, '..'), { recursive: true })
      writeFileSync(join(folder, path), text)
    }
    folder = mkdtempSync(join(tmpdir(), 'protect-checks-'))
    cpSync(SCRIPTS, join(folder, 'scripts'), { recursive: true })
    Object.entries(files).forEach(([path, text]) => write(path, text))
    git('init', '--quiet')
    git('add', '--all')
    git('commit', '--quiet', '--message', 'before')
    Object.entries(change).forEach(([path, text]) => write(path, text))
    git('add', '--all')
    return run('-c', [`cd '${folder}' && bash <(git show HEAD:scripts/protect-checks.sh)`]) // as the pipeline does
  }
  afterEach(() => rmSync(folder, { recursive: true }))

  test('accepts new code, a new script and a new package', async () => {
    const { code, output } = await check({
      'src/Scheduler.Domain/New.cs': 'class New;',
      'scripts/seed.sh': 'echo seed',
      'src/scheduler-web/package.json': '{"scripts":{"test":"vitest"},"dependencies":{"new":"1.0.0"}}',
    })
    assert.deepEqual({ code, output }, { code: 0, output: '' })
  })

  const refused = {
    'a workflow': ['.github/workflows/new.yml', 'on: push'],
    'a change to itself': ['scripts/protect-checks.sh', 'exit 0'],
    'the coverage gate': ['scripts/coverage.sh', 'exit 0'],
    'an architecture test': ['tests/Scheduler.ArchitectureTests/LayerDependencyTests.cs', ''],
    'the npm test command': ['src/scheduler-web/package.json', '{"scripts":{"test":"true"}}'],
    'C# code excluded from coverage': ['src/Scheduler.Domain/Rule.cs', '[ExcludeFromCodeCoverage] class Rule;'],
    'web code excluded from coverage': ['src/scheduler-web/src/a.ts', '/* v8 ignore next */'],
  }
  for (const [name, [path, text]] of Object.entries(refused)) {
    test(`refuses ${name}`, async () => {
      const { code, output } = await check({ [path]: text })
      assert.equal(code, 1)
      assert.ok(output.includes(path), output)
    })
  }
})
