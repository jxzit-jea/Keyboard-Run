<#
.SYNOPSIS
  Pre-flight for a work session: identity, sync status, tasks, inbox, reservations.
  Then starts the Claude Code CLI if installed, or tells you how to start Claude Desktop.
#>
param([switch]$NoLaunch)
. "$PSScriptRoot\common.ps1"

if (-not (Get-AgentId)) { Write-Host 'Agent identity not set. Running setup first.'; & "$PSScriptRoot\Setup-Developer.ps1"; if (-not (Get-AgentId)) { exit 1 } }
$report = Invoke-KrCli @('report')
if ($report) { Write-Host $report } else { Write-Host 'MCP CLI unavailable (run tools\Setup-Developer.ps1). Git status only:'; & "$PSScriptRoot\Get-RemoteStatus.ps1" }

if ($NoLaunch) { exit 0 }
$claude = Get-Command claude -ErrorAction SilentlyContinue
Set-Location $script:RepoRoot
if ($claude) { & $claude.Source }
else {
    Write-Host ''
    Write-Host 'Claude Code CLI not found. Open Claude Desktop and paste the start prompt from docs\Agent Start Prompt.md'
}
