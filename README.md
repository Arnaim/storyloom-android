# StoryYou

**Create worlds. Become anyone. Write your own story.**

StoryYou is a local-first AI storytelling app for Android. You choose a scenario,
take the role of a player, and ask your selected AI provider to narrate the next
scene. The v2 engine keeps accepted turns, world state, memory and alternate
timelines in a local SQLite database.

The `storyloom-v2` branch now opens the functional **StoryYou** interface by
default: scenario browsing, adventure entry, streaming reading, scenario authoring,
portable import/export and provider settings. M12 adds bounded checkpoint paging,
optional daily AI limits, persistent usage estimates, defensive input limits and
adventure backups. M15 prepares the **2.0.0-beta.15** Android build with fourteen rewritten
launch stories and second-edition gameplay rules, independent NPCs,
improved narration and recall, optional crafting, equipment and companions,
and a configurable reader. Artwork includes 191 installed runtime images across 14 stories, with safe fallbacks and some provisional art. The [M14 release gate](docs/storyloom-v2/M14H.md)
describes the APK artifact, signing requirements and remaining acceptance.
Physical-device and live-provider acceptance remains explicit; stable
`main` is not automatically merged. See the
[M12 implementation report](docs/storyloom-v2/MILESTONE-12.md),
[M13 beta testing report](docs/storyloom-v2/MILESTONE-13.md),
[M11 interface report](docs/storyloom-v2/MILESTONE-11.md) and
[architecture charter](docs/storyloom-v2/ARCHITECTURE.md).

## What you can do

- **Discover 14 launch stories.** Search public titles, descriptions, genres
  and tags; filter by audience and available mode. Existing historical editions
  remain available to their pinned adventures. Bundled artwork is optional;
  existing covers, branding, fonts and light/dark themes are retained.
- **Choose an experience.** Character focuses on conversation, Story supports
  scene momentum with limited background activity, and Living World gives NPCs
  more autonomous activity as committed actions advance time. Scenarios control
  which modes, commands and travel routes are available.
- **Start fresh or resume.** Select a published scenario revision and enter your
  player name for a new adventure. Existing adventures and branches retain their
  original revision, even after an author changes the scenario. Opening a screen
  does not generate a scene or advance time.
- **Direct the next turn.** Use Say or Do, choose an available conversation
  partner, Continue, Wait, travel, or use authored RPG checks, items, recipes,
  equipment and available companion agreements. Generate
  the opening only when you press **Begin story**.
- **Read streamed narration with clear save boundaries.** Streaming text is a
  provisional draft. Only a successful, validated commit becomes a saved scene.
  Cancel an unfinished request or explicitly retry an eligible failed, cancelled
  or interrupted request with its original action and model settings.
- **Explore alternate timelines.** Inspect earlier checkpoints, fork locally,
  or regenerate into a new branch. Checkpoints load in pages of 40; paging leaves
  the scene you are reading in place. The original scene remains available.
- **Inspect what your player knows.** World, cast and memory views show scoped
  information and distinguish reports from observations. Complete internal state
  requires an explicit spoiler-diagnostics action.
- **Create and revise scenarios.** Save incomplete drafts, edit characters and
  places with stable identities, attach artwork, validate and publish immutable
  revisions. Built-ins are edited by making a separate copy. Detailed mode,
  world, narrative, social and RPG rules use the Advanced structured-source editor.
- **Import and export scenario packages.** Preview a selected file before
  confirming import; conflicting identities can become separate copies. Export
  the exact reviewed revision with its attached artwork. Packages contain
  authored story material and may include spoilers.
- **Back up an adventure with every branch.** Choose **Adventure backups** in
  the library, save a file, or review a selected backup before confirming restore
  as a separate adventure. Scenario content, attached artwork and accepted
  history are included. Conflicting immutable content stops the whole restore.
- **Set optional daily AI limits.** Settings distinguish conservative reserved
  attempts/tokens from usage reported by the provider. Reading, restoring and
  local simulation make no AI request.

The v2 reader uses the engine's independent character knowledge, directional
relationships, local memory retrieval, deterministic world simulation and optional
RPG rules. NPC updates do not make separate AI calls.

## Start using v2

1. Open **Settings**, choose a provider, and enter a model ID or explicitly fetch
   its model list. Enter a key where required and save. An optional connection
   test may consume provider quota.
2. Open **Discover**, choose a scenario, review its revision, public synopsis and
   available modes, and enter your player name. Mature scenarios require explicit
   adult-audience opt-in.
3. Choose **Start a new adventure**, then **Begin story** when you want the
   provider to generate the opening.
4. Return through **Adventures** to resume a saved timeline. Reading saved scenes
   does not make a new provider request.

Browsing, saved reading, draft editing, scenario transfer and checkpoint forks
use local data. AI generation requires a reachable selected provider. Local-first
storage does not mean offline AI.

## Providers and generation settings

The v2 gateway supports **OpenRouter, Google Gemini, Groq, DeepSeek**, and an
explicitly configured **OpenAI-compatible custom endpoint**. Model discovery is
optional; manual model IDs remain supported. Availability, pricing and quota are
controlled by the provider, so the app does not promise a fixed model list or
unlimited free usage.

OpenRouter's free-only option requires `openrouter/free` or an ID ending in
`:free`; provider rate limits still apply. The app does not silently switch
providers or choose a paid model after failure.

Settings include appearance, temperature, context/output budgets, model
capabilities and optional observation extraction. Extraction is off by default;
enabling it permits one additional batched AI call after narration. Local token
estimates may differ from provider accounting.

