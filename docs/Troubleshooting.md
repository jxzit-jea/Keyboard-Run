# Troubleshooting

Run the full check first: `powershell -ExecutionPolicy Bypass -File tools\Test-Environment.ps1` from the repository folder. Every `FAIL` line names the problem.

## Claude Desktop does not show keyboard-run tools
1. Quit Claude Desktop completely: tray icon near the clock > **Quit**. Closing the window is not enough. Start it again.
2. Claude Desktop > Settings > Developer: `keyboard-run` should be listed as running. If it shows an error, open its log there.
3. Re-run `node tools\kr-mcp\src\install.mjs` (keeps other servers, makes a backup).
4. Microsoft Store version of Claude: the installer updates the config under `%LOCALAPPDATA%\Packages\Claude_*\LocalCache\Roaming\Claude\` as well.
5. The config stores the full path of `node.exe` and of the repository. After moving the repository folder or reinstalling Node.js, run the installer again.

## A tool answers "GitHub request failed" or "gh not found"
- Run `gh auth login` (HTTPS, authenticate Git: yes), then `gh auth setup-git`.
- Not invited yet / "Could not resolve to a Repository": accept the invitation on github.com.

## "Fetch failed"
Offline, or git has no credentials: `gh auth setup-git`. GitHub Desktop being signed in is not enough for command-line git.

## "Agent identity not set"
Run `tools\Setup-Developer.ps1` and enter the number the owner gave you, or ask Claude to call `register_agent` with your number. Each computer must use a different number.

## My clone still has the old infrastructure
Symptoms: no `tools/kr-mcp` folder, only PowerShell scripts in `tools/`, fixed agent roles in `CLAUDE.md`, static [[File Ownership]].
Cause: the clone has not fetched since collaboration v2 was merged into `develop` (2026-12-05, commit `b99a972` or later), or it is on `main` (still release 0.0.1 until the owner releases v2).
Fix: [[Onboarding]], "Updating an existing clone".

## A commit or push is refused
- "push to 'develop' refused" or "'main' refused" (pre-push guard): push your feature branch and open a pull request instead.
- "GitHub has commits you do not have": Pull first (`pull_latest_changes`, or GitHub Desktop *Pull*). Never use `--no-verify` or force.
- On `main` or `develop`: create a feature branch (`create_feature_branch`).
- "diverged": someone else pushed to your branch. Do not force. Ask Claude to explain `check_merge_conflicts`, merge by hand together with that person.
- "secret or local files": the file must never be committed (tokens, `.env`, `CLAUDE.local.md`).
- Reservation warning: another agent reserved those files. Message them before committing.

## Merge conflicts
Never resolved automatically. In GitHub Desktop, open the conflicted file, keep the right parts with the other author, mark resolved, commit. If unsure, abort the merge (GitHub Desktop > Abort merge) and message the other agent.

## Obsidian shows a stale note
Pull first (GitHub Desktop > Fetch origin > Pull, or `pull_latest_changes`). Live tasks, messages and reservations are on GitHub, not in notes.

## Roblox Studio MCP stopped working
The installer never edits other servers. Compare with the backup next to the config (`claude_desktop_config.json.bak-<date>`), and restore it if needed.

Related: [[Onboarding]], [[Agent Start Prompt]], [[Coordination]].
