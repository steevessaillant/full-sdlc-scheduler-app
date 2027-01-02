// The rules of the requirements catalogue (docs/requirements/catalogue.yml). See ADR-005.
import { parse } from 'yaml'

const VALUES = {
  layers: ['unit', 'integration', 'e2e'],
  verify: ['test', 'review'],
  status: ['proposed', 'approved', 'retired'],
}
const FIELDS = ['id', 'story', 'feature', 'text', 'layers', 'verify', 'status', 'source', 'source_ref', 'quote']
const TEXTS = ['text', 'source_ref', 'quote']

const list = (value) => (Array.isArray(value) ? value : [])
const repeated = (ids) => [...new Set(ids.filter((id, i) => ids.indexOf(id) !== i))]

/** The ids in the yaml block of business_rules_sources_list.md. */
export function sourceIds(markdown) {
  const block = /```yaml\r?\n([^]*?)```/.exec(markdown)?.[1] ?? ''
  return list(parse(block)?.sources).map((source) => source.id)
}

/** Returns one message per problem. `previous` is the catalogue on main, or undefined if there was none. */
export function problems(catalogue, sources, previous) {
  const found = []
  const requirements = list(catalogue?.requirements)
  const features = list(catalogue?.features)
  if (requirements.length === 0) found.push('the catalogue has no requirements')

  for (const id of repeated(features.map((feature) => feature.id))) found.push(`${id}: duplicate feature`)
  for (const epic of repeated(features.map((feature) => feature.epic))) found.push(`${epic}: the epic of two features`)
  for (const feature of features) if (!/^SCRUM-\d+$/.test(feature.epic)) found.push(`${feature.id}: "epic" must be a Jira key`)
  for (const id of repeated(requirements.map((requirement) => requirement.id))) found.push(`${id}: duplicate ID`)

  for (const requirement of requirements) {
    const wrong = (message) => found.push(`${requirement.id ?? 'a requirement without an ID'}: ${message}`)

    for (const field of Object.keys(requirement)) if (!FIELDS.includes(field)) wrong(`unknown field "${field}"`)
    for (const field of TEXTS) {
      if (typeof requirement[field] !== 'string' || !requirement[field].trim()) wrong(`"${field}" is missing`)
    }
    if (!/^SCRUM-\d+$/.test(requirement.story)) wrong('"story" must be a Jira key')
    if (!/^SCRUM-\d+-AC\d+$/.test(requirement.id) || !requirement.id.startsWith(`${requirement.story}-`)) {
      wrong('the ID must be the story, then -AC and a number')
    }
    if (!features.some((feature) => feature.id === requirement.feature)) wrong(`unknown feature "${requirement.feature}"`)
    if (!sources.includes(requirement.source)) wrong(`unknown source "${requirement.source}"`)
    for (const field of ['verify', 'status']) {
      if (!VALUES[field].includes(requirement[field])) wrong(`"${field}" must be one of: ${VALUES[field].join(', ')}`)
    }

    const layers = list(requirement.layers)
    for (const layer of layers) if (!VALUES.layers.includes(layer)) wrong(`unknown layer "${layer}"`)
    if (requirement.verify === 'test' && layers.length === 0) wrong('a requirement verified by a test needs a layer')
    if (requirement.verify === 'review' && layers.length > 0) wrong('a requirement verified by review has no layer')
  }

  // An ID is given once: it cannot disappear, and a retired one cannot come back with another meaning.
  for (const old of list(previous?.requirements)) {
    const now = requirements.find((requirement) => requirement.id === old.id)
    if (!now) found.push(`${old.id}: removed. Set its status to retired instead`)
    else if (old.status === 'retired' && now.status !== 'retired') found.push(`${old.id}: reused after it was retired`)
  }
  return found
}
