<#
.SYNOPSIS
  Verify this machine and clone are ready for Keyboard Run work. Changes nothing. Exit 1 on any FAIL.
#>
. "$PSScriptRoot\common.ps1"
$root = $script:RepoRoot
$script:fails = 0
function Report([string]$Level, [string]$Text) {
    if ($Level -eq 'FAIL') { $script:fails++ }
    Write-Host ("[{0}] {1}" -f $Level, $Text)
}
function Check([bool]$Ok, [string]$Text, [string]$Level = 'FAIL') { if ($Ok) { Report 'PASS' $Text } else { Report $Level $Text } }

# Git and remote
Check ([bool](Get-Command git -ErrorAction SilentlyContinue)) 'git installed'
$url = [string](Invoke-RepoGit remote get-url origin)
Check ($url -match 'github\.com[/:]jxzit-jea/Keyboard-Run(\.git)?$') "origin is jxzit-jea/Keyboard-Run ($url)"
Invoke-RepoGit ls-remote --heads origin | Out-Null
Check ($script:GitExit -eq 0) 'GitHub reachable and git authenticated (ls-remote)'
foreach ($b in 'main', 'develop') {
    Invoke-RepoGit rev-parse --verify --quiet "refs/remotes/origin/$b" | Out-Null
    Check ($script:GitExit -eq 0) "remote branch origin/$b exists (after fetch)"
}
Check (Test-GhReady) 'GitHub CLI installed and logged in' 'WARN'

# Identity and Claude config
$agent = Get-AgentId
Check ([bool]$agent) "agent identity set in CLAUDE.local.md ($agent)"
Invoke-RepoGit check-ignore -q CLAUDE.local.md | Out-Null
Check ($script:GitExit -eq 0) 'CLAUDE.local.md is git-ignored'
Check (Test-Path (Join-Path $root 'CLAUDE.md')) 'shared CLAUDE.md present'
$settings = Join-Path $root '.claude\settings.json'
$json = $null
try { $json = Get-Content $settings -Raw | ConvertFrom-Json } catch { }
Check ($null -ne $json) '.claude/settings.json is valid JSON'
Check ($null -ne $json -and $null -ne $json.hooks.SessionStart -and $null -ne $json.hooks.Stop) 'SessionStart and Stop hooks configured'
foreach ($h in 'session-start.ps1', 'stop-check.ps1') { Check (Test-Path (Join-Path $root "tools\hooks\$h")) "hook script tools/hooks/$h" }

# Vault
$notes = 'Dashboard', 'Project State', 'Game Design', 'Architecture', 'Active Tasks', 'File Ownership', 'API Contracts',
         'Decisions', 'Known Bugs', 'Testing', 'Changelog', 'Onboarding', 'Agents\Agent 1', 'Agents\Agent 2', 'Agents\Agent 3'
$missing = @($notes | Where-Object { -not (Test-Path (Join-Path $root "docs\$_.md")) })
Check ($missing.Count -eq 0) "vault notes present$(if ($missing.Count) { ': missing ' + ($missing -join ', ') })"
$dirs = foreach ($n in 1, 2, 3) { "docs\Logs\Agent $n"; "docs\Messages\Agent $n" }
$missingDirs = @($dirs | Where-Object { -not (Test-Path (Join-Path $root $_)) })
Check ($missingDirs.Count -eq 0) "log and inbox folders present$(if ($missingDirs.Count) { ': missing ' + ($missingDirs -join ', ') })"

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

# Safety: nothing secret tracked
$tracked = @(Invoke-RepoGit ls-files)
$secret = @($tracked | Where-Object { $_ -match '(^|/)(CLAUDE\.local\.md|\.env(\..*)?|.*\.(pem|key|pfx|p12|secret|cookie)|credentials.*\.json)$' -or $_ -match '(^|/)\.obsidian/' })
Check ($secret.Count -eq 0) "no secret, local or Obsidian workspace files tracked$(if ($secret.Count) { ': ' + ($secret -join ', ') })"

Write-Host ''
if ($script:fails) { Write-Host "$($script:fails) check(s) failed."; exit 1 } else { Write-Host 'Environment OK.'; exit 0 }
