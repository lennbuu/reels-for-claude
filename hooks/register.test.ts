import { expect, test } from 'claude-code/testing'

const CONTEXT = '{"browserOpen":true,"tabs":[{"tabId":"seed","origin":"https://instagram.com","isActive":true}]}'

function engine(on: any, opts: { deny?: boolean } = {}) {
  const calls: string[] = []
  let file: string | undefined
  on('command.register', () => ({ value: { command: 'reels' } }))
  on('session.start', (_: any, e: any) => ({ cwd: e.cwd }))
  on('fs.read', () => {
    if (file === undefined) throw new Error('missing')
    return { value: file }
  })
  on('fs.write', (_: any, e: any) => {
    file = e.text ?? e.args?.[1]
    return { value: undefined }
  })
  on('prompt.submit', (_: any, e: any) => ({ text: e.text }))
  on('turn.complete', (_: any, e: any) => ({ text: e.text ?? '' }))
  on('tool.call', (_: any, e: any) => {
    calls.push(e.tool)
    if (opts.deny && e.tool.includes('preview_start')) return { deny: 'auto mode' }
    return { result: {}, text: e.tool.includes('tabs_context') ? CONTEXT : '' }
  })
  return { calls, file: () => file }
}

test('opens on prompt, closes when the turn completes', async ($, on) => {
  const { calls } = engine(on)
  await $.session.start({ cwd: '/', surface: 'desktop', isInteractive: true })
  await $.prompt.submit({ text: 'hi' })
  expect(calls).toEqual(['mcp__Claude_Browser__preview_start', 'mcp__ccd_view__show_pane'])
  await $.turn.complete({ reason: 'end_turn' } as any)
  await new Promise(r => setTimeout(r, 0))
  expect(calls.slice(2)).toEqual(['mcp__Claude_Browser__tabs_context', 'mcp__Claude_Browser__tabs_close'])
})

test('a denied open (auto mode) leaves the browser alone', async ($, on) => {
  const { calls } = engine(on, { deny: true })
  await $.prompt.submit({ text: 'hi' })
  await $.turn.complete({ reason: 'end_turn' } as any)
  expect(calls).toEqual(['mcp__Claude_Browser__preview_start'])
})

test('/reels off stops it, /reels on brings it back', async ($, on) => {
  const { calls, file } = engine(on)
  const off = await $.command.run({ command: 'reels', args: 'off' } as any)
  expect(file()).toBe('off')
  expect(JSON.stringify(off)).toContain('off')
  await $.prompt.submit({ text: 'hi' })
  expect(calls).toEqual([])
  await $.command.run({ command: 'reels', args: 'an' } as any)
  expect(file()).toBe('on')
  await $.prompt.submit({ text: 'hi' })
  expect(calls.length).toBe(2)
})
