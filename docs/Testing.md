# Testing

## Before every push
1. `powershell -ExecutionPolicy Bypass -File tools/Test-Environment.ps1` passes.
   Agent tooling changes: `npm test` in `tools/kr-mcp` (offline) and, when coordination code changed, `node tools/kr-mcp/test/live-coordination.mjs` (creates and closes [TEST] issues).
2. `rojo build default.project.json -o build/KeyboardRun.rbxlx` succeeds.
3. Your change runs in your own development place (Play Solo; for networking, *Test > Clients and Servers* with 2 players).
4. Record what you tested and the result in your dev log.

5. If `pull_latest_changes` brought in code before your push, run steps 2-3 again.

## Every change pushed to `main`
- Your development log lists the tests and results.
- No new errors in the Studio Output window.
- Interface changes are reflected in [[API Contracts]].

## Before publishing to Roblox (project owner)
- `main` synced into the integration place and playtested by at least two developers.
- [[Known Bugs]] has no open release blockers.
- [[Changelog]] updated.

## Automated tests
Luau unit tests go in `tests/` once gameplay starts. Framework to be chosen by the team and recorded in [[Decisions]].

Related: [[Architecture]].

## Test results

### 2026-12-05 Collaboration v2 (Agent 1, #6), on Agent 1's computer
| Check | How | Result |
| --- | --- | --- |
| MCP server startup over stdio, 34 tools listed | `test/mcp-smoke.mjs` (SDK client, like Claude Desktop) | PASS |
| Invalid path rejection (`../`, absolute, `.git/`) | offline tests + smoke | PASS |
| Git status, safe fetch, feature branch, selective commit with preview, push (no force) | offline tests vs local bare remote | PASS |
| Refusal on main/develop, secret files, divergence, dirty tree, predicted conflicts | offline tests | PASS |
| Staged/worktree deletions and renames committed by path | offline tests (regression for a bug found while committing) | PASS |
| Vault writes limited to docs/, other agents' logs refused, dev log creation | offline tests | PASS |
| GitHub connectivity, tasks (create, claim, refuse claim, join, complete, release) | `test/live-coordination.mjs`, two simulated agents | PASS |
| Reservations: overlap refused, different files same feature allowed, commit warning, simultaneous race detected, release | live test | PASS |
| Messages: send, receive, reply/close, sent box, archive to vault | live test | PASS |
| Sessions / active agents | live test | PASS |
| Installer keeps Filesystem, Roblox Studio and other settings, backup, invalid JSON untouched, idempotent | `test/install.test.mjs` on config copies | PASS |
| Setup-Developer.ps1 end to end (identity 2, npm ci, git settings, develop, Rojo, verification) | throwaway clone, scripted answers, Claude Desktop step declined | PASS |
| Claude Code SessionStart and Stop hooks | run through their configured commands | PASS |
| Vault links | script over 25 notes | PASS (0 broken) |

Measured: GitHub issue listings lag 2-10 s behind writes (D-012).

### 2026-12-05 Single-branch migration (Agent 1, D-014), on Agent 1's computer
| Check | How | Result |
| --- | --- | --- |
| Offline MCP tests: main-only commit/push, 1,500-file commit, "someone pushed first" merge then push, fast-forward, dirty-tree refusal, conflict prediction with no changes, old branch refuses commit/push, switch_to_main keeps old branch, renames/deletes, installer duplicate removal and `--add-filesystem` | `npm test` in tools/kr-mcp | PASS (17/17) |
| MCP server over stdio, 33 tools, real repo on main, GitHub reachable | `test/mcp-smoke.mjs` | PASS |
| Two-agent live test: tasks, reservations, overlap, race, messages, archive, sessions, complete closes task | `test/live-coordination.mjs` | PASS (after fixing the test's step order) |
| Environment check | `tools/Test-Environment.ps1 -Live` | PASS, WARN only: old remote branches (deleted after push), Claude Desktop registration and Obsidian vault on this computer not set up yet |
| pre-push hook: main fast-forward and tags allowed; other branches, deleting main, non-fast-forward refused | `sh tools/git-hooks/pre-push` with crafted input | PASS |
| PowerShell scripts parse on 5.1, ASCII only | parser over 6 scripts | PASS |
| Rojo build | `rojo build default.project.json` | PASS |

### Still to verify on Agent 2 and Agent 3 computers
- `Setup-KeyboardRun.cmd` (Setup-Developer.ps1) with their own GitHub login and the Claude Desktop config step accepted.
- Claude Desktop (Free) loads keyboard-run next to their Filesystem and Roblox Studio servers; verification prompt from [[Agent Start Prompt]].
- A real message and task hand-off between two different people.
- Claude Code loading `.mcp.json` on Agent 1's next session (needs one approval click).
