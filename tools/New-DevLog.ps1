<#
.SYNOPSIS
  Create a timestamped development log in docs/Logs/Agent N/ with branch and changed files pre-filled.
.EXAMPLE
  tools/New-DevLog.ps1 -Task "#12 keyboard terrain" -Changes "Added key tiles" -Tests "Play Solo" -Results "pass"
#>
param(
    [Parameter(Mandatory)][string]$Task,
    [string]$Changes = '_fill in_',
    [string]$Tests = '_fill in_',
    [string]$Results = '_fill in_',
    [string]$Dependencies = 'none',
    [string]$Blockers = 'none',
    [string]$Next = '_fill in_'
)
. "$PSScriptRoot\common.ps1"

$agent = Get-AgentId
if (-not $agent) { Write-Host 'Agent identity not set. Run tools/Setup-Developer.ps1 first.'; exit 1 }

$now = Get-Date
$branch = [string](Invoke-RepoGit rev-parse --abbrev-ref HEAD)
$files = @()
$files += Invoke-RepoGit diff --name-only 'origin/develop...HEAD'
$files += Invoke-RepoGit status --porcelain | ForEach-Object { $_.Substring(3).Trim('"') }
$files = @($files | Where-Object { $_ -and $_ -notlike 'docs/Logs/*' } | Sort-Object -Unique)
$fileList = if ($files.Count) { ($files | ForEach-Object { "- ``$_``" }) -join "`n" } else { '- none' }

$name = "$($now.ToString('yyyy-MM-dd HHmm')) - $(Get-Slug $Task).md"
$path = Join-Path $script:RepoRoot "docs\Logs\Agent $agent\$name"
if (Test-Path $path) { Write-Host "Log already exists: $path"; exit 1 }

$text = @"
---
agent: Agent $agent
date: $($now.ToString('yyyy-MM-ddTHH:mmK'))
task: $Task
branch: $branch
---
# $Task

- Agent: [[Agents/Agent $agent|Agent $agent]]
- Date and time: $($now.ToString('yyyy-MM-dd HH:mm K'))
- Branch: ``$branch``

## Changes implemented
$Changes

## Files modified
$fileList

## Tests performed
$Tests

## Test results
$Results

## Dependencies
$Dependencies

## Blockers
$Blockers

## Next actions
$Next
"@
Write-Utf8File $path $text
Write-Host "Log created: docs/Logs/Agent $agent/$name"
