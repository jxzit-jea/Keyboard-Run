# Testing

## Before every push
1. `powershell -ExecutionPolicy Bypass -File tools/Test-Environment.ps1` passes.
   Agent tooling changes: `npm test` in `tools/kr-mcp` (offline) and, when coordination code changed, `node tools/kr-mcp/test/live-coordination.mjs` (creates and closes [TEST] issues).
2. `rojo build default.project.json -o build/KeyboardRun.rbxlx` succeeds.
3. Your change runs in your own development place (Play Solo; for networking, *Test > Clients and Servers* with 2 players).
4. Record what you tested and the result in your dev log.

## Before merging to `develop`
- The pull request lists the tests and results.
- No new errors in the Studio Output window.
- Interface changes are reflected in [[API Contracts]].

## Before a release to `main` (project owner)
- `develop` synced into the integration place and playtested by at least two developers.
- [[Known Bugs]] has no open release blockers.
- [[Changelog]] updated.

## Automated tests
Luau unit tests go in `tests/` once gameplay starts. Framework to be chosen by the team and recorded in [[Decisions]].

Related: [[Architecture]].
