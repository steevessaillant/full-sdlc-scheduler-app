// Checks docs/requirements/catalogue.yml. Run it with scripts/check-requirements.sh.
// Usage: node check.mjs GIT_REF   (the version to compare with)
import { execFileSync } from 'node:child_process'
import { readFileSync } from 'node:fs'
import { join } from 'node:path'
import { parse } from 'yaml'
import { problems, sourceIds } from './catalogue.mjs'

const ROOT = join(import.meta.dirname, '../..')
const FILE = 'docs/requirements/catalogue.yml'
const read = (path) => readFileSync(join(ROOT, path), 'utf8')
const git = (...args) => execFileSync('git', ['-C', ROOT, ...args], { encoding: 'utf8' })

const ref = process.argv[2]
git('rev-parse', '--verify', '--quiet', `${ref}^{commit}`) // an unknown version must fail, not look like an empty one
const previous = git('ls-tree', '--name-only', ref, FILE) ? parse(git('show', `${ref}:${FILE}`)) : undefined

const catalogue = parse(read(FILE))
const found = problems(catalogue, sourceIds(read('business_rules_sources_list.md')), previous)
for (const problem of found) console.error(`${process.env.GITHUB_ACTIONS ? `::error file=${FILE}::` : ''}${problem}`)
if (found.length > 0) process.exit(1)

const count = (status) => catalogue.requirements.filter((requirement) => requirement.status === status).length
console.log(`Requirements: ${count('approved')} approved, ${count('proposed')} proposed, ${count('retired')} retired.`)
