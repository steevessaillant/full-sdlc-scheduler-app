// Converts the C# coverage that Coverlet measured into the format of Istanbul, which makes the report.

const WHOLE_LINE = 10_000 // Coverlet knows the line, not the column

/** "src/..." for a file of this project, whatever computer measured it. Undefined for generated code. */
export function projectPath(path) {
  const normal = path.replaceAll('\\', '/')
  return normal.includes('/obj/') ? undefined : /.*(?:^|\/)(src\/scheduler[.-].*)$/i.exec(normal)?.[1]
}

/** "Create" for both "System.Void App.Service::Create(System.Int32)" and the class that runs it if it is async. */
export function methodName(signature) {
  const name = signature.slice(signature.indexOf('::') + 2).replace(/\(.*$/, '')
  const hidden = /<([^<>]+\$?)>([a-z])__/.exec(signature.slice(signature.indexOf(' ') + 1))
  if (!hidden) return name
  return hidden[2] === 'b' ? `${hidden[1]} (lambda)` : hidden[1]
}

const span = (line) => ({ start: { line, column: 0 }, end: { line, column: WHOLE_LINE } })

/** Adds up the results of several test projects. Returns Istanbul's coverage, by project path. */
export function fromCoverlet(results) {
  const files = {}
  for (const result of results) {
    for (const [fullPath, classes] of Object.values(result).flatMap(Object.entries)) {
      const path = projectPath(fullPath)
      if (!path) continue
      const file = (files[path] ??= { path, statementMap: {}, s: {}, fnMap: {}, f: {}, branchMap: {}, b: {} })
      for (const [signature, method] of Object.values(classes).flatMap(Object.entries)) addMethod(file, signature, method)
    }
  }
  return files
}

function addMethod(file, signature, { Lines, Branches }) {
  const lines = Object.entries(Lines).map(([line, hits]) => [Number(line), hits])
  if (lines.length === 0) return

  // Coverlet has no statements, so each line counts as one.
  for (const [line, hits] of lines) {
    file.statementMap[line] = span(line)
    file.s[line] = (file.s[line] ?? 0) + hits
  }

  const first = Math.min(...lines.map(([line]) => line))
  file.fnMap[signature] = { name: methodName(signature), line: first, decl: span(first), loc: span(first) }
  file.f[signature] = (file.f[signature] ?? 0) + Math.max(...lines.map(([, hits]) => hits))

  // A decision is one place in the method; each way out of it is a branch.
  for (const { Line, Offset, Ordinal, Hits } of Branches) {
    const decision = `${signature} ${Offset}`
    file.branchMap[decision] ??= { type: 'branch', line: Line, loc: span(Line), locations: [] }
    file.b[decision] ??= []
    const way = Branches.filter((other) => other.Offset === Offset && other.Ordinal < Ordinal).length
    file.branchMap[decision].locations[way] = span(Line)
    file.b[decision][way] = (file.b[decision][way] ?? 0) + Hits
  }
}
