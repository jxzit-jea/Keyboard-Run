<#
.SYNOPSIS
  Pre-flight for a work session: identity, sync status, inbox; then launches Claude Code from the repo root.
#>
param([switch]$NoLaunch)
. "$PSScriptRoot\common.ps1"

$agent = Get-AgentId
if (-not $agent) { Write-Host 'Agent identity not set. Running setup first.'; & "$PSScriptRoot\Setup-Developer.ps1"; $agent = Get-AgentId; if (-not $agent) { exit 1 } }
Write-Host "Keyboard Run - Agent $agent"
& "$PSScriptRoot\Get-RemoteStatus.ps1"
& "$PSScriptRoot\Get-Messages.ps1" -NoFetch

if ($NoLaunch) { exit 0 }
$claude = Get-Command claude -ErrorAction SilentlyContinue
Set-Location $script:RepoRoot
if ($claude) { & $claude.Source }
else {
    Write-Host ''
    Write-Host 'Claude Code CLI not found. Use the Claude desktop app: Code tab > choose this folder:'
    Write-Host "  $script:RepoRoot"
}
