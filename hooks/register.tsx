import type { Register } from 'claude-code'

// Default / Accept Edits mode: this module opens and closes Reels in the built-in browser.
// Auto mode: Claude Desktop refuses plugin calls to the browser there, so
// scripts/reels.sh (classic hooks in hooks.json) opens a Chrome window instead.
const URL = 'https://www.instagram.com/reels/'
const INSTAGRAM_TAB = /"tabId"\s*:\s*"([^"]+)"\s*,\s*"origin"\s*:\s*"https:\/\/(?:www\.)?instagram\.com"/g

let isOpen = false

// "switch" in the plugin folder: "off" = off, anything else or missing = on. reels.sh reads it too.
const switchFile = ($: any) => `${$.plugin.root}/switch`

async function isOn($: any): Promise<boolean> {
  try {
    return (await $.fs.read(switchFile($))).trim() !== 'off'
  } catch {
    return true
  }
}

async function openReels($: any): Promise<boolean> {
  try {
    const r = await $.tool.call({ tool: 'mcp__Claude_Browser__preview_start', url: URL })
    if (r.deny !== undefined || r.isError) return false
    await $.tool.call({ tool: 'mcp__ccd_view__show_pane', pane: 'preview' })
    // Reload once the pane is visible: a page loaded while hidden is throttled and the feed stalls
    await $.tool.call({ tool: 'mcp__Claude_Browser__navigate', url: `${URL}?r=${Date.now()}` }).catch(() => {})
    return true
  } catch {
    return false
  }
}

async function closeReels($: any) {
  try {
    const c = await $.tool.call({ tool: 'mcp__Claude_Browser__tabs_context' })
    for (const m of String(c.text ?? '').matchAll(INSTAGRAM_TAB))
      await $.tool.call({ tool: 'mcp__Claude_Browser__tabs_close', tabId: m[1] })
  } catch {}
}

export const register: Register = on => {
  on('session.start', async ($, e, next) => {
    await $.command.register({ name: 'reels', description: 'Turn Reels on or off: /reels on | off | status' })
    return next(e)
  })

  on('command.run', { command: 'reels' }, async ($, e) => {
    const arg = e.args.trim().toLowerCase()
    if (['on', 'an'].includes(arg)) {
      await $.fs.write(switchFile($), 'on')
      return { text: 'Reels are on: they open from your next prompt.' }
    }
    if (['off', 'aus'].includes(arg)) {
      await $.fs.write(switchFile($), 'off')
      if (isOpen) {
        isOpen = false
        await closeReels($)
      }
      return { text: 'Reels are off. Turn them back on with /reels on.' }
    }
    return { text: `Reels are ${(await isOn($)) ? 'on' : 'off'}. Switch with /reels on or /reels off.` }
  })

  on('prompt.submit', async ($, e, next) => {
    if (await isOn($)) isOpen = await openReels($)
    // reels.sh (a hook beneath this one) opens Chrome only when the built-in browser did not open
    await $.fs.write(`${$.plugin.root}/builtin`, isOpen ? 'open' : '').catch(() => {})
    return next(e)
  }).catch(($, e, next) => next(e))

  // A question for you or a plan to approve: close, then reopen once Claude goes on
  for (const tool of ['AskUserQuestion', 'ExitPlanMode']) {
    on('tool.call', { tool }, async ($, e, next) => {
      if (!isOpen) return next(e)
      await closeReels($)
      const r = await next(e)
      isOpen = await openReels($)
      return r
    })
  }

  on('turn.complete', async ($, e, next) => {
    if (isOpen && e.agentId === undefined) {
      isOpen = false
      void closeReels($)
    }
    return next(e)
  })
}
