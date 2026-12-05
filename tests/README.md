# tests

Automated and manual tests for Keyboard Run.

- Infrastructure check: `powershell -ExecutionPolicy Bypass -File tools/Test-Environment.ps1`
- Build check: `rojo build default.project.json -o build/KeyboardRun.rbxlx` (output is git-ignored)
- Luau unit tests and the Studio playtest checklist live here once gameplay starts. Process: `docs/Testing.md`.
