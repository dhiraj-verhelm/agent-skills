import { test, expect } from 'claude-code/testing'
import { allocate, levelColor } from './layout'

const row = (tokens: number) => ({ name: 'x', tokens, color: 'c', kind: 'used' as const })

test('cells always sum to the width', () => {
  for (const w of [10, 37, 80, 120]) {
    const cells = allocate([row(8000), row(1200), row(30), row(150000)], w)
    expect(cells.reduce((a, b) => a + b, 0)).toBe(w)
  }
})

test('a tiny non-empty row still gets one cell, an empty row none', () => {
  const cells = allocate([row(1), row(0), row(100000)], 40)
  expect(cells[0]).toBe(1)
  expect(cells[1]).toBe(0)
})

test('totals colour thresholds', () => {
  expect(levelColor(39.9)).toBe(undefined)
  expect(levelColor(40)).toBe('yellow')
  expect(levelColor(59.9)).toBe('yellow')
  expect(levelColor(60)).toBe('red')
})
