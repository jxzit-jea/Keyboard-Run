---
paths:
  - "src/**"
---
# Luau code rules

- New modules start with `--!strict`. Files: `.luau`. Server scripts `*.server.luau`, client scripts `*.client.luau`, modules `*.luau` (Rojo naming).
- Server-authoritative: the client never decides rewards, damage, progress or currency. Validate every remote argument (type, range, rate) on the server.
- Remotes are declared only in `src/shared/Net/` (Agent 1). Need a new remote: message Agent 1 with the payload, then record it in `docs/API Contracts.md`.
- Tunable numbers go in `src/shared/Config/<YourArea>.luau`, not inline.
- Talk to another area only through its documented module interface (`docs/API Contracts.md`).
- Disconnect connections and destroy instances you create; no unbounded tables keyed by players without cleanup on `PlayerRemoving`.
- Before pushing: `rojo build default.project.json -o build/KeyboardRun.rbxlx` must succeed.