Daily limits default to off (`0`) and reset by UTC day. Every generation reserves
its maximum permitted attempts and estimated input plus maximum output before
sending. Model discovery reserves up to ten page attempts. Failed, cancelled or
interrupted work retains its reservation; actual provider charges may differ.
Provider-reported counts remain separate, and missing counts are shown as
unknown. Provider cooldowns persist across app restarts and model changes on the
same endpoint. These local limits do not change a provider's own quota or billing.

## Privacy, audience and preservation

**Story data is stored on the device; relevant context is sent to your chosen AI
provider when you request generation.** There is no compulsory StoryYou account,
backend or cloud sync. Model fetching and connection testing are explicit network
actions. A connection test sends a short test prompt, not an adventure.

API keys use secure storage in a v2 namespace bound to provider profile and
endpoint. They are separate from ordinary preferences and excluded from scenario
packages, prompts and product error messages. Custom endpoints require explicit
trust. Authenticated remote requests require HTTPS; an unauthenticated loopback
endpoint is the transport exception.

Android configuration excludes app data from automatic cloud backup and device
transfer, including the v2 database and credentials. Explicit adventure backups
are unencrypted files and can contain private story text and spoilers; choose a
private destination. They exclude API keys, provider settings, usage history,
unfinished requests and creator drafts. Native platform behavior is part of M13.

Public scenario and cast views do not render raw NPC secrets or hidden rulebooks.
Authors control the prose they mark public. Scenario editing, exports and revealed
diagnostics may include secrets and future outcomes; they are not spoiler-free
player handouts.

**Mature / 18+ is an audience rating, not a character-age override.** Individual
ages are retained. Mature adventures require explicit opt-in and remain subject
to the selected provider's content rules. There is no unrestricted-generation or
safeguard-bypass promise.

V2 uses `storyloom_v2.db` and Android application ID
`io.storyyou.app`, with the launcher label **StoryYou**. Its installed
app sandbox is separate from v1 and the earlier v2 preview. Export adventures before removing either older app; private app data and API keys do not migrate automatically. The default v2 path neither opens nor migrates
v1 adventures or credentials. The legacy source entry point is retained as `lib/main_legacy.dart` for historical compatibility.
A standalone legacy **scenario JSON** import creates a custom v2 scenario; it is
not adventure migration. Adventure backup/restore supports v2 adventures only.

## Build and verification

The branch workflow pins Flutter **3.50.4** and JDK **17**. Dart must satisfy
[pubspec.yaml](pubspec.yaml). Android compile/target SDK is 36; minimum SDK follows
the Flutter build configuration (API **24** for this beta). The M13 workflow runs
real Android storage/transport integration targets on API 24 and 35, and drives
the system document picker for native save/reopen checks. Results belong to the
exact commit's Actions run; test source alone does not establish a passing device.

```bash
git clone --branch storyloom-v2 https://github.com/Arnaim/storyloom-android.git
cd storyloom-android
flutter pub get
flutter run
```

Build a development APK with `flutter build apk --debug`; its usual output is
`build/app/outputs/flutter-apk/app-debug.apk`. The release build configuration
still uses debug signing and is not a signed distribution release.

The workflow uploads **StoryYou_M15_beta.apk** with its version, application
ID, native ABIs, SHA-256 digest and signing-certificate fingerprint in a build
receipt. It retains those beta artifacts for fourteen days. Use the delivered
copy and [device checklist](docs/storyloom-v2/M15-DEVICE-CHECKLIST.md) for phone
acceptance. A later debug or production build may use a different signing key;
privately export adventures before changing builds and report installation
conflicts instead of clearing app data.

The [v2 workflow](.github/workflows/storyloom-v2-ci.yml) checks preservation of
seed stories and visual assets, runs analysis and tests, builds the Android debug
APK, and inspects its separate app identity and compiled Android privacy-policy
resources. Its additional native jobs exercise real Android plugins and loopback
HTTP, without external provider credentials. Actual results are commit-specific;
the commands below do not imply that a particular build has passed.

```bash
flutter analyze --no-fatal-infos
flutter analyze --fatal-infos lib/v2
flutter analyze --fatal-infos test/v2
flutter test
flutter build apk --debug
```

## Code and roadmap

| Location | Purpose |
| --- | --- |
| `lib/main.dart`, `lib/app.dart` | Default v2 entry point, session lifecycle and app shell |
| `lib/v2/domain` | Immutable state, commands, policies, reducers and scenario formats |
| `lib/v2/application` | Transactional turns, context, memory and application ports |
| `lib/v2/infrastructure` | SQLite, provider transports, preferences and secure credentials |
| `lib/v2/presentation` | Library, scenario entry, reader, settings, editor and transfer UI |
| `lib/v2/composition` | One runtime owner, startup recovery and adapter injection |
| `test/v2` | Domain, repository, controller, widget and integration coverage |
| `integration_test/` | Real Android plugin, socket and document-picker acceptance targets |
| `tool/` | Emulator-only native UI driver and beta APK receipt preparation |
| `lib/main_legacy.dart`, `lib/legacy_app.dart` | Preserved legacy source entry point |
| `lib/ui/theme.dart`, `assets/` | Preserved visual identity |

The [module README](lib/v2/README.md) describes dependency boundaries. Historical
reports live in [docs/storyloom-v2](docs/storyloom-v2/), and
[PROGRESS.md](PROGRESS.md) retains the legacy development history. M15 integrates the complete audited runtime-art collection and new StoryYou branding. The verified testing release precedes promotion to main; physical device and live-provider acceptance remain explicit.
