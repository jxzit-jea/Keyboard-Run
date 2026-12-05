# API Contracts

Interfaces one system provides and others use. A contract must be **agreed** by every agent building on it before either side builds against it. Any agent may propose one.

## How to change a contract
1. Provider adds or edits an entry with status `proposed`.
2. Provider messages every consumer (`send_agent_message`, kind `architecture` or `dependency`).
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
_None yet._ All remotes are declared in `src/shared/Net/` ([[Architecture#Runtime rules]]); any agent may add one after agreement.

## Module interfaces
_None yet._

## Asset IDs
_None yet._

Related: [[Architecture]], [[Decisions]].
