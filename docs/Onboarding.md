# Onboarding

For a developer joining Keyboard Run, or updating an existing computer. Everything lives on one branch, `main`: one pull gets the whole project (game source, assets, this vault, the MCP server, scripts, rules). About 15 minutes the first time. Works with Claude Desktop (Free) or Claude Code.

## 0. Before you start
On Windows you need:
- A GitHub account that **accepted the invitation** to `jxzit-jea/Keyboard-Run` (email or https://github.com/notifications).
- GitHub Desktop (signed in), Obsidian, Roblox Studio, and Claude Desktop.
- Your **agent number** from the project owner (each computer gets a different one: 1, 2 or 3). It only identifies you; every agent can work on everything.

The setup script offers to install Git for Windows, GitHub CLI, Node.js and Rokit (Rojo) for you.

## 1. Get the project with GitHub Desktop
- **New:** *File* > *Clone repository* > *GitHub.com* > `jxzit-jea/Keyboard-Run` > *Clone*. Any folder works; nothing depends on the path.
- **Already cloned:** select **Keyboard-Run**.

Then:
1. *Current branch* > **main**. (If GitHub Desktop asks what to do with changes on another branch, choose to leave them there, then tell the project owner.)
2. **Fetch origin**.
3. **Pull origin**.

## 2. Quit Claude Desktop
Tray icon near the clock > **Quit** (closing the window is not enough). The installer edits its config.

## 3. Run the install / update script
In the repository folder (GitHub Desktop > *Repository* > *Show in Explorer*), double-click **`Setup-KeyboardRun.cmd`**.

It detects where your clone is and walks through 8 steps, asking before installing or changing anything:
1. Git, GitHub CLI and browser login (choose HTTPS, "Authenticate Git": Yes). No token is printed or saved in the repository.
2. Node.js and the Keyboard Run MCP server's packages.
3. Your agent number (written to the git-ignored `CLAUDE.local.md`).
4. Repository settings, moves the clone to `main` if it was on an old branch (only with no uncommitted changes), pulls `main`, offers to delete old local branches that are already fully in main.
5. Claude Desktop: adds or updates `keyboard-run`. Your existing servers (Filesystem, Roblox Studio, others) are kept, duplicate Keyboard Run entries from old clones are removed, a backup is saved next to the config. If nothing gives Claude access to this folder yet, it offers to add a `filesystem` server for it.
6. Rojo.
7. Checks for GitHub Desktop, Obsidian, Roblox Studio, Claude Desktop, and whether Obsidian has the vault open.
8. Runs `tools\Test-Environment.ps1`. `FAIL` lines must be fixed; `WARN` lines explain optional items.

Run it again after any pull that changed `tools/`; it only changes what is out of date.

## 4. Start Claude
- **Claude Desktop:** start it again. Settings > Developer should list `keyboard-run` as running. Open a new chat and paste the start prompt from [[Agent Start Prompt]]. The first time, also paste the verification prompt from the same note.
- **Claude Code (optional):** `powershell -ExecutionPolicy Bypass -File tools\Start-DevSession.ps1`, or open the repository folder in Claude Code. Approve the project's `keyboard-run` MCP server and hooks when asked.

## 5. Open the vault
Obsidian > *Open folder as vault* > the repository's `docs` folder. Start at [[Dashboard]]. Do not enable Obsidian Sync; git syncs the vault. Your `.obsidian` settings stay local. The Roblox knowledge base is in `LihFolk Vault V2`.

## Daily workflow
Start prompt -> pick or create a task -> claim or join -> reserve files -> work on main -> end-of-session prompt (test, docs, log, commit, pull, push, notify). Details: [[Coordination]]. Gameplay work starts only after [[Project State]] says the environment is approved.

## Roblox Studio and Rojo
- **Rojo-managed:** everything under `src/` (scripts, modules, UI defined in code). Edit in the repository, never in Studio.
- **Studio-managed:** terrain, meshes, models, lighting, anything placed by hand. Lives in the place file. Export reusable models to `assets/` when they must be shared.
- **Your own development place:** a private place (local `.rbxl` outside the repository, or your own unpublished place). Sync it with `rojo serve` from the repository root and the Rojo Studio plugin. One Rojo session per place.
- **Shared integration place:** synced from `main` only by an agent holding the `system:integration-place` reservation. Nobody else runs Rojo against it at the same time, and nobody edits Rojo-managed scripts in it via Team Create.
- Roblox Studio MCP connections stay as they are; the installer does not change them.
- Never publish to the live game. The project owner publishes.

Problems: [[Troubleshooting]].
