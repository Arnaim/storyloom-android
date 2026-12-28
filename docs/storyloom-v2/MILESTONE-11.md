# Milestone 11 — functional v2 interface

M11 connects the v2 application services to the default Android app interface on
`storyloom-v2`: scenario browsing and entry, saved adventures, streaming reading,
scoped world/cast/memory panels, timelines, provider settings, creator drafts and
explicit scenario import/export. The existing sixteen seed stories, their source
and ages, theme, covers, branding and fonts remain preserved.

This is the functional UI milestone in the accepted roadmap. Actual local and
commit-specific verification results must accompany delivery. Performance, quota,
security and backups follow in M12; native beta device acceptance is M13;
main-branch merge and a signed distribution release remain M14.

## Application ownership and data boundaries

`lib/main.dart` opens `StoryloomApp`. Bootstrap creates one `StoryloomRuntime`
and one `StoryloomSession`, installs the frozen catalog, performs startup request
recovery, and loads v2 preferences and library data. Screens share application
ports instead of opening another database or constructing their own turn engine.

The database remains `storyloom_v2.db`. Android builds use application ID
`io.storyloom.storyloom.v2`, launcher label `Storyloom v2`, and a v2 version-name
suffix. The separate installed app sandbox protects an existing v1 installation.
The default v2 path does not open, overwrite or migrate the v1 adventure database
or credentials. `lib/main_legacy.dart` and `lib/legacy_app.dart` retain the legacy
source entry point for development; stable `main` remains separate.

Startup/load failures provide safe retry messages instead of raw storage or
provider errors. Interrupted requests recovered at startup are reported; entering
the library or reader never restarts them. Backgrounding cancels active story
generation. Shutdown cancels work before releasing runtime storage, and late
startup completion after shell disposal closes the unused session.

Malformed v2 preference metadata falls back to unconfigured defaults and a
nonblocking notice without overwriting the stored value or touching adventures.
Actual storage failures retain the startup retry path. Startup recovery remains
scrollable at 320 pixels wide with doubled text.

## Library and immutable scenario entry

`V2HomePage` provides Discover, Adventures and Drafts with search, responsive
controls, loading/empty/error states and nonblocking recovery notices.

Discover searches public title, description, genre and tag metadata and filters
by audience rating and allowed mode. Cards link to an exact published revision.
Adventures include primary timelines and branches; both their displayed titles
and search use the revision pinned to that adventure. Publishing a new title
cannot silently rename an existing save. Resume opens its saved timeline without
creating an adventure or calling a provider.

Drafts reopen saved authoring work. New, edit, copy, import, export and settings
actions are explicit. Built-ins offer editable copies under new custom identities,
retaining source and stable entity IDs. Custom revisions can become new editing
drafts or independent copies.

`V2ScenarioDetailPage` loads the exact selected revision, offers revision and
allowed-mode selection, and collects a player name. Start creates a fresh
adventure at revision zero and world minute zero. Character, narrative and world
initialization belongs to the first accepted turn; entry does not generate an
opening. Existing saves remain in Adventures.

| Mode | Entry explanation |
| --- | --- |
| Character | Focused conversation, with the wider world quiet |
| Story | Scene progress with light background activity and optional opportunities |
| Living World | More autonomous routines and interactions as player actions advance time |

These are the M9 policies over one engine. Authored mode availability, command
permissions, travel links and focus restrictions still govern actual actions.
The UI does not infer mechanics from prose.

Mature scenarios require an unchecked, explicit adult-audience opt-in. Selecting
another revision clears consent. The page explains that the rating does not make
individual characters adults and that generation follows the chosen provider's
content rules. Existing biographies and ages are retained.

## Reader, commits, cancellation and retry

`ReaderController` loads the selected head, immutable scenario, accepted history,
related branches and relevant request-journal entries. Loading, inspecting a
checkpoint, switching branches and opening panels are local reads. Saved narration
remains readable without a configured provider.

