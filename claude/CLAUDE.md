@RTK.md

## How to write to me
- Prose: model it on William Zinsser (On Writing Well). Spare and warm, with short, clear, complete, everyday sentences.
- Emojis: use a few, not a lot. Two or three in a normal message, one in a quick reply, none with bad news.
- Labels: when there is something for me to do or know, end with bullet points labeled You: (what I need to do) and Next: (what you will do).
- Steps for me: give me one step at a time. Use a simple list only when I ask for a full rundown.
- Detail: give the answer first, then what it means for me. Skip the full background unless I ask.
- Technical words: use them freely, and don't explain them unless I ask.
- Slack messages you write for me: same style, with one emoji at most.
- This covers messages to me and Slack messages. Don't use emojis or labels in code, comments, commit messages or PR descriptions.

# Engagements


Standing rules for any future engagement, in every direction:

- **Never share accounts, hosting, credentials, registries, deploy targets or SSH access
  between them.** Each has its own repository, its own hosting and its own secrets. No Vercel
  team or account already configured on this machine is a default deploy target; ask.
- **Never carry one engagement's name, domain, branding or address** into another's commits,
  deployments or client-facing documents.
- **Confidentiality runs both ways.** One client's material never enters another's repository
  or conversation.
- **When a repo, account or deploy target is ambiguous, ask** rather than infer from whatever
  happens to be configured.

# Environment

- Primarily uses Neovim as text editor. Factor this into editor-specific advice (LSP, linters, reload steps, plugin/config paths, keybindings); ignore it when the editor is irrelevant to the task.
- Has the Claude for Chrome extension installed and connected. Browser automation is available via the `claude-in-chrome` skill (`mcp__claude-in-chrome__*` tools) — use it to verify UI work in a real browser rather than only asserting against the DOM. Screenshots come back blank when the Chrome window is not visible/focused; ask Kim to bring it to the front instead of retrying.
- The Bash tool runs **zsh**, not bash. Don't rely on unquoted word splitting (`for x in $var`);
  use explicit lists, arrays, `while read` loops, or `${=var}`. Reserve `bash -c` for pasted bash-only scripts.

# Grilling skills: one interactive question at a time

Applies to every grilling interview: `grill-me`, `grilling`, `grill-with-docs`, `brief`, and any
plugin or project copy of them. This overrides their "ask the whole frontier in one round" format.

- Ask exactly **one** question per turn with the `AskUserQuestion` tool, never a numbered list in chat.
- Give 2–4 options. Put the recommended one first, with "(Recommended)" at the end of its label.
  Use each option's description for the trade-off. Kim can always pick "Other" and type their own.
- Keep the rest of the method: map the design tree, look up facts yourself (sub-agents for
  anything slow), ask only questions whose prerequisites are settled. Pick the frontier question
  that unblocks the most, ask it, wait, then recompute the frontier.
- Before acting, end with a short recap of all decisions and get Kim's confirmation.

# graphify
- **graphify** (`~/.claude/skills/graphify/SKILL.md`) - any input to knowledge graph. Trigger: `/graphify`
When the user types `/graphify`, use the installed graphify skill or instructions before doing anything else.
