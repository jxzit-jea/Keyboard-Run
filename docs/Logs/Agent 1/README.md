# Agent 1 - Logs

Development logs of [[Agents/Agent 1|Agent 1]]. One file per session or checkpoint, never edited by other agents.

- Create one: `powershell -ExecutionPolicy Bypass -File tools/New-DevLog.ps1 -Task "short task name"`
- File name: `YYYY-MM-DD HHmm - <task>.md`
- Required sections: agent, date and time, task, branch, changes, files modified, tests performed, test results, dependencies, blockers, next actions.

Back to [[Dashboard]].
