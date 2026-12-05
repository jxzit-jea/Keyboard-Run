<#
.SYNOPSIS
  Verify this machine and clone are ready for Keyboard Run work. Changes nothing (it only fetches). Exit 1 on any FAIL.
.PARAMETER Live
  Also run the live two-agent coordination test on GitHub (creates [TEST] issues and closes them all).
#>
param([switch]$Live)
. "$PSScriptRoot\common.ps1"
$root = $script:RepoRoot
$script:fails = 0
function Report([string]$Level, [string]$Text) {
    if ($Level -eq 'FAIL') { $script:fails++ }
    Write-Host ("[{0}] {1}" -f $Level, $Text)
}
function Check([bool]$Ok, [string]$Text, [string]$Level = 'FAIL') { if ($Ok) { Report 'PASS' $Text } else { Report $Level $Text } }

Write-Host "Repository: $root"

# Git, remote and the single main branch
Check ([bool](Get-Command git -ErrorAction SilentlyContinue)) 'git installed'
$url = [string](Invoke-RepoGit remote get-url origin)
Check ($url -match 'github\.com[/:]jxzit-jea/Keyboard-Run(\.git)?$') "origin is jxzit-jea/Keyboard-Run ($url)"
$s = Get-SyncStatus
Check ([bool]$s.FetchOk) 'GitHub reachable and git authenticated (fetch)'
Invoke-RepoGit rev-parse --verify --quiet refs/remotes/origin/main | Out-Null
Check ($script:GitExit -eq 0) 'origin/main exists'
Check $s.OnMain "this clone is on main (now: $($s.Branch); fix: MCP tool switch_to_main or GitHub Desktop > Current branch > main)"
Check ($s.Behind -eq 0) "main is up to date with GitHub (behind: $($s.Behind); fix: GitHub Desktop Pull origin, or pull_latest_changes)" 'WARN'
if ($s.Ahead) { Report 'INFO' "$($s.Ahead) local commit(s) not pushed yet" }
$extra = @(Get-ExtraRemoteBranches)
Check ($extra.Count -eq 0) "main is the only branch on GitHub$(if ($extra.Count) { ' (others: ' + ($extra -join ', ') + ')' })" 'WARN'
Check (Test-GhReady) 'GitHub CLI installed and logged in (tasks, messages, reservations)'
Check ([string](Invoke-RepoGit config core.hooksPath) -eq 'tools/git-hooks' -and (Test-Path (Join-Path $root 'tools\git-hooks\pre-push'))) 'pre-push guard installed (core.hooksPath = tools/git-hooks; run Setup-KeyboardRun.cmd)'
Check ([string](Invoke-RepoGit config pull.ff) -ne 'only') 'pull settings allow merging main (pull.ff is not "only"; run Setup-KeyboardRun.cmd)' 'WARN'

# Identity and Claude configuration
$agent = Get-AgentId
Check ([bool]$agent) "agent identity set in CLAUDE.local.md ($agent)"
Invoke-RepoGit check-ignore -q CLAUDE.local.md | Out-Null
Check ($script:GitExit -eq 0) 'CLAUDE.local.md is git-ignored'
Check (Test-Path (Join-Path $root 'CLAUDE.md')) 'shared CLAUDE.md present'
$settings = Join-Path $root '.claude\settings.json'
$json = $null
try { $json = Get-Content $settings -Raw | ConvertFrom-Json } catch { }
Check ($null -ne $json) '.claude/settings.json is valid JSON'
Check ($null -ne $json -and $null -ne $json.hooks.SessionStart -and $null -ne $json.hooks.Stop) 'Claude Code SessionStart and Stop hooks configured'
foreach ($h in 'session-start.ps1', 'stop-check.ps1') { Check (Test-Path (Join-Path $root "tools\hooks\$h")) "hook script tools/hooks/$h" }

# Keyboard Run MCP server
$node = Get-Command node -ErrorAction SilentlyContinue
Check ([bool]$node) "Node.js installed$(if ($node) { ' (' + (& $node.Source --version) + ')' })"
Check (Test-Path (Join-Path $root 'tools\kr-mcp\node_modules\@modelcontextprotocol\sdk')) 'MCP dependencies installed (tools/kr-mcp: npm ci)'
if ($node -and (Test-Path (Join-Path $root 'tools\kr-mcp\node_modules'))) {
    $smoke = & $node.Source (Join-Path $root 'tools\kr-mcp\test\mcp-smoke.mjs') 2>&1
    $smoke | ForEach-Object { Write-Host "    $_" }
    Check ($LASTEXITCODE -eq 0) 'MCP server starts and answers (tools, git, vault, GitHub)'
}
$cfgs = @(Get-ClaudeDesktopConfigs)
$serverPath = (Join-Path $root 'tools\kr-mcp\src\server.mjs')
$krEntries = 0; $pointsHere = $false; $hasFs = $false; $hasRoblox = $false
foreach ($c in $cfgs) {
    try { $cj = Get-Content $c -Raw | ConvertFrom-Json } catch { Report 'FAIL' "Claude Desktop config is not valid JSON: $c"; continue }
    if (-not $cj.mcpServers) { continue }
    foreach ($p in $cj.mcpServers.PSObject.Properties) {
        $args_ = @($p.Value.args) -join ' '
        if ($args_ -match 'kr-mcp[\\/]src[\\/]server\.mjs') { $krEntries++; if ($args_ -like "*$serverPath*") { $pointsHere = $true } }
        if ($args_ -match 'server-filesystem' -or $p.Name -match 'filesystem') { $hasFs = $true }
        if ($p.Name -match 'roblox' -or $args_ -match 'roblox') { $hasRoblox = $true }
    }
}
Check $pointsHere 'keyboard-run registered in Claude Desktop and points to THIS clone (needed by Claude Desktop agents; run Setup-KeyboardRun.cmd)' 'WARN'
Check ($krEntries -le $cfgs.Count) "no duplicate Keyboard Run MCP entries ($krEntries entries in $($cfgs.Count) config file(s))" 'WARN'
Check $hasFs 'a Filesystem server is configured in Claude Desktop (Claude Desktop agents edit code with it)' 'WARN'
if ($hasRoblox) { Report 'PASS' 'Roblox Studio MCP entry present (kept untouched)' } else { Report 'INFO' 'No Roblox Studio MCP entry in Claude Desktop config (optional)' }

