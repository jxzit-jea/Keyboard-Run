---
paths:
  - "src/**"
---
# Luau code rules

- New modules start with `--!strict`. Files: `.luau`. Server scripts `*.server.luau`, client scripts `*.client.luau`, modules `*.luau` (Rojo naming).
- Server-authoritative: the client never decides rewards, damage, progress or currency. Validate every remote argument (type, range, rate) on the server.
- All remotes are declared in `src/shared/Net/` and listed in `docs/API Contracts.md`. Any agent may add one: reserve `src/shared/Net/`, propose the contract, tell the other agents.
- Tunable numbers go in `src/shared/Config/<System>.luau`, not inline.
- Use another system only through its documented interface (`docs/API Contracts.md`).
- Disconnect connections and destroy instances you create; clean per-player tables on `PlayerRemoving`.
- Before pushing: `rojo build default.project.json -o build/KeyboardRun.rbxlx` must succeed.