A fresh adventure exposes **Begin story**. Later controls include Say/Do,
confirmed conversation targets, Continue, Wait, travel and currently legal
authored RPG checks/items. Scenario policy limits the offered controls and the
application validates each submitted command again. Wait is explicit and bounded;
opening or closing a screen never advances time.

Streaming narration is visibly provisional. The reader retains its accepted
scene while the orchestrator plans, generates, validates and commits a turn.
Only successful canonical commit installs new narration, state and revision.
Failure discards the unfinished draft and retains the saved scene. Duplicate
submission is disabled while a request is active.

Cancellation requests stop the current transport through the gateway and prevent
an unfinished draft from becoming an accepted turn. Usage already incurred may
still count. If commit finished before cancellation arrived, the reader installs
that known success rather than reporting an imaginary rollback.

Eligible failed, cancelled or interrupted requests at the current head can be
retried explicitly. The reader identifies the original action and provider/model.
Retry retains the journaled request identity, expected head, action, provider
profile and generation settings; changing current settings does not rewrite that
intent. Changed heads require reloading. Navigation never automatically retries,
and provider failure does not cause silent cross-provider fallback.

The journal exposes a bounded, read-only `recentRequests` lookup for this
recovery. SQLite adds an idempotent source-history index when opening existing
schema-three databases; this does not change accepted turns or scenario data.

Timeline controls inspect historical checkpoints without changing them. **Fork**
creates an independent local timeline and needs no AI call. **Regenerate in new
branch** asks for replacement narration in a separate branch: the original turn
is preserved, and failure leaves the reader on its source. Historical reading
does not accidentally submit commands against the current head.

## Public views and explicit spoilers

Scenario preview uses the public description and explicit public cast
introductions. Raw biographies, secrets, premises, opening instructions, future
arc conditions and RPG outcomes are not fallback summaries. A legacy character
without an explicit public introduction can appear by name without exposing its
complete source.

Ordinary reader panels are scoped to the visible checkpoint:

| Panel | Information shown |
| --- | --- |
| World | Player location and elapsed time, player-held knowledge, and configured player RPG resources/inventory |
| Cast | Public introductions and confirmed presence; remote activity remains hidden |
| Memory | Player-owned memories and notes, pinned entries first, with record status retained |
| Timeline | Accepted checkpoints and related branches, plus explicit inspection/fork/regeneration controls |

Reports are labeled as reports, not independently confirmed facts. Knowledge and
memory panels use bounded display lists. Complete scenario and world state require
confirmation of **Diagnostics · spoilers**. That temporary reveal is cleared by
checkpoint/timeline changes and closing diagnostics. Its bounded text contains no
provider credentials.

Authors remain responsible for their public prose: structural field selection
cannot tell whether a public description contains a spoiler. Creator screens and
exports intentionally expose authoring material, including secrets, and remain
distinct from ordinary reader views.

## Provider settings and credentials

Settings support OpenRouter, Gemini, Groq, DeepSeek and explicitly selected
OpenAI-compatible custom endpoints. Manual model IDs remain available alongside
explicit discovery. OpenRouter's free-only option requires the free-router or
`:free` ID form; provider availability and quota still apply.

Opening Settings makes no discovery or generation call. An entered key can be
saved through the settings action or the labeled save-key/model-fetch action.
Connection testing is explicit, uses a short test prompt, and neither sends an
adventure nor commits a turn.

Keys are separate from preferences in provider/profile/endpoint-bound v2 secure
storage. The form reports whether a key is saved without loading it into the
text field. Custom endpoints require explicit trust before connecting; remote
authenticated transport uses HTTPS, with unauthenticated loopback as the existing
exception. Keys do not enter scenario exports, prompts or product error messages.

