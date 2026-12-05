# API Contracts

Interfaces one agent provides and another uses. A contract must be **agreed** before either side builds against it. Owners: see [[File Ownership]].

## How to change a contract
1. Provider adds or edits an entry with status `proposed`.
2. Provider messages every consumer (`tools/Send-AgentMessage.ps1`, see [[Onboarding#Messages]]).
3. Consumers reply. When all agree, status becomes `agreed`, with date.
4. Breaking change to an `agreed` contract: new entry version, both sides migrate, old one marked `deprecated`.

## Entry template

```
### <Name> v1
- Provider: Agent N   Consumers: Agent M
- Status: proposed | agreed (YYYY-MM-DD) | deprecated
- Location: src/shared/...
- Signature / payload:
- Validation and limits:
- Notes:
```

## Remotes
_None yet._ All remotes are declared in `src/shared/Net/` by Agent 1 ([[Architecture#Runtime rules]]).

## Module interfaces
_None yet._

## Asset IDs
_None yet._

Related: [[Architecture]], [[Decisions]].
