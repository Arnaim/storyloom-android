# Milestone 0 — baseline audit and verification ledger
Read-only source inspection of main at 157a7e899e88e97a0d7e00441cafb315eeecbd26, version 1.8.0+3. Repository access via GitHub connector; full checkout unavailable (DNS/network blocked in execution container), Flutter/Dart SDK unavailable. Audit covers key files, not a complete file inventory or runtime audit. No tests were executed locally. Legacy README and progress notes are not proof of current test results.

## Observations / priority
| Priority | Evidence | Risk and planned remediation |
|---|---|---|
| P0 | lib/engine/story_engine.dart runTurn, regenerate, _saveWorldSnapshot | Input and sequence written before network; regenerate deletes successful text before replacement; snapshot errors swallowed. Atomic staged turn and idempotency (M1/M3). |
| P0 | lib/ui/player_page.dart _retryLast; lib/engine/story_engine.dart runTurn | Retrying last user message can persist a duplicate; verify retry semantics (M3). |
| P0 | lib/data/database.dart restoreWorldData, snapshots; engine _saveWorldSnapshot | Snapshot contains state/NPCs/quests/items, not all memory/knowledge/RNG; restore not complete branch state. Isolated timelines (M1/M3). |
| P0 | lib/engine/story_engine.dart runTurn settings.autoMemory gate | World analysis and updates depend on autoMemory setting and successful second call. Separate deterministic simulation from extraction (M3/M7). |
| P1 | lib/engine/memory.dart maxPinned=15, maxNpcMemoriesPerNpc=6; prompt_builder.dart 250-word summary | Recency-biased bounded memories risk losing old promises. Evidence and retrieval budget (M4). |
| P1 | lib/engine/prompt_builder.dart buildNpcs default 14, buildWorld character truncation | Cast cap and arbitrary lore/location truncation can exclude relevant knowledge. Entity/relevance budget and privacy (M4/M5). |
| P1 | lib/engine/story_engine.dart _applyRelationshipDrift | Unmentioned NPCs lose 0.5 relationship per analysis; not event-based. Replace with directional social graph (M6). |
| P1 | lib/engine/gemini_api.dart streaming retry loop | Retry can occur after chunks were yielded; client lifetime/cancel and interrupted streams need scrutiny. Typed transport and cancellation (M2). |
| P1 | lib/data/settings.dart SettingsStore | Single legacy secure-key slot; provider profiles and migration/secret handling require review (M2). |
| P1 | lib/app_state.dart, lib/ui/player_page.dart (~1521 lines) | Direct singleton DB and engine coupling, UI orchestrates send/retry; composition root, controllers and use cases (M1/M11). |
| P1 | README.md privacy statement, gemini_api.dart request construction | Local storage does not mean story text never leaves device. Accurate provider disclosure (M2/M12). |
| P1 | lib/models/scenario.dart ratingLabel, lib/engine/prompt_builder.dart ratingNote, lib/data/seed_scenarios.dart | Legacy mature audience label and individual ages must remain separate; current seeds include minors (e.g. Arcanum Academy). Adult audience choice must not change ages or imply unrestricted sexual content. Rating/age guard and safe provider outcomes (M5/M10/M11). |
| P2 | android/app/build.gradle.kts | Release currently debug-signed; distinct beta ID and production signing needed (M13/M14). |
| P2 | pubspec.yaml / README.md / PROGRESS.md | README lists 10 scenarios, progress notes 16; docs stale. pubspec aliases Quicksand/DMSans to Fredoka font. Keep themes/content as requested; reconcile later. |
| P2 | test/widget_test.dart | Smoke test only asserts root widget exists, not successful seeding/navigation. Expand actual behavioral tests. Other tests not exhaustively inventoried. |

## Preserve / reuse
- Flutter shell, theme, typography and existing artwork: preserve during engine rebuild.
- lib/data/seed_scenarios.dart, blob c3cc07220543fe0567554eae356d28eee7af69a4: immutable reference content. Existing assets/covers/, assets/branding/, assets/fonts/, lib/ui/theme.dart remain unchanged. Baseline source is pinned by commit, avoiding a duplicated seed file.
- Legacy Scenario JSON and Fork types: compatibility inputs; new versioned adapter in M1/M10.
- SQLite and secure storage: retain proven infrastructure packages, replace coupling and schemas. Provider HTTP integration concepts reusable after contract tests.
- Main branch and existing release artifacts untouched. No deletion or migration of old saved adventures; v2 separate database, side-by-side beta before user installation.

## Verification ledger
- Branch from pinned main: created.
- Review of engine, memory, prompts, database, settings, API, player/home UI, app state, scenario/model definitions, seeds, Android config, manifest of dependencies and widget test: performed via connector.
- Full checkout, complete tests inventory, dependency resolution, analyzer, Flutter tests, Android build, device testing: not verified locally.
- CI should compare preserved paths against pinned baseline, record Flutter/Dart versions, run flutter pub get, flutter analyze, flutter test and debug APK build on the development branch. Workflow results are required before calling baseline green.
- README documents Flutter 3.47+; pubspec requires Dart ^3.13.2; confirm stable SDK actually satisfies constraint, then pin verified Flutter version. Do not silently lower SDK or change dependencies to force a green result.
- M0 gate: charter + branch + module boundaries + regression fixture test + actual CI baseline evidence. If CI cannot run or fails, mark M0 verification pending; do not treat later milestones as verified.
