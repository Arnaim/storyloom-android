# Storyloom v2 module root

This is the boundary for the incremental rebuild. M1–M9 now provide the core
storage, AI gateway, transactional turns, memory, character and relationship
engines, living world scheduler, narrative director, distinct experience-mode
policies and optional authored RPG mechanics. See each milestone
report for verification evidence and limits. Legacy screens still use the
existing engine until the later UI integration gate.

```
lib/v2/
  domain/           immutable entities, commands, events, policies, reducers
  application/      use cases, turn orchestrator, ports, context and simulation coordination
  infrastructure/  sqlite repositories, scenario adapter, secure store, AI transports
  presentation/    reader/controllers, settings, world and timeline views
  composition/      dependency injection and mode configuration
test/v2/            deterministic domain, port contract, repository and integration tests
```

Dependency rule: domain depends only on Dart; application imports domain and defines ports; infrastructure and presentation import application/domain; composition wires implementations. No domain/application imports from Flutter UI, legacy singleton DB, provider SDKs or concrete network clients. Legacy content adapter is the only intended boundary to legacy seed format. Each module must have independent tests before switching existing UI.

See [architecture charter](../../docs/storyloom-v2/ARCHITECTURE.md) and [audit](../../docs/storyloom-v2/BASELINE-AUDIT.md).
