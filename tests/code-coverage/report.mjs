// Shows or checks the code coverage that scripts/test.sh measured. Run it with scripts/coverage.sh.
// Usage: node report.mjs [gate]
import { appendFileSync, existsSync, readdirSync, readFileSync, rmSync } from 'node:fs'
import { join } from 'node:path'
import libCoverage from 'istanbul-lib-coverage'
import libReport from 'istanbul-lib-report'
import reports from 'istanbul-reports'
import { fromCoverlet, projectPath } from './coverlet.mjs'

const MINIMUM = 80
const ROOT = join(import.meta.dirname, '../..')
const RESULTS = join(ROOT, 'TestResults')
const PAGE = join(RESULTS, 'coverage-report')

const readJson = (path) => JSON.parse(readFileSync(path, 'utf8'))
const fail = (message) => {
  console.error(message)
  process.exit(1)
}

// dotnet test writes its result to TestResults/<project>/<random name>/coverage.json.
const csharp = (project) =>
  readdirSync(join(RESULTS, project)).map((run) => join(RESULTS, project, run, 'coverage.json')).filter(existsSync).map(readJson)
const web = () => [join(RESULTS, 'scheduler-web/coverage-final.json')].filter(existsSync).map(readJson)

/** Istanbul's map of the files, with their place on this computer. */
function coverageMap(files) {
  const entries = Object.values(files).map((file) => {
    const path = join(ROOT, projectPath(file.path))
    return [path, { ...file, path }]
  })
  return libCoverage.createCoverageMap(Object.fromEntries(entries))
}

function write(map, type, dir = RESULTS) {
  reports.create(type).execute(libReport.createContext({ dir, coverageMap: map, defaultSummarizer: 'nested' }))
}

function gate() {
  const parts = [
    {
      name: 'C# business rules (Domain, Application)',
      results: ['Scheduler.Domain.UnitTests', 'Scheduler.Application.UnitTests'].map((project) => [project, () => csharp(project)]),
      convert: fromCoverlet,
      // DependencyInjection classes only connect the parts; the integration tests check them.
      counts: (path) => /^src\/Scheduler\.(Domain|Application)\//.test(path) && !path.endsWith('/DependencyInjection.cs'),
    },
    { name: 'Web app', results: [['scheduler-web', web]], convert: ([files]) => files, counts: () => true },
  ]

  let failed = false
  let table = '| Unit test coverage | Lines | Minimum | Result |\n|---|---|---|---|\n'
  for (const { name, results, convert, counts } of parts) {
    const measured = results.flatMap(([folder, read]) => {
      const found = existsSync(join(RESULTS, folder)) ? read() : []
      // A missing result must never look like a pass.
      if (found.length === 0) fail(`No coverage result for ${folder}. Run ./scripts/test.sh unit first.`)
      return found
    })
    const map = coverageMap(convert(measured))
    map.filter((path) => counts(projectPath(path)))
    const { covered, total } = map.getCoverageSummary().lines

    let result = 'pass'
    if (total === 0) result = 'nothing to measure yet'
    else if (covered * 100 < total * MINIMUM) {
      result = 'FAIL'
      failed = true
      write(map, 'text') // the coverage of each file
    }
    table += `| ${name} | ${covered} of ${total} | ${MINIMUM}% | ${result} |\n`
  }

  console.log(table)
  if (process.env.GITHUB_STEP_SUMMARY) appendFileSync(process.env.GITHUB_STEP_SUMMARY, `${table}\n`)
  if (failed) fail('Too few lines are tested. Run ./scripts/coverage.sh to see them in red.')
}

function report() {
  const projects = existsSync(RESULTS) ? readdirSync(RESULTS, { withFileTypes: true }).filter((entry) => entry.isDirectory()) : []
  const files = Object.assign(fromCoverlet(projects.flatMap(({ name }) => csharp(name))), ...web())
  if (Object.keys(files).length === 0) fail('No coverage results yet. Run ./scripts/test.sh first.')
  rmSync(PAGE, { recursive: true, force: true })
  const map = coverageMap(files)
  write(map, 'html', PAGE)
  write(map, 'text-summary')
}

if (process.argv[2] === 'gate') gate()
else report()
