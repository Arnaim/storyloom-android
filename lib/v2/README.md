# Storyloom v2 module root

The default application on `storyloom-v2` now uses this engine and its functional
M11 presentation layer. M1–M10 supply immutable state, isolated timelines,
transactional generation, local memory, characters and relationships, the bounded
world scheduler, narrative direction, experience/RPG policies, creator drafts and
portable scenario transfer. M11 connects those services to the library, scenario
entry, reader, settings, creator and import/export screens.

| Directory | Responsibility |
| --- | --- |
| `domain/` | Pure Dart immutable entities, commands, events, policies, reducers and scenario formats |
| `application/` | Ports, turn orchestration, context, local engine coordination and authoring use cases |
| `infrastructure/` | SQLite, legacy scenario adapter, secure storage, preferences and provider transports |
| `presentation/` | Session, library, scenario entry, reader/controller, scoped views, settings, editor and transfer UI |
| `composition/` | Adapter injection, runtime ownership and presentation bootstrap |
| `test/v2/` at repository root | Domain, port, repository, controller, widget and integration tests |

Domain depends only on Dart. Application imports domain and defines ports.
Infrastructure and presentation consume those contracts; composition chooses
concrete implementations. Domain/application code does not import Flutter UI,
the legacy singleton database, provider SDKs or concrete network clients.

`StoryloomApp` owns one `StoryloomSession`. Bootstrap creates one
`StoryloomRuntime`, installs the frozen catalog, recovers interrupted requests,
and loads settings and library data. The session exposes catalog, drafts,
creator, transfers, timelines, journal, engine and gateway ports to screens.
Screen refreshes and navigation never start a turn. Streamed text stays
provisional until commit, and an eligible exact retry preserves the journaled
intent. A checkpoint fork is local; regeneration creates a separate branch and
preserves the accepted source timeline.

Ordinary previews and reader panels use public metadata or player-scoped views.
Complete scenario/state inspection requires the spoiler diagnostic action.
Creator documents and exported scenario packages intentionally contain authored
secrets; they do not contain adventure history, provider settings or credentials.
Keys are held separately in provider/endpoint-bound secure storage.

The v2 database is `storyloom_v2.db`; its Android ID is
`io.storyloom.storyloom.v2`. The default v2 entry point does not open the v1
database or migrate v1 adventures. The original source root remains available
through `lib/main_legacy.dart` and `lib/legacy_app.dart`. Existing sixteen-story
source, themes, artwork, branding and fonts remain preserved.

See the [architecture charter](../../docs/storyloom-v2/ARCHITECTURE.md),
[baseline audit](../../docs/storyloom-v2/BASELINE-AUDIT.md),
[M10 authoring/transfer contract](../../docs/storyloom-v2/MILESTONE-10.md), and
[M11 UI contract](../../docs/storyloom-v2/MILESTONE-11.md). Historical reports
record their own milestone; M11 supersedes their earlier presentation-pending
notes. Verification remains tied to actual local and commit-specific CI results.
Next is M12 performance, quota, security and backups; native device acceptance is
M13, with main merge and signed release held for M14. M15 follows that release
and recreates all 16 built-in stories. Preserve the existing story content
through M14; the deliberate content rebuild is scheduled for M15.
