// Tests the rules of the requirements catalogue (SCRUM-50).
import assert from 'node:assert/strict'
import { test } from 'node:test'
import { problems, sourceIds } from './catalogue.mjs'

const requirement = (change = {}) => ({
  id: 'SCRUM-1-AC1', story: 'SCRUM-1', feature: 'FR-001', text: 'It works', layers: ['unit'], verify: 'test',
  status: 'approved', source: 'SRC-001', source_ref: 'SCRUM-1, criterion 1', quote: 'It works', ...change,
})
const catalogue = (...requirements) => ({ features: [{ id: 'FR-001', name: 'A feature', epic: 'SCRUM-5' }], requirements })
const check = (now, before) => problems(now, ['SRC-001'], before)

test('accepts a complete catalogue, and a new requirement', () => {
  const before = catalogue(requirement())
  assert.deepEqual(check(before), [])
  assert.deepEqual(check(catalogue(requirement(), requirement({ id: 'SCRUM-1-AC2' })), before), [])
})

const refused = {
  'a duplicate ID': [[requirement(), requirement()], /SCRUM-1-AC1: duplicate ID/],
  'an unknown feature': [[requirement({ feature: 'FR-999' })], /unknown feature "FR-999"/],
  'a missing source': [[requirement({ source: undefined })], /unknown source "undefined"/],
  'a source that is not in the list': [[requirement({ source: 'SRC-999' })], /unknown source "SRC-999"/],
  'a requirement without its quote': [[requirement({ quote: ' ' })], /"quote" is missing/],
  'an ID of another story': [[requirement({ id: 'SCRUM-10-AC1' })], /the ID must be the story/],
  'a misspelled field': [[requirement({ sorce: 'SRC-001' })], /unknown field "sorce"/],
  'an unknown status': [[requirement({ status: 'done' })], /"status" must be one of/],
  'an unknown layer': [[requirement({ layers: ['ui'] })], /unknown layer "ui"/],
  'a test requirement without a layer': [[requirement({ layers: [] })], /needs a layer/],
  'an empty catalogue': [[], /no requirements/],
}
for (const [name, [requirements, message]] of Object.entries(refused)) {
  test(`refuses ${name}`, () => assert.match(check(catalogue(...requirements)).join('\n'), message))
}

test('refuses a removed ID, and a retired ID that comes back', () => {
  const other = requirement({ id: 'SCRUM-1-AC2' })
  assert.match(check(catalogue(other), catalogue(requirement(), other)).join(), /SCRUM-1-AC1: removed/)
  assert.match(check(catalogue(requirement()), catalogue(requirement({ status: 'retired' }))).join(), /reused/)
  assert.deepEqual(check(catalogue(requirement({ status: 'retired' })), catalogue(requirement())), [])
})

test('SCRUM-140: refuses a feature without its epic, and two features in one epic', () => {
  const withFeatures = (...features) => ({ features, requirements: [requirement()] })
  const feature = { id: 'FR-001', name: 'A feature', epic: 'SCRUM-5' }
  assert.match(check(withFeatures({ ...feature, epic: undefined })).join(), /FR-001: "epic" must be a Jira key/)
  assert.match(check(withFeatures(feature, { ...feature, id: 'FR-002' })).join(), /SCRUM-5: the epic of two features/)
  assert.deepEqual(check(withFeatures(feature, { ...feature, id: 'FR-002', epic: 'SCRUM-6' })), [])
})

test('reads the sources from the yaml block of the list', () => {
  assert.deepEqual(sourceIds('# List\n```yaml\nsources:\n  - id: SRC-001\n  - id: SRC-002\n```\n'), ['SRC-001', 'SRC-002'])
})
