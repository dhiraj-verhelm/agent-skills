import { atom, read, update } from 'claude-code'
import type { Register } from 'claude-code'

import type { Snapshot } from '../types'
import { allocate, formatTokens, levelColor } from './layout'

const snapshot = atom({ plugin: 'context-bar', key: 'snapshot' } as const, null)
const isOn = atom({ plugin: 'context-bar', key: 'isOn' } as const, true)

const GLYPH = { used: '█', buffer: '▒', free: '░', deferred: '' } as const

// Buffer is reserved headroom (autocompact), not content: give it its own colour so it can't pass for a used row.
const BUFFER_COLOR = 'cyan'

// eslint-disable-next-line @typescript-eslint/no-explicit-any
// Best-effort: a failed read leaves the last bar showing. It must never throw
// out of prompt.submit, where an error would get in the way of sending a prompt.
async function refresh($: any) {
  try {
    await draw($)
  } catch {
    // keep the previous snapshot
  }
}

// eslint-disable-next-line @typescript-eslint/no-explicit-any
async function draw($: any) {
  const { context } = await $.session.usage({ breakdown: 'summary' })
  const b = context.breakdown
  if (!b) return
  const next: Snapshot = {
    rows: b.categories.map((c: any) => ({
      name: c.name,
      tokens: c.tokens,
      color: c.color,
      kind: c.kind,
    })),
    total: b.totalTokens,
    max: b.rawMaxTokens,
    percent: b.percentage,
  }
  await update($, snapshot, () => next)
}

export const register: Register = on => {
  on('session.start', async ($, e, next) => {
    await $.command.register({
      name: 'context-bar',
      description: 'Toggle the stacked context-window bar above the prompt',
    })
    await refresh($)
    return next(e)
  })

  on('command.run', { command: 'context-bar' }, async $ => {
    const was = await read($, isOn)
    await update($, isOn, () => !was)
    if (!was) await refresh($)
    return { text: `Context bar ${was ? 'hidden' : 'shown'}.` }
  })

  on('prompt.submit', async ($, e, next) => {
    await refresh($)
    return next(e)
  })

  on('turn.complete', async ($, e, next) => {
    await refresh($)
    return next(e)
  })

  on('ui.render', { component: 'AbovePrompt' }, async ($, e, next) => {
    const snap = await read($, snapshot)
    if (e.props.hasSurvey || !(await read($, isOn)) || snap === null) return next(e)

    const { Box, Text } = $.ui.resolve(e)
    const shown = snap.rows.filter(r => r.kind !== 'deferred')
    const cells = allocate(shown, Math.max(10, e.props.bodyColumns))
    const legend = shown.filter(r => (r.kind === 'used' || r.kind === 'buffer') && r.tokens > 0)
    const colorOf = (r: { kind: string; color: string }) => (r.kind === 'buffer' ? BUFFER_COLOR : r.color)

    const width = Math.max(10, e.props.bodyColumns)
    const legendText = legend.map(r => `■ ${r.name} ${formatTokens(r.tokens)}`).join('  ')
    const pad = ' '.repeat(Math.max(0, width - legendText.length - 1))

    return (
      <Box key="context-bar" flexDirection="column">
        <Text>
          {shown.map((r, i) =>
            cells[i] > 0 ? (
              <Text color={colorOf(r)} dimColor={r.kind === 'free'}>
                {GLYPH[r.kind].repeat(cells[i])}
              </Text>
            ) : null,
          )}
        </Text>
        <Box>
          <Text color={levelColor(snap.percent)} dimColor={levelColor(snap.percent) === undefined} bold={levelColor(snap.percent) !== undefined}>
            {formatTokens(snap.total)}/{formatTokens(snap.max)} ({Math.round(snap.percent)}%)
          </Text>
          <Box position="absolute" top={0} left={0} display="none" hover={{ display: 'flex' }}>
            <Text wrap="truncate">
              {legend.map(r => (
                <Text>
                  <Text color={colorOf(r)}>{r.kind === 'buffer' ? '▒' : '■'}</Text>
                  <Text> {r.name} {formatTokens(r.tokens)}  </Text>
                </Text>
              ))}
              {pad}
            </Text>
          </Box>
        </Box>
      </Box>
    )
  })
}
