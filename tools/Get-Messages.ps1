<#
.SYNOPSIS
  Show open messages in this agent's inbox and open GitHub issues labelled agent-N.
.PARAMETER SetStatus
  With -File: change a message's status (acknowledged, done, rejected). Only for your own inbox.
.EXAMPLE
  tools/Get-Messages.ps1
  tools/Get-Messages.ps1 -File "2026-12-05 1400 - from A2 - terrain-size.md" -SetStatus done
#>
param([string]$File, [ValidateSet('acknowledged', 'done', 'rejected')][string]$SetStatus, [switch]$NoFetch)
. "$PSScriptRoot\common.ps1"

$agent = Get-AgentId
if (-not $agent) { Write-Host 'Agent identity not set. Run tools/Setup-Developer.ps1 first.'; exit 1 }

if ($SetStatus) {
    $path = Join-Path $script:RepoRoot "docs\Messages\Agent $agent\$File"
    if (-not $File -or -not (Test-Path $path)) { Write-Host "Message not found in your inbox: $File"; exit 1 }
    $t = Get-Content $path -Raw
    $t = [regex]::Replace($t, '(?m)^status:.*$', "status: $SetStatus", 1)
    $t = [regex]::Replace($t, '(?m)^updated:.*$', "updated: $(Get-Date -Format 'yyyy-MM-ddTHH:mmK')", 1)
    Write-Utf8File $path $t
    Write-Host "Status of '$File' set to $SetStatus. Commit it with your next checkpoint."
    exit 0
}

if (-not $NoFetch) {
    $s = Get-SyncStatus
    if ($s.BehindDevelop -gt 0) {
        Write-Host "Note: origin/develop has $($s.BehindDevelop) commit(s) not in your branch; messages sent there are not visible until you update."
    }
}

$msgs = @(Get-OpenMessages $agent)
Write-Host "Inbox Agent ${agent}: $($msgs.Count) open message(s)"
foreach ($m in $msgs) { Write-Host "  [$($m.Priority)] $($m.File)  (from $($m.From), status $($m.Status), task $($m.Task))" }

$issues = Get-AgentIssues $agent
if ($null -eq $issues) { Write-Host 'GitHub issues: unavailable (gh missing or not logged in).' }
else {
    $issues = @($issues)
    Write-Host "GitHub issues labelled agent-${agent}: $($issues.Count) open"
    foreach ($i in $issues) { Write-Host "  #$($i.number) $($i.title)" }
}
