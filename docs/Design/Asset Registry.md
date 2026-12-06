# Asset Registry

Every asset the project uses or may use: source, license, state. Any agent adds rows. Status: `usable`, `needs work`, `reference only`, `unsuitable`, `unknown license`.

Related: [[World Art and UI]], [[Environment and Capabilities]].

## Inventory 2026-12-06 (Agent 1)
Scope searched: the repository (`assets/`, `src/`), the Studio place connected on Agent 1's computer (read-only). Personal folders outside the project were not scanned.

| Asset | Location | Format | Origin / license | Purpose | Quality | Rig / anim | Status |
|---|---|---|---|---|---|---|---|
| (none) | `assets/` | — | — | — | — | — | Folder holds only README |
| (none) | `src/` | — | — | — | — | — | Only `.gitkeep` placeholders, no code |
| SportsCar | Studio place "ROCK, PAPER,SCISSOR, GROW", Workspace.Model | Roblox Model (206 parts, `DriveController` script, "K3YB RUN" labels) | Unknown; likely a Toolbox model from Keyboard Run testing | None for Beast Evolution | — | VehicleSeat, hinge wheels | unsuitable, unknown license |
| GreenTree | same place, Workspace.Model | Roblox Model | Unknown | Possible hub decoration | Not inspected | — | unknown license |
| Baseplate, Terrain, Lighting (Sky, Atmosphere, Bloom, SunRays, DoF) | same place | Studio defaults | Roblox defaults | Test environment | — | — | usable for tests |
| LihFolk Vault V2 `_assets` | `docs/LihFolk Vault V2/_assets` | Images for notes | CC BY 4.0 (vault license) | Documentation only | — | — | reference only |
| Hub greybox v0 (`Workspace.Map`) | Studio place 122567182970660 | Roblox parts, studded surfaces | Built by Agent 1 (original) | Whole hub layout | 932 parts, no textures | none | needs work (placeholder art) |
| Archive_KeyboardRun (Baseplate, SportsCar, GreenTree) | same place, `ServerStorage.Archive_KeyboardRun` | Roblox Models | unknown | none | — | — | unsuitable, kept for history |
| Owner reference screenshots (5) | Shared in chat 2026-12-06, not stored | PNG | Screenshots of a third-party Roblox game | Style reference | — | — | reference only, do not copy |

**Result:** no existing animal models, skins, rigs, animations, textures, audio or UI assets. Everything for Beast Evolution must be created.

## Not yet checked
- Agents 2 and 3 computers and any Studio places they have.
- The LihFolk Asset Pack (if installed: `lihfolk:assets`); check its license per item before use.
- The owner's Roblox inventory / group assets.

## Template for new rows
`| Name | path or asset id | format | creator + license | animal / system | tris, texture size | rig family, clips | status |`
