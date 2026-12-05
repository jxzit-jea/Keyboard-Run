# Decisions

Append-only decision log. Agent 1 records; any agent may propose by message. Newest last.

## D-001 Branch model (2026-12-05)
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
One shared integration place synced from `develop` by Agent 1 only. Each developer uses a private development place. One Rojo session per place.

## D-006 Agent identity (2026-12-05)
Identity lives in git-ignored `CLAUDE.local.md` (`agent: N`), written by `tools/Setup-Developer.ps1`. Shared `CLAUDE.md` is identical on all machines.

## D-007 No server-side branch protection (2026-12-05)
GitHub rulesets and branch protection need GitHub Pro (or a public repo); the repo is private on a free plan. Protection of `main` and `develop` relies on: `tools/Sync-Work.ps1` refusing those branches and force-push, Claude permission deny rules in `.claude/settings.json`, and pull-request discipline. Revisit if the owner upgrades.

Related: [[Architecture]], [[Project State]].
