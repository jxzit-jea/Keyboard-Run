<#
.SYNOPSIS
  Write a message into another agent's inbox (docs/Messages/Agent N/). Delivered when you push.
.PARAMETER AlsoIssue
  Also open a GitHub issue labelled agent-N (use for urgent work, assignments and blockers).
.EXAMPLE
  tools/Send-AgentMessage.ps1 -To 2 -Subject "Spawn points" -Action "Expose stage spawn CFrames" -Task "#14" -Priority high
#>
param(
    [Parameter(Mandatory)][ValidateSet(1, 2, 3)][int]$To,
    [Parameter(Mandatory)][string]$Subject,
    [Parameter(Mandatory)][string]$Action,
    [string]$Task = 'none',
    [ValidateSet('low', 'normal', 'high', 'urgent')][string]$Priority = 'normal',
    [string]$Body = '',
    [switch]$AlsoIssue
)
. "$PSScriptRoot\common.ps1"

$from = Get-AgentId
if (-not $from) { Write-Host 'Agent identity not set. Run tools/Setup-Developer.ps1 first.'; exit 1 }
if ($from -eq $To) { Write-Host 'Cannot message yourself.'; exit 1 }

$now = Get-Date
$name = "$($now.ToString('yyyy-MM-dd HHmm')) - from A$from - $(Get-Slug $Subject).md"
$path = Join-Path $script:RepoRoot "docs\Messages\Agent $To\$name"
if (Test-Path $path) { Write-Host "Message already exists: $path"; exit 1 }

$issueRef = ''
if ($AlsoIssue) {
    if (-not (Test-GhReady)) { Write-Host 'gh not ready: message file written without an issue.' }
    else {
        $gh = Get-GhPath
        $labels = "agent-$To"
        if ($Priority -in 'high', 'urgent') { $labels += ',blocker' }
        $url = & $gh issue create --repo jxzit-jea/Keyboard-Run --title "[A$from to A$To] $Subject" --label $labels --body "From Agent $from to Agent $To`n`nPriority: $Priority`nTask: $Task`n`nRequested action: $Action`n`n$Body`n`nVault copy: docs/Messages/Agent $To/$name" 2>$null
        if ($LASTEXITCODE -eq 0) { $issueRef = [string]$url; Write-Host "Issue: $issueRef" } else { Write-Host 'Issue creation failed; message file still written.' }
    }
}

$text = @"
---
from: Agent $from
to: Agent $To
sent: $($now.ToString('yyyy-MM-ddTHH:mmK'))
updated: $($now.ToString('yyyy-MM-ddTHH:mmK'))
task: $Task
priority: $Priority
status: open
issue: $issueRef
---
# $Subject

**Requested action:** $Action

$Body

## Reply
_Agent $To answers here or in a new message to Agent $from, then sets status._
"@
Write-Utf8File $path $text
Write-Host "Message written: docs/Messages/Agent $To/$name"
Write-Host 'Delivery: commit and push it (tools/Sync-Work.ps1). The recipient sees it after fetching your branch or after it merges into develop.'