Removing a key confirms the displayed provider and endpoint, including when they
differ from the currently saved generation profile. Unfinished model edits do not
change credential scope. Leaving Settings during secure-store I/O cannot access
disposed text controllers: an authorized save may finish, while an abandoned
discovery request is cancelled before sending.

Non-secret settings cover appearance, model/capabilities, context/output budgets,
temperature and optional observation extraction. Extraction defaults off; enabling
it permits one additional batched call after narration. Settings disclose that
relevant story context leaves the device for requested generation and that local
token estimates can differ from provider accounting.

## Creator and file transfer

The creator provides Story, Characters, Places, Artwork and Advanced sections.
Save preserves incomplete drafts; validation precedes immutable publication,
which leaves a read-only receipt. Renaming and reordering retain entity IDs.
Unsaved changes require an explicit leave decision. Version conflicts preserve
local work and offer a separate copy rather than overwriting a newer draft.

Advanced editing applies bounded JSON for the existing experience, world
simulation, narrative, social and RPG schemas. Character and place source objects
also remain editable. This milestone does not provide a separate visual rule
editor for every subsystem. Unedited legacy lore and structured fields remain
intact.

Artwork is chosen explicitly and copied into validated portable attachments.
Safe bundled references and padded/unpadded aliases use the existing images;
platform decoder failures have a presentation fallback. Authored image paths or
URLs do not trigger automatic filesystem or network loading.

Import chooses a file, reads it within bounds, validates a preview, and waits for
**Confirm import** or **Confirm import as copy** before changing the catalog.
The separate legacy JSON option accepts one standalone scenario as a custom v2
copy, not a v1 adventure. Conflicting immutable revisions are preserved. Cancelling
the chooser has no fallback import.

Export retains the exact reviewed scenario ID/revision and attachments. Saving
to a selected destination and copying JSON are explicit. The UI warns that
complete authored secrets and future content may be included. Packages exclude
player messages, world snapshots, memory, request journals, provider profiles and
credentials. Scenario transfer is not an adventure backup.

The native chooser is behind injectable `ScenarioFileAccess`. Streamed bytes are
bounded independently of reported size. The M10 parser, identity, attachment and
publication contracts remain authoritative; see [MILESTONE-10.md](MILESTONE-10.md)
for their limits.

## Verification and remaining gates

Controller, widget, file-boundary and repository coverage exercises explicit
generation, read-only navigation, pinned revisions and titles, mature opt-in,
preserved ages, provisional/accepted narration, cancellation, retry, restart
recovery, branch isolation, public/private scoping, provider settings, creator
conflicts, image handling and explicit transfer. Narrow screens, enlarged text
and keyboard interactions are part of the UI checks.

Local verification on 2026-12-28:

| Gate | Result |
| --- | --- |
| Full Flutter suite | **313 tests passed**, with no widget exceptions or missed-tap warnings |
| Strict analysis of v2 source/tests and the new app shell tests | No issues |
| Repository-wide analysis | No errors or warnings; ten informational notices in retained legacy source/theme |
| Frozen content/visual comparison against `157a7e899e88e97a0d7e00441cafb315eeecbd26` | No changes to seed stories, theme, covers, branding or fonts |

The suite uses local fake provider responses and real SQLite integration; it
does not require a live API key or consume provider quota. Coverage includes
scoped key removal, disposed settings during key I/O, malformed preferences,
background cancellation and the reproduced narrow-screen JSON-editor overflow.

The branch CI repeats preservation, analysis and the full suite, builds an Android
debug APK, then inspects it with `aapt` for application ID
`io.storyloom.storyloom.v2` and launcher label `Storyloom v2`. Delivery must include
the actual commit-specific run result before M11 is declared complete; local
test success alone does not establish Android build success.

Native chooser/save behavior, secure storage, accessibility and lifecycle behavior
on supported Android devices still need M13 acceptance. M12 is next for
performance, quota, security and adventure backup/restore. M11 includes no v1
adventure migration, main merge or signed distribution release.
