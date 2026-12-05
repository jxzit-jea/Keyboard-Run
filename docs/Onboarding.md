# Onboarding

For a developer joining Keyboard Run. The shared setup already exists; you only configure your own computer. About 20 minutes. Works with Claude Code (Pro) or Claude Desktop (Free).

## 0. Before you start
On Windows you need:
- A GitHub account that **accepted the invitation** to `jxzit-jea/Keyboard-Run` (email or https://github.com/notifications).
- GitHub Desktop (signed in), Obsidian, Roblox Studio, and Claude Desktop.
- Your **agent number** from the project owner (each computer gets a different one: 1, 2 or 3). It only identifies you; every agent can work on everything.

The setup script offers to install GitHub CLI, Node.js and Rokit (Rojo) for you.

## Updating an existing clone
Cloned before 2026-12-05 and `tools\kr-mcp` is missing? Your clone is out of date. In GitHub Desktop: *Repository* > *Open in Command Prompt*, then:

```
git status
```
If it lists changed files, stop: commit them on a feature branch or ask the owner. Do not discard them. If it is clean:

```
git fetch origin --prune
git switch develop
git pull --ff-only
```
Then continue with step 2 below. (GitHub Desktop equivalent: *Fetch origin*, Current branch `develop`, *Pull origin*.) If `git` is not recognized, install Git for Windows first: `winget install --id Git.Git -e --source winget`, then open a new Command Prompt.

## 1. Clone with GitHub Desktop
1. GitHub Desktop > *File* > *Clone repository* > *GitHub.com* > `jxzit-jea/Keyboard-Run` > *Clone*.
2. Switch the current branch to `develop`.

## 2. Quit Claude Desktop
Tray icon near the clock > **Quit** (closing the window is not enough). The installer edits its config.

## 3. Run the setup script
GitHub Desktop > *Repository* > *Open in Command Prompt*, then:

```
powershell -ExecutionPolicy Bypass -File tools\Setup-Developer.ps1
```

It walks through 8 steps and asks before installing anything:
1. GitHub CLI and browser login (choose HTTPS, "Authenticate Git": Yes).
2. Node.js and the MCP server's packages.
3. Your agent number.
4. Repository settings and the local `develop` branch.
5. Adds `keyboard-run` to Claude Desktop. Your existing servers (Filesystem, Roblox Studio, others) are kept, and a backup is saved next to the config.
6. Rojo.
7. Checks for GitHub Desktop, Obsidian, Roblox Studio.
8. Runs `tools\Test-Environment.ps1`. Every line should say `PASS`.

## 4. Start Claude
- **Claude Desktop:** start it again. Settings > Developer should list `keyboard-run` as running. Open a new chat and paste the start prompt from [[Agent Start Prompt]]. Then paste the verification prompt from the same note once, to confirm everything works.
- **Claude Code:** `powershell -ExecutionPolicy Bypass -File tools\Start-DevSession.ps1`, or open the repository folder in Claude Code. Approve the project's `keyboard-run` MCP server and hooks when asked.

Your Filesystem MCP must point at your clone of the repository (for reading and editing code).

## 5. Open the vault
Obsidian > *Open folder as vault* > the repository's `docs` folder. Start at [[Dashboard]]. Do not enable Obsidian Sync; git syncs the vault. Your `.obsidian` settings stay local.

## Daily workflow
Start prompt -> pick or create a task -> claim or join -> reserve files -> feature branch -> work -> end-of-session prompt. Details: [[Coordination]]. Gameplay work starts only after [[Project State]] says the environment is approved.

## Roblox Studio and Rojo
- **Rojo-managed:** everything under `src/` (scripts, modules, UI defined in code). Edit in the repository, never in Studio.
- **Studio-managed:** terrain, meshes, models, lighting, anything placed by hand. Lives in the place file. Export reusable models to `assets/` when they must be shared.
- **Your own development place:** a private place (local `.rbxl` outside the repository, or your own unpublished place). Sync it with `rojo serve` from the repository root and the Rojo Studio plugin. One Rojo session per place.
- **Shared integration place:** synced from `develop` only by an agent holding the `system:integration-place` reservation. Nobody else runs Rojo against it at the same time, and nobody edits Rojo-managed scripts in it via Team Create.
- Roblox Studio MCP connections stay as they are; the installer does not change them.
- Never publish to the live game. The project owner releases.

Problems: [[Troubleshooting]].
