<#
.SYNOPSIS
  Interactive one-time setup for a developer machine. Run from the cloned repo:
    powershell -ExecutionPolicy Bypass -File tools\Setup-Developer.ps1
  Changes only this repository (CLAUDE.local.md, repo-local git config, local develop branch)
  and installs missing tools only after you answer yes.
#>
. "$PSScriptRoot\common.ps1"
$root = $script:RepoRoot

function Confirm-Step([string]$Question) {
    $a = Read-Host "$Question [y/N]"
    return ($a -match '^(y|yes)$')
}
function Update-SessionPath {
    $env:Path = "$env:USERPROFILE\.rokit\bin;" + [Environment]::GetEnvironmentVariable('Path', 'User') + ';' + [Environment]::GetEnvironmentVariable('Path', 'Machine')
}

Write-Host '=== Keyboard Run developer setup ==='
Write-Host "Repository: $root"

# 1. Agent identity
$current = Get-AgentId
$agent = $null
while (-not $agent) {
    $prompt = 'Which agent is this computer? 1 = lead/core/server, 2 = world/monsters, 3 = UI/experience'
    if ($current) { $prompt += " (Enter keeps $current)" }
    $a = Read-Host $prompt
    if (-not $a -and $current) { $agent = $current }
    elseif ($a -match '^[123]$') { $agent = [int]$a }
    else { Write-Host 'Type 1, 2 or 3.' }
}
$roles = @{ 1 = 'core architecture, server gameplay, data saving, networking, integration, release management'
            2 = 'world design, keyboard terrain, stage generation, monsters, models, environment effects'
            3 = 'UI, training systems, client effects, audio, animations, player experience' }
$local = @"
agent: $agent

# Local agent identity (git-ignored, this computer only)
You are **Agent $agent** of Keyboard Run.
Your area: $($roles[$agent]).
Branch prefix: ``a$agent/``. GitHub label: ``agent-$agent``.
Inbox: ``docs/Messages/Agent $agent/``. Logs: ``docs/Logs/Agent $agent/``. Profile: ``docs/Agents/Agent $agent.md``.
"@
Write-Utf8File (Join-Path $root 'CLAUDE.local.md') $local
Write-Host "Saved identity: Agent $agent -> CLAUDE.local.md (not committed)."

# 2. Repo-local git settings (this repo only, not global)
Invoke-RepoGit config pull.ff only | Out-Null
Invoke-RepoGit config fetch.prune true | Out-Null
Invoke-RepoGit config push.autoSetupRemote true | Out-Null
if (-not (Invoke-RepoGit config user.name)) { $n = Read-Host 'Git user.name for commits in this repo'; if ($n) { Invoke-RepoGit config user.name $n | Out-Null } }
if (-not (Invoke-RepoGit config user.email)) { $e = Read-Host 'Git user.email (your GitHub email or noreply address)'; if ($e) { Invoke-RepoGit config user.email $e | Out-Null } }

# 3. GitHub CLI (issues, labels, pull requests, git login)
if (-not (Get-GhPath)) {
    if (Confirm-Step 'GitHub CLI (gh) is missing. Install it with winget now?') { winget install --id GitHub.cli -e --source winget; Update-SessionPath }
}
$gh = Get-GhPath
if ($gh -and -not (Test-GhReady)) {
    Write-Host 'Log in to GitHub (a browser window opens). Choose HTTPS and authenticate Git when asked.'
    & $gh auth login --hostname github.com --git-protocol https --web
}
if ($gh -and (Test-GhReady)) { & $gh auth setup-git | Out-Null; Write-Host 'GitHub CLI logged in; git uses it for credentials.' }
else { Write-Host 'WARNING: GitHub CLI not ready. Pushing from the terminal and issue checks will not work until you run: gh auth login' }

# 4. Branches
$s = Get-SyncStatus
if (-not $s.FetchOk) { Write-Host 'WARNING: git fetch failed. Check your repository invitation and GitHub login.' }
Invoke-RepoGit rev-parse --verify --quiet refs/heads/develop | Out-Null
if ($script:GitExit -ne 0) {
    Invoke-RepoGit branch --track develop origin/develop | Out-Null
    if ($script:GitExit -eq 0) { Write-Host 'Created local develop tracking origin/develop.' }
}
if ($s.Branch -eq 'main' -and $s.Dirty.Count -eq 0) { Invoke-RepoGit switch -q develop | Out-Null; Write-Host 'Switched to develop.' }

# 5. Rojo toolchain
Update-SessionPath
if (-not (Get-Command rokit -ErrorAction SilentlyContinue)) {
    if (Confirm-Step 'Rokit (installs the pinned Rojo version) is missing. Install it with winget now?') {
        winget install --id Rojo.Rokit -e --source winget; Update-SessionPath
        if (Get-Command rokit -ErrorAction SilentlyContinue) { rokit self-install; Update-SessionPath }
    }
}
if (Get-Command rokit -ErrorAction SilentlyContinue) {
    Push-Location $root; rokit install; Pop-Location
    Write-Host 'Install the Rojo Studio plugin once: run "rojo plugin install" with Studio closed.'
}

# 6. Apps the workflow expects (report only)
foreach ($app in @(@('GitHub Desktop', "$env:LOCALAPPDATA\GitHubDesktop"), @('Obsidian', "$env:LOCALAPPDATA\Programs\Obsidian"), @('Roblox Studio', "$env:LOCALAPPDATA\Roblox\Versions"))) {
    if (Test-Path $app[1]) { Write-Host "Found $($app[0])." } else { Write-Host "Missing $($app[0]); install it before working." }
}

Write-Host ''
& "$PSScriptRoot\Test-Environment.ps1"
Write-Host ''
Write-Host 'Next: open the docs folder as an Obsidian vault, then start work with:'
Write-Host '  powershell -ExecutionPolicy Bypass -File tools\Start-DevSession.ps1'
