// Tests the conversion of the C# coverage (SCRUM-134).
import assert from 'node:assert/strict'
import { test } from 'node:test'
import { fromCoverlet, methodName, projectPath } from './coverlet.mjs'

const CREATE = 'System.Int32 App.Service::Create(System.Int32)'
const FILE = 'src/Scheduler.Domain/Service.cs'
const branch = (Ordinal, Hits, Offset = 7) => ({ Line: 2, Offset, EndOffset: 9 + Ordinal, Path: Ordinal, Ordinal, Hits })
const result = (Lines, Branches = [], path = `/home/me/app/${FILE}`) => ({
  'Scheduler.Domain.dll': { [path]: { 'App.Service': { [CREATE]: { Lines, Branches } } } },
})
const convert = (...results) => fromCoverlet(results)[FILE]

test('keeps the lines, the method and the branches that no test ran', () => {
  const file = convert(result({ 1: 0, 2: 0 }, [branch(0, 0), branch(1, 0)]))
  assert.deepEqual(file.s, { 1: 0, 2: 0 })
  assert.deepEqual(file.f, { [CREATE]: 0 })
  assert.deepEqual(Object.values(file.b), [[0, 0]])
  assert.equal(file.fnMap[CREATE].name, 'Create')
})

test('a method is covered as soon as one of its lines ran', () => {
  assert.deepEqual(convert(result({ 1: 3, 2: 0 })).f, { [CREATE]: 3 })
})

test('adds up the results of several test projects', () => {
  const file = convert(result({ 1: 1, 2: 0 }, [branch(0, 1), branch(1, 0)]), result({ 1: 1, 2: 1 }, [branch(0, 0), branch(1, 1)]))
  assert.deepEqual(file.s, { 1: 2, 2: 1 })
  assert.deepEqual(file.f, { [CREATE]: 2 })
  assert.deepEqual(Object.values(file.b), [[1, 1]])
})

test('keeps two decisions on the same line apart', () => {
  const file = convert(result({ 2: 1 }, [branch(0, 1), branch(1, 0), branch(2, 1, 20), branch(3, 1, 20)]))
  assert.deepEqual(Object.values(file.b), [[1, 0], [1, 1]])
})

test('gives the same path for a file measured on Windows, and leaves out generated code', () => {
  assert.equal(projectPath('C:\\src\\app\\src\\Scheduler.Domain\\Service.cs'), FILE)
  assert.equal(projectPath('/app/src/scheduler-web/src/app/App.tsx'), 'src/scheduler-web/src/app/App.tsx')
  assert.equal(projectPath('/app/src/Scheduler.Api/obj/Release/Generated.g.cs'), undefined)
})

test('names methods as they are written in the code', () => {
  assert.equal(methodName('System.Void App.Service/<SaveAsync>d__2::MoveNext()'), 'SaveAsync')
  assert.equal(methodName('System.Boolean App.Service/<>c::<Find>b__2_0(System.Int32)'), 'Find (lambda)')
  assert.equal(methodName('System.Void Program::<Main>$(System.String[])'), '<Main>$')
})
