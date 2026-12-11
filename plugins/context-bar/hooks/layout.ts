import type { Row } from '../types'

/** Cells per row across `width`, in row order. Rows with tokens get at least one cell; the sum is exactly `width`. */
export function allocate(rows: readonly Row[], width: number): number[] {
  const total = rows.reduce((sum, r) => sum + r.tokens, 0)
  if (total <= 0 || width <= 0) return rows.map(() => 0)

  const cells = rows.map(r =>
    r.tokens > 0 ? Math.max(1, Math.round((r.tokens / total) * width)) : 0,
  )
  let drift = cells.reduce((a, b) => a + b, 0) - width
  while (drift !== 0) {
    let at = 0
    for (let i = 1; i < cells.length; i++) if (cells[i] > cells[at]) at = i
    const step = drift > 0 ? -1 : 1
    if (drift > 0 && cells[at] <= 1) break
    cells[at] += step
    drift += step
  }
  return cells
}

export function formatTokens(n: number): string {
  if (n >= 1_000_000) return `${(n / 1_000_000).toFixed(1)}M`
  if (n >= 1000) return `${(n / 1000).toFixed(1)}k`
  return String(Math.round(n))
}

/** Colour for the totals line: quiet under 40%, yellow from 40%, red from 60%. */
export function levelColor(percent: number): 'yellow' | 'red' | undefined {
  if (percent >= 60) return 'red'
  if (percent >= 40) return 'yellow'
  return undefined
}
