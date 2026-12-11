@RTK.md

# Engagements

@~/.claude/engagements.md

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
