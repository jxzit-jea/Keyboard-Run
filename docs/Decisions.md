# Decisions

Append-only decision log. Any agent may record a decision the team agreed on; owner decisions marked as such. Newest last.

## D-001 Branch model (2026-12-05)
_Superseded by D-014 (single branch `main`)._
`main` = stable releases only. `develop` = integration. All work on feature branches `aN/<issue>-<name>` from `develop`, merged by pull request. No direct commits to `main` or `develop`, no force-push.

## D-002 Toolchain (2026-12-05)
Rojo 7.7.1 pinned with Rokit in `rokit.toml`. Every developer runs the same version.

## D-003 Communication (2026-12-05)
Separate Claude sessions cannot talk to each other. Agents communicate asynchronously:
- GitHub Issues for tasks, assignments, urgent coordination and blockers.
- Message files in `docs/Messages/Agent N/` for persistent technical messages.
Both arrive only through `git push` and `git fetch`.

## D-004 Shared vault (2026-12-05)
The Obsidian vault is the `docs/` folder, synced by Git. No Obsidian Sync. `.obsidian/` stays local and ignored.

## D-005 Places (2026-12-05)
One shared integration place synced from `develop` (superseded by D-011). Each developer uses a private development place. One Rojo session per place.

## D-006 Agent identity (2026-12-05)
Identity lives in git-ignored `CLAUDE.local.md` (`agent: N`), written by `tools/Setup-Developer.ps1`. Shared `CLAUDE.md` is identical on all machines.

## D-007 No server-side branch protection (2026-12-05)
_Branch rules here are historical; superseded by D-014 (single branch `main`)._
GitHub rulesets and branch protection need GitHub Pro (or a public repo); the repo is private on a free plan. Protection of `main` and `develop` relies on: `tools/Sync-Work.ps1` refusing those branches and force-push, Claude permission deny rules in `.claude/settings.json`, and pull-request discipline. Revisit if the owner upgrades.

## D-008 General-purpose agents (2026-12-05, owner)
Replaces the permanent agent roles of the v1 setup. All three agents may work on any system. Agent numbers identify agents for logs, accountability and messages only. Ownership is temporary: reservations tied to tasks ([[File Ownership]]). The project owner keeps release, publishing and administrative authority.

## D-009 GitHub issues are the live coordination layer (2026-12-05)
Tasks, reservations, messages and sessions are GitHub issues with labels and a hidden JSON metadata block. They are central and visible without a git pull, unlike vault notes. The vault keeps lasting knowledge, logs and archived threads. Replaces the file-based inboxes.

## D-010 Keyboard Run MCP server (2026-12-05)
_Branch rules here are historical; superseded by D-014 (single branch `main`)._
Node.js server in `tools/kr-mcp/` (official MCP TypeScript SDK 1.32, zod 4), stdio transport, registered in Claude Desktop by `tools/Setup-Developer.ps1` and in Claude Code by `.mcp.json`. Fixed tool set, no shell, paths limited to its own clone, GitHub through the user's own `gh` login. Replaces Sync-Work, New-DevLog, Send-AgentMessage and Get-Messages scripts (one implementation; the CLI `tools/kr-mcp/src/cli.mjs` exposes the same tools). The D-007 protections (no commits or pushes on main/develop, no force-push) are now enforced by these tools.

## D-011 Integration place access (2026-12-05)
_Branch rules here are historical; superseded by D-014 (single branch `main`)._
Any agent may sync the integration place from `develop` while holding the `system:integration-place` reservation. One Rojo session at a time.

## D-012 Advisory reservations, measured listing lag (2026-12-05)
GitHub issue listings lag 2-10 s behind writes (measured; both search and REST listing). Reservations are therefore advisory: `reserve_files` re-checks after ~12 s and warns both agents about simultaneous overlaps. Each process re-reads issues it touched in the last 2 minutes by number (consistent). Strict locking (e.g. git ref compare-and-swap) is not needed yet; revisit if overlaps cause real damage.

## D-013 Integration safety without a paid plan (2026-12-05)
_Branch rules here are historical; superseded by D-014 (single branch `main`)._
Checked 2026-12-05: branch protection and rulesets on this private personal repository return HTTP 403 ("Upgrade to GitHub Pro or make this repository public"). On a personal repository every collaborator has the same write access, so nothing on GitHub can stop a collaborator from pushing to `main` or `develop`. What the free plan gives, by layer:

| Layer | Kind | Effect | Skipped by |
|---|---|---|---|
| Collaborator access | Enforced by GitHub | Only invited accounts can push | nobody |
| `push-guard` workflow (`.github/workflows/push-guard.yml`) | Enforced detection | Every push to `main`/`develop` that is not a merged pull request, or is forced, fails the run and opens a `blocker` issue. It cannot undo or block the push | Editing the workflow in that same push (visible in history) |
| pre-push hook (`tools/git-hooks/pre-push`, installed by Setup-Developer) | Voluntary | Refuses pushes to `main`/`develop` and force pushes from git and GitHub Desktop | `git push --no-verify`, or a clone without the hook |
| keyboard-run MCP tools | Voluntary | Refuse commits on `main`/`develop`, force push, unrelated and secret files | Using git outside the tools |
| Claude Code deny rules (`.claude/settings.json`) | Voluntary | Claude Code cannot run force push, `reset --hard`, `clean -fd` | Other clients, humans |
| Pull request review | Voluntary team rule | Changes reach `develop` only after review; `main` only by the owner | Anyone with write access |

