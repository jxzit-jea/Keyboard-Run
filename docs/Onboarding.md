# Onboarding

For Agent 2 and Agent 3 joining the project. Agent 1 already built the shared setup; you only configure your own computer. Time: about 20 minutes.

## 0. Before you start
You need, on Windows:
- A GitHub account that has **accepted the invitation** to `jxzit-jea/Keyboard-Run` (check your email or https://github.com/notifications).
- [GitHub Desktop](https://desktop.github.com), signed in with that account.
- [Obsidian](https://obsidian.md).
- Roblox Studio, signed in with your Roblox account.
- Claude: the desktop app (Code tab) or the Claude Code CLI.

The setup script offers to install GitHub CLI and Rokit (Rojo) for you.

## 1. Clone with GitHub Desktop
1. GitHub Desktop > *File* > *Clone repository* > *GitHub.com* tab > `jxzit-jea/Keyboard-Run`.
2. Keep the default local path (for example `Documents\GitHub\Keyboard-Run`). Click *Clone*.
3. In the branch menu, switch to `develop`.

GitHub Desktop and the command line share the same `.git` folder, so everything either one does shows up in the other.

## 2. Run the setup script
In GitHub Desktop: *Repository* > *Open in Command Prompt* (or open PowerShell in the repo folder), then:

```
powershell -ExecutionPolicy Bypass -File tools\Setup-Developer.ps1
```

It asks:
- **Which agent is this computer?** Type `2` or `3`.
- Whether to install GitHub CLI and Rokit if missing. Answer `y`.
- GitHub login in the browser (choose HTTPS, authenticate Git: yes).

It writes your identity to `CLAUDE.local.md` (never committed), sets repo-local git options, creates your local `develop`, installs the pinned Rojo, and runs the environment check. Everything should say `PASS`; `WARN` lines tell you what is still missing.

## 3. Open the vault in Obsidian
Obsidian > *Open folder as vault* > choose the repo's `docs` folder. Start at [[Dashboard]].
- Do not turn on Obsidian Sync for it. Git syncs the vault.
- Your `.obsidian` settings stay on your computer (git-ignored).
- If Obsidian asks about restricted mode, keep it on; the vault needs no community plugins.

## 4. Start Claude from the repo root
Either:
- `powershell -ExecutionPolicy Bypass -File tools\Start-DevSession.ps1` (shows status and inbox, then starts the `claude` CLI if installed), or
- Claude desktop app > *Code* > choose the repo folder.

Approve the project hooks if Claude asks. The first message from the SessionStart hook shows your agent, branch, sync status and inbox. Ask Claude: "Read the shared project state and my inbox." Do not start gameplay work until [[Project State]] says the environment is approved.

## Daily workflow
1. Start a session (step 4). Read the sync report.
2. Pick an issue labelled `agent-N`. Branch: `git switch -c aN/<issue>-<name> origin/develop` (or GitHub Desktop: *New branch* based on `develop`, named `aN/...`).
3. Work only in your paths ([[File Ownership]]).
4. Checkpoint: in Claude run `/checkpoint`. It writes your log, updates docs, commits your files and pushes.
5. Done: pull request into `develop`. Agent 1 reviews and merges.

## Messages
- Read: `tools\Get-Messages.ps1`. Send: `tools\Send-AgentMessage.ps1 -To 1 -Subject "..." -Action "..."`. Or ask Claude with `/agent-message`.
- Messages are files; the other person sees them only after you push and they fetch. Urgent: add `-AlsoIssue`.

## Roblox Studio and Rojo
- **Your own development place.** In Studio create a new Baseplate, save it as a local file (for example `Documents\KeyboardRun-dev-agentN.rbxl`, outside the repo) or publish it as a private place on your own account. Never use the integration place for development.
- Install the Rojo plugin once (Studio closed): `rojo plugin install`.
- Sync: in the repo root run `rojo serve`, then in Studio open the Rojo plugin and click *Connect*. One Rojo session per place.
- **Integration place**: owned by Agent 1, synced from `develop` by Agent 1 only, for team playtests. Others join to test but do not run Rojo against it, and nobody uses Team Create editing on it while Rojo is connected.
- Never publish to the live game. Releases are done by Agent 1 from `main`.

## Troubleshooting
- `fetch FAILED` in the report: run `gh auth login`, then `gh auth setup-git`.
- `Permission denied` / repository not found: accept the GitHub invitation.
- Identity wrong: rerun `tools\Setup-Developer.ps1`.
- Full check any time: `tools\Test-Environment.ps1`.

Back to [[Dashboard]].
