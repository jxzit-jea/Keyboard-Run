# Claude Code Stop hook. If project files changed on this branch but this agent has no dev log
# dated today, ask Claude (once) to write the log and update docs before stopping.
# Fails open: any error lets Claude stop normally.
try {
    $raw = [Console]::In.ReadToEnd()
    $in = $null
    if ($raw) { $in = $raw | ConvertFrom-Json }
    if ($in -and $in.stop_hook_active) { exit 0 }   # already reminded once in this stop chain

    . "$PSScriptRoot\..\common.ps1"
    $agent = Get-AgentId
    if (-not $agent) { exit 0 }

    $changed = @()
    $changed += Invoke-RepoGit diff --name-only 'origin/main...HEAD'
    $changed += Invoke-RepoGit status --porcelain | ForEach-Object { $_.Substring(3).Trim('"') }
    $work = @($changed | Where-Object { $_ -match '^(src|assets|tools|tests)/|^default\.project\.json$|^rokit\.toml$|^\.claude/' })
    if (-not $work.Count) { exit 0 }

    $today = Get-Date -Format 'yyyy-MM-dd'
    $logDir = Join-Path $script:RepoRoot "docs\Logs\Agent $agent"
    $hasLog = @(Get-ChildItem $logDir -Filter "$today*.md" -ErrorAction SilentlyContinue).Count -gt 0
    if ($hasLog) { exit 0 }

    $reason = "Project files changed on main (unpushed or uncommitted) ($($work.Count) file(s)) but docs/Logs/Agent $agent has no log for $today. " +
        "Before finishing: call the MCP tool write_development_log (fill every field), update any docs you affected " +
        "(task status on GitHub, API Contracts, Known Bugs), and release finished reservations. If this turn was only a question and no checkpoint was reached, say so and stop."
    @{ decision = 'block'; reason = $reason } | ConvertTo-Json -Compress | Write-Output
} catch { }
exit 0
