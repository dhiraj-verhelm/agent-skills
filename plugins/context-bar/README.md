# context-bar

A stacked bar above the Claude Code prompt that shows how full the context window is, one colour per `/context` category, with the total underneath:

```
████████████████████▒▒▒▒░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░
100.4k/400.0k (25%)
```

- Each category (system prompt, tools, memory, messages and so on) takes its `/context` colour. The autocompact buffer is cyan so it cannot pass for used space, and free space is dimmed.
- The total is plain under 40%, yellow from 40% and red from 60%.
- Hover over the total to see each category with its token count.
- `/context-bar` hides or shows it.

It refreshes when a session starts, when you send a prompt and when a turn finishes.

## Install

```
/plugin marketplace add dhiraj-verhelm/agent-skills
/plugin install context-bar@agent-skills
```

Restart Claude Code afterwards. It needs a recent Claude Code: it uses the plugin hooks for drawing above the prompt and the session's context breakdown.

## Files

- `hooks/register.tsx`: reads the breakdown and draws the bar.
- `hooks/layout.ts`: splits the width between categories, formats token counts, picks the total's colour. Tested in `hooks/layout.test.ts`.
