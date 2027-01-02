// Makes one Cucumber page from the results of the API and the browser scenarios. Run it with scripts/cucumber.sh.
import { existsSync, mkdirSync, readdirSync, readFileSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'
import { text } from 'node:stream/consumers'
import { CucumberHtmlStream } from '@cucumber/html-formatter'

const RESULTS = join(import.meta.dirname, '../../TestResults')
const input = join(RESULTS, 'cucumber')

const files = existsSync(input) ? readdirSync(input).filter((name) => name.endsWith('.ndjson')) : []
if (files.length === 0) {
  console.error('No Cucumber results yet. Run ./scripts/test.sh first.')
  process.exit(1)
}

const page = new CucumberHtmlStream()
const html = text(page)
for (const file of files) {
  const lines = readFileSync(join(input, file), 'utf8').replace(/^\uFEFF/, '').split(/\r?\n/)
  for (const line of lines.filter(Boolean)) page.write(JSON.parse(line))
}
page.end()

const output = join(RESULTS, 'cucumber-report')
mkdirSync(output, { recursive: true })
writeFileSync(join(output, 'index.html'), await html)
