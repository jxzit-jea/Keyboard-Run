# Troubleshooting

Run the install / update script first: double-click `Setup-KeyboardRun.cmd` in the repository folder. It ends with `tools\Test-Environment.ps1`; every `FAIL` line names the problem.

## Claude Desktop does not show keyboard-run tools
1. Quit Claude Desktop completely: tray icon near the clock > **Quit**. Closing the window is not enough. Start it again.
2. Claude Desktop > Settings > Developer: `keyboard-run` should be listed as running. If it shows an error, open its log there.
3. Re-run `Setup-KeyboardRun.cmd` (keeps other servers, removes duplicate Keyboard Run entries, makes a backup).
4. Microsoft Store version of Claude: the installer updates the config under `%LOCALAPPDATA%\Packages\Claude_*\LocalCache\Roaming\Claude\` as well.
5. The config stores the full path of `node.exe` and of the repository. After moving the repository folder or reinstalling Node.js, run the installer again.

## A tool answers "GitHub request failed" or "gh not found"
- Run `gh auth login` (HTTPS, authenticate Git: yes), then `gh auth setup-git`.
- Not invited yet / "Could not resolve to a Repository": accept the invitation on github.com.

## "Fetch failed"
Offline, or git has no credentials: `gh auth setup-git`. GitHub Desktop being signed in is not enough for command-line git.

## "Agent identity not set"
Run `Setup-KeyboardRun.cmd` and enter the number the owner gave you, or ask Claude to call `register_agent` with your number. Each computer must use a different number.

## My clone is on develop, a feature branch, or has old infrastructure
Symptoms: GitHub Desktop shows `develop` or `aN/...`; `get_project_context` says "not main"; no `Setup-KeyboardRun.cmd` in the folder.
Cause: since 2026-12-05 everything lives on `main` ([[Decisions]] D-014). Old branches were deleted on GitHub and kept as `archive/*` tags.
Fix: GitHub Desktop > *Current branch* > `main` > *Fetch origin* > *Pull origin*, then run `Setup-KeyboardRun.cmd` (it also offers to delete old local branches already contained in main). If the old branch had uncommitted changes or commits that are not in main, the script keeps them and tells you; ask the project owner before deleting anything.

## A commit or push is refused
- "push to '<branch>' refused. Everyone works on main only" (pre-push guard): switch to main (`switch_to_main`, or GitHub Desktop > Current branch > main).
- "someone pushed first" / "GitHub has commits you do not have": pull first (`pull_latest_changes`, or GitHub Desktop *Fetch origin* then *Pull origin*), re-test, push again. Never use `--no-verify` or force.
- "Refused to commit on '<branch>'": the clone is not on main. `switch_to_main`.
- "Not updating: uncommitted tracked change(s)": commit your own files first; ask the user about files that are not yours. Never pulled into a dirty tree.
- "change the same lines" (predicted conflicts): nothing changed. Message the other author, agree the result, resolve by hand with the user.
- "secret or local files": the file must never be committed (tokens, `.env`, `CLAUDE.local.md`).
- Reservation warning: another agent reserved those files. Message them before committing.
- GitHub Desktop "Pull origin" fails with "Not possible to fast-forward": an old setting. Run `Setup-KeyboardRun.cmd` (sets `pull.rebase false`), then pull again.

## Merge conflicts
Never resolved automatically. In GitHub Desktop, open the conflicted file, keep the right parts with the other author, mark resolved, commit. If unsure, abort the merge (GitHub Desktop > Abort merge) and message the other agent.

## Obsidian shows a stale note
Pull first (GitHub Desktop > Fetch origin > Pull, or `pull_latest_changes`). Live tasks, messages and reservations are on GitHub, not in notes.

## Roblox Studio MCP stopped working
The installer never edits other servers. Compare with the backup next to the config (`claude_desktop_config.json.bak-<date>`), and restore it if needed.

## Studio MCP screenshots are black
`screen_capture` returns a black frame when the Studio viewport is hidden or minimised. Bring Studio to the front with the 3D view visible and try again. Until then, verify builds with read-only Luau audits (positions, overlaps, counts) and say in the log that nothing was checked by eye.

## A pack's meshes or model will not load through Studio MCP
Mesh ids uploaded by another creator can fail (`insert_asset` 404, `CreateMeshPartAsync` "Failed to load mesh asset"). Image ids usually load. Import the pack's GLB files with Studio's 3D Importer (or drag the `.rbxm` in) by hand; see [[Asset Registry#Packs 2026-12-06 (Agent 1)]].

Related: [[Onboarding]], [[Agent Start Prompt]], [[Coordination]].
