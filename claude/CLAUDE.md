@RTK.md

# Engagements

Kim runs several **unrelated** engagements from this machine. They are separate clients and
separate work, and they must not be conflated:

| Engagement | Working directory |
| --- | --- |
| *****REMOVED*** Properties** — ***REMOVED***; contracted to Kim personally | `~/Documents/work/***REMOVED***-properties` |
| *****REMOVED*** Technologies** — ***REMOVED*** / ***REMOVED*** POC | `~/Documents/work/***REMOVED***-***REMOVED***-***REMOVED***` |
| *****REMOVED***** | `~/Documents/work/***REMOVED***/` |

Standing rules, in every direction:

- **Never share accounts, hosting, credentials, registries, deploy targets or SSH access
  between them.** Each has its own repository, its own hosting and its own secrets. In
  particular, the `d-launch` Vercel team is the only Vercel team on the account — it is *not*
  a default deploy target for anything else.
- **Never carry one engagement's name, domain, branding or address** into another's commits,
  deployments or client-facing documents.
- **Confidentiality runs both ways.** One client's material never enters another's repository
  or conversation.
- **When a repo, account or deploy target is ambiguous, ask** rather than infer from whatever
  happens to be configured.

Note that `~/.claude/settings.json` is user-scope and currently carries ***REMOVED*** project detail
(org, droplets, registry, SSH), so it loads into *every* project's sessions. Treat it as
***REMOVED***-specific context regardless of where it appears; it belongs in that project's own
`.claude/settings.json`.

# Environment

- Primarily uses Neovim as text editor. Factor this into editor-specific advice (LSP, linters, reload steps, plugin/config paths, keybindings); ignore it when the editor is irrelevant to the task.
- Has the Claude for Chrome extension installed and connected. Browser automation is available via the `claude-in-chrome` skill (`mcp__claude-in-chrome__*` tools) — use it to verify UI work in a real browser rather than only asserting against the DOM. Screenshots come back blank when the Chrome window is not visible/focused; ask Kim to bring it to the front instead of retrying.