# Vault (shared Obsidian docs, tracked in git)
$notes = 'Dashboard', 'Project State', 'Game Design', 'Architecture', 'Active Tasks', 'File Ownership', 'API Contracts',
         'Decisions', 'Known Bugs', 'Testing', 'Changelog', 'Onboarding', 'Coordination', 'Agent Start Prompt', 'Troubleshooting',
         'Agents\Agent 1', 'Agents\Agent 2', 'Agents\Agent 3', 'LihFolk Vault V2\00 Start Here'
$missing = @($notes | Where-Object { -not (Test-Path (Join-Path $root "docs\$_.md")) })
Check ($missing.Count -eq 0) "vault notes present$(if ($missing.Count) { ': missing ' + ($missing -join ', ') })"
$dirs = foreach ($n in 1, 2, 3) { "docs\Logs\Agent $n"; "docs\Messages\Agent $n" }
$missingDirs = @($dirs | Where-Object { -not (Test-Path (Join-Path $root $_)) })
Check ($missingDirs.Count -eq 0) "log and message-archive folders present$(if ($missingDirs.Count) { ': missing ' + ($missingDirs -join ', ') })"
$untrackedDocs = @(Invoke-RepoGit ls-files --others --exclude-standard -- docs)
Check ($untrackedDocs.Count -eq 0) "all vault notes are tracked by git$(if ($untrackedDocs.Count) { ' (' + $untrackedDocs.Count + ' new file(s) not committed yet)' })" 'WARN'
$obs = Join-Path $env:APPDATA 'obsidian\obsidian.json'
$docsPath = Join-Path $root 'docs'
Check ((Test-Path $obs) -and ((Get-Content $obs -Raw) -match [regex]::Escape(($docsPath -replace '\\', '\\')))) "Obsidian has the vault $docsPath open (Open folder as vault, once)" 'WARN'

# Rojo
$env:Path = "$env:USERPROFILE\.rokit\bin;" + $env:Path
$want = [regex]::Match((Get-Content (Join-Path $root 'rokit.toml') -Raw), 'rojo-rbx/rojo@([\d.]+)').Groups[1].Value
$rojo = Get-Command rojo -ErrorAction SilentlyContinue
if ($rojo) {
    $have = [string](& rojo --version 2>$null)
    Check ($have -match [regex]::Escape($want)) "Rojo $want installed ($have)" 'WARN'
    $out = Join-Path $env:TEMP "keyboard-run-check-$PID.rbxlx"
    Push-Location $root; & rojo build default.project.json -o $out 2>$null | Out-Null; $code = $LASTEXITCODE; Pop-Location
    Remove-Item $out -ErrorAction SilentlyContinue
    Check ($code -eq 0) 'rojo build default.project.json succeeds'
} else { Report 'WARN' "Rojo not installed (run: rokit install). Wanted $want" }

# Safety: nothing secret or machine-specific tracked
$tracked = @(Invoke-RepoGit ls-files)
$secret = @($tracked | Where-Object { $_ -match '(^|/)(CLAUDE\.local\.md|\.env(\..*)?|.*\.(pem|key|pfx|p12|secret|cookie)|credentials.*\.json|settings\.local\.json)$' -or $_ -match '(^|/)\.obsidian/' })
Check ($secret.Count -eq 0) "no secret, local or Obsidian workspace files tracked$(if ($secret.Count) { ': ' + ($secret -join ', ') })"

if ($Live -and $node) {
    Write-Host ''; Write-Host 'Live coordination test (GitHub):'
    & $node.Source (Join-Path $root 'tools\kr-mcp\test\live-coordination.mjs') 2>&1 | ForEach-Object { Write-Host "    $_" }
    Check ($LASTEXITCODE -eq 0) 'live coordination test: tasks, reservations, messages between two agents'
}

Write-Host ''
if ($script:fails) { Write-Host "$($script:fails) check(s) failed."; exit 1 } else { Write-Host 'Environment OK.'; exit 0 }