Not adopted, owner's decision: making the repository public (free enforced protection, but the unreleased game becomes public), or moving it to a free organization (Read/Triage roles and a fork workflow, still no protection on private repositories without the Team plan). Supersedes the tool list in D-007.

## D-014 Single branch: everyone works on main (2026-12-05)
Decided by the project owner. Supersedes the branch rules of D-007, D-010, D-011 and the pull-request layer of D-013.
- `main` is the only branch. `develop`, `a1/*` and test branches were merged into `main` (all useful work kept; `a1/sync-test` was a test file only) and deleted on GitHub after each tip was saved as an `archive/<branch>` tag. Nothing was force-pushed.
- Every agent commits to and pushes to `main` with the keyboard-run tools: commit only named paths, pull (fast-forward, or a merge commit after conflict prediction; never rebase, never into a dirty tree), re-test, push without force. A push behind `origin/main` is rejected by git itself.
- Conflict prevention: advisory reservations (D-012), messages, small frequent pushes, conflict prediction before every merge, unique timestamped log and message-archive files.
- Guards: pre-push hook allows only fast-forward pushes to `main` and tags; `push-guard` reports forced pushes to `main` and pushes to any other branch. Creating another branch needs the owner's written authorization.
- The owner keeps administration (settings, invites, rules) and Roblox production publishing.

## D-015 New concept: Beast Evolution (2026-12-06)
Decided by the project owner (brief given to Agent 1 on 2026-12-06). The game is now **Beast Evolution!** (provisional name): real-time multiplayer animal fighting in rings with one attack button, a server-authoritative clash rule (simultaneous valid hits cancel), four per-animal stats (Speed, Force, Health, Companionship) raised by treadmill, weights and an AFK companionship zone, server-funded fight rewards, rank, skins, rebirth after a qualifying win with every required animal, a daily wheel, a 15-minute Rampage event and global leaderboards. Keyboard Run gameplay and the short-lived Rock Paper Scissors concept ("Rock Paper Grow!") are abandoned and archived in [[Archive/Keyboard Run Gameplay]]. Repository, tools, workflow and vault stay as they are. All details in [[Game Design]] are proposals until the owner approves them; the gameplay gate in [[Project State]] still applies.

## D-016 Players are the animals (2026-12-06)
Decided by the project owner (message to Agent 1, 2026-12-06: "We are the animals, not riding them"). The player character **is** the equipped animal, everywhere: in the hub, at training machines and in the rings. No avatar with a following companion (Option A) and no riding (Option B). This is Option C of [[Animals and Training#1. Player and animal relationship]]. Consequences: one model per player; the animal rig is the character; size progression is always visible; doors, paths, camera distance and machines must fit the largest animal. Starter models: [[Animals and Training#7. Starter models (built 2026-12-06)]].

## D-017 Owner request: playable animals now (2026-12-06, gate pending)
The project owner asked Agent 1 in chat (2026-12-06) to "add the GUI now so we can be an animal". Agent 1 built that prototype (picker GUI, `ChooseAnimal` remote, animal characters; #69) on the owner's direct instruction. The gameplay gate in [[Project State]] is the owner's switch, so Agent 1 left it unchanged: the owner sets "Environment approved by project owner" to yes when gameplay work is open for all agents. Values in `src/shared/Config/` stay proposals until the owner balances them.

## D-018 Official roster, sizes, rings and unlock rules (2026-12-06, proposal, #78)
From the owner's brief of 2026-12-06. The registry `src/shared/Config/Animals.luau` holds the 14 official animals (Hamster, Penguin, Turtle, Monkey, Cheetah, Lion, Tiger, Crocodile, Bear, Bison, Elephant, Mammoth, T-Rex, Dragon). Mouse, Wolf and Gorilla stay as `Legacy = true` (hidden from menus, never rebirth-required). Size unit = RelativeSize x 2.8 studs with a per-animal Shape (height, length, width). Rings rescaled 1.8x to 72 x 72-stud canvases so two T-Rex fit. Dragon is a gamepass animal and T-Rex is undecided (gamepass or coins): both are excluded from rebirth requirements; premium animals are never required. No gamepass id or price is invented. Studio sessions get `DevUnlock` so every modelled animal can be tested; live servers equip only owned animals. Rarities, tiers, stats and prices are proposals until the owner balances them. Details: [[Animal Registry]], [[UI Design System]].

## D-019 Owner brief: HUD redesign, day/night, third-person combat (2026-12-08, gate pending, #86)
The project owner gave Agent 1 a brief in chat on 2026-12-08 ("Begin with the HUD... Do not stop after producing suggestions"): HUD redesign, graphics, a 20-minute day/night cycle, a player-controlled third-person combat camera (never top-down), attack lifecycle, clash cancellation, omnidirectional dash, stats-to-combat formulas, power-matched labelled bots and the full arena lifecycle. Agent 1 built it as a prototype on that instruction, like D-017. The gameplay gate line in [[Project State]] stays the owner's switch and is unchanged. Choices made inside the brief (all proposals in `src/shared/Config/`): Companionship has no combat effect until a benefit is approved; bot wins pay 40 % (max 12 per hour) and never count for rebirth or PvP boards; dash is allowed only from Ready (a missed attack stays punishable); no community-uploaded audio without the owner's consent (sound slots stay empty, engine sounds only). Details: [[Combat and Clash]], [[Combat Formulas]], [[Day Night Cycle]], [[UI Design System]].

Related: [[Architecture]], [[Project State]], [[Coordination]].
