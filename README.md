# reels-for-claude

Opens Instagram Reels while Claude Code works on your prompt and closes them as soon as Claude is done or needs you.

- Reels open in the Claude desktop app's built-in browser pane.
- If Claude Desktop refuses the plugin the built-in browser (some versions do in auto mode), Reels open in a slim Chrome window at the right edge of your screen instead.
- When Claude asks you a question or needs a permission, Reels close and come back once Claude continues.

## Requirements

- macOS, or Windows with Git for Windows (which Claude Code on Windows needs anyway)
- Google Chrome (for the fallback window)
- Claude Code in the Claude desktop app (for the built-in browser pane)

## Install

At the prompt of a terminal Claude Code session:

```
/plugin install reels-for-claude --marketplace lennbuu/reels-for-claude
```

Answer `y` to add the marketplace, then pick the user scope.

From a shell:

```bash
claude plugin install reels-for-claude --marketplace lennbuu/reels-for-claude
```

In the desktop app: click + next to the prompt box, then Plugins, Add marketplace with `lennbuu/reels-for-claude`, then Add plugin.

### Allow the browser tools

So the plugin can open the built-in browser without asking each time, add these to `permissions.allow` in `~/.claude/settings.json`:

```json
"mcp__Claude_Browser__preview_start",
"mcp__Claude_Browser__navigate",
"mcp__Claude_Browser__tabs_context",
"mcp__Claude_Browser__tabs_close",
"mcp__ccd_view__show_pane"
```

## Usage

| Command | Effect |
|---|---|
| `/reels off` (or `/reels aus`) | Reels stop opening |
| `/reels on` (or `/reels an`) | Reels open again from the next prompt |
| `/reels` | Shows whether Reels are on or off |

The first time the Chrome window opens, log in to Instagram once. It uses its own Chrome profile (`~/.claude/reels/chrome-profile`, on Windows `%USERPROFILE%\.claude\reels\chrome-profile`), so your normal Chrome is untouched and the login is kept.

To change the window width, edit `W=500` in `scripts/reels.sh` (macOS) or `$W = 500` in `scripts/reels.ps1` (Windows).

## Known limits

- Windows support is new and not yet tested on a real Windows machine; feedback welcome.
- The fallback window needs Google Chrome.
- The Chrome window is shared: with several sessions using it, the first one to finish closes it.
- `/reels off` while the Chrome window is open takes effect once the current answer ends.

## Development

```bash
claude plugin validate .
claude plugin test .
```
