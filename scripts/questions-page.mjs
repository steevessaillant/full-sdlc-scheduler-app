// Turns the tickets of "jira.sh questions" (standard input) into a page. Used by questions-page.sh.
import { readFileSync } from 'node:fs'

const JIRA = 'https://steevessaillant.atlassian.net/browse'
const BUILD = 'https://github.com/steevessaillant/full-sdlc-scheduler-app/actions/workflows/ai-developer.yml'
const SITE = 'https://steevessaillant.github.io/full-sdlc-scheduler-app'

const escape = (text) => text.replace(/[&<>"']/g, (char) => `&#${char.charCodeAt(0)};`.replace('&#60;', '&lt;').replace('&#62;', '&gt;'))

/** Jira's markup as plain text. The page is public, so it shows no email address. */
const plain = (text) =>
  text
    .replace(/\[([^|\]]+)\|[^\]]+\]/g, '$1')
    .replace(/\{\{|\}\}|\\(?=\W)|[`*]/g, '')
    .replace(/[\w.+-]+@[\w-]+\.[\w.]+/g, '(email)')
    .trim()

/** The numbered lines: "# text" in a Jira description, "1. text" in a comment of the pipeline. */
const numbered = (lines) => lines.map((line) => /^\s*(?:#|\d+[.)])\s+(.+)/.exec(line)?.[1]).filter(Boolean)

/** The numbered lines under "Questions for the owner", until the next title. */
function section(description) {
  const lines = description.split(/\r?\n/)
  const start = lines.findIndex((line) => /^\W*(h\d\.)?\W*Questions for the owner\W*$/.test(line))
  if (start < 0) return []
  const rest = lines.slice(start + 1)
  const end = rest.findIndex((line) => /^\s*(\*\S|h\d\.)/.test(line))
  return numbered(end < 0 ? rest : rest.slice(0, end))
}

function item(text) {
  const [question, answer] = plain(text).split(/\s*Suggested answer:\s*/i)
  return `<li>${escape(question)}${answer ? `<p><b>Suggested answer:</b> ${escape(answer)}</p>` : ''}</li>`
}

function ticket({ key, title, feature, questions }) {
  const list = questions.length ? `<ol>${questions.map(item).join('')}</ol>` : '<p>Read the question in Jira.</p>'
  return `<article><p class="feature">${escape(feature)}</p>
<h2><a href="${JIRA}/${escape(key)}">${escape(key)}</a> ${escape(plain(title))}</h2>${list}
<p class="build">All answered? <a href="${BUILD}">Build a story</a>: click <b>Run workflow</b> and type <code>${escape(key)}</code>.</p></article>`
}

const count = (number, word) => `${number} ${word}${number === 1 ? '' : 's'}`

const input = JSON.parse(readFileSync(0, 'utf8'))
const tickets = input?.map((one) => ({ ...one, questions: [...section(one.description), ...numbered(one.asked.split(/\r?\n/))] }))
const total = tickets?.reduce((sum, { questions }) => sum + Math.max(questions.length, 1), 0)

let summary
if (!tickets) summary = '<strong>Jira could not be read, so this page could not be updated.</strong> Look in Jira, or wait for the next run.'
else if (total === 0) summary = 'No open question. Nothing waits for you.'
else summary = `<strong>${count(total, 'question')} in ${count(tickets.length, 'ticket')}.</strong> Open the ticket and answer in a comment.`

console.log(`<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width">
<title>Open questions</title>
<style>
:root { color-scheme: light dark }
body { font: 16px/1.5 system-ui, sans-serif; max-width: 46rem; margin: 2rem auto; padding: 0 1rem }
h1 { margin-bottom: 0 }
h2 { font-size: 1.1rem; margin: 0 }
article { border: 1px solid #8886; border-radius: 8px; padding: 1rem; margin: 1rem 0 }
.feature, footer, time { color: light-dark(#595959, #b0b0b0); font-size: .875rem; margin: 0 }
article .build { margin: 0 }
li p { margin: 0 0 .5rem }
</style>
</head>
<body>
<h1>Open questions</h1>
<p><time>Updated ${new Date().toISOString().slice(0, 16).replace('T', ' ')} UTC</time></p>
<p>${summary}</p>
${(tickets ?? []).map(ticket).join('\n')}
<footer>Other reports: <a href="${SITE}/">tests</a> · <a href="${SITE}/cucumber/">scenarios</a> · <a href="${SITE}/coverage/">code coverage</a></footer>
</body>
</html>`)
