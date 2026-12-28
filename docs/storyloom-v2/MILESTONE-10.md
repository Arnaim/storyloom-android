# Milestone 10 — scenario catalog, creator and portable packages

M10 adds local scenario authoring and transfer to the v2 engine. Creators can save
incomplete drafts, revise stable character and location identities, validate all
authored subsystems together, and publish immutable playable revisions. A portable
package contains one scenario revision and its explicitly attached artwork.

Implemented on `storyloom-v2` on 28 December 2026. This is the application,
domain and persistence milestone in the accepted roadmap. The creator screens,
file picker, scenario cards and v2 reader are M11. Device acceptance and the
signed release remain M13/M14. The existing 16 scenarios, their source, artwork,
fonts, theme and stable `main` remain preserved.

## Catalog and immutable identity

`ScenarioCatalog` exposes scenario summaries, exact revisions, revision history,
attached artwork and publication. `SqliteScenarioCatalog` shares the v2 database
connection and existing `scenario_revisions` table with the timeline repository.
It does not own another database connection or close the repository's connection.

Each scenario has a stable ID and monotonically increasing published revision.
An authored revision must be the next consecutive revision. A portable import may
start above revision one, or supply a newer revision without the unavailable
intermediate history. It cannot insert an unknown older revision below the current
head. Publication takes an expected latest revision and updates the catalog head
atomically. Conflicting content can never replace an existing `(id, revision)`;
an exact retry returns `alreadyStored: true`, including retries after newer
revisions have arrived.

An adventure and every fork retain the scenario revision they started with.
Publishing a new title, cast, travel restriction, mode policy or RPG rule does not
alter their snapshots, replay, or future turn rules. New adventures may select the
new revision explicitly. There is no automatic content migration of live stories.

Catalog provenance is local bookkeeping: `builtIn`, `authored` or `imported`.
It is never accepted from a package. The `legacy:` namespace is reserved for the
exact frozen definitions. Built-ins are installed atomically and idempotently at
v2 runtime startup; editing requires a copy under a new custom scenario ID.
Copies retain canonical actor/location IDs and references, original source text,
ratings and ages. Display-name edits do not regenerate identities.

`ScenarioSummary` exposes explicit card metadata: title, bounded description,
genre and tags, rating, mode availability, RPG flag/configuration, cast/location
counts and the cover reference. It does not include complete NPC profiles,
private knowledge, arc conditions, RPG outcomes or adventure state. Content
authors still control the public description; this is structural scoping, not
automatic semantic redaction of prose.

## Creator drafts and publication

`ScenarioDraft` contains a stable draft ID, custom scenario ID, selected base
revision, independent edit version and immutable scenario document. Version zero
is unsaved; the store increments it on each successful save. Titles, references
and rules may be incomplete while a draft is being edited, but its JSON bounds,
identity, wrapper shape and unique entity IDs must already be valid.

`ScenarioCreator` provides these operations:

| Operation | Result |
| --- | --- |
| `create` | Save a new incomplete draft with an explicit custom identity |
| `edit` | Start from the selected immutable custom revision and its attachments |
| `copy` | Start revision one under a new identity, retaining source and entity IDs |
| `reopen` / `save` | Resume work; save uses the caller's expected edit version |
| `validateDraft` / `validate` | Return bounded field diagnostics without publication |
| `publish` | Revalidate and publish the stored version in one database transaction |

Draft methods update title/rating/RPG opt-in, set or remove a source field, add or
replace an entity, rename, remove or reorder entities. Reordering requires an
exact ID permutation. Removing an entity can temporarily leave invalid references;
publication waits until the author repairs them. Canonical entity names and
wrapper metadata are authoritative. Retained legacy `source.title`, entity
`source.name`, `content_rating` and `rpg_enabled` can remain provenance and are
not silently rewritten after a canonical edit.

Save, delete and publication all compare version tokens. Stale edits cannot
overwrite a newer saved draft. Publishing checks the draft's base against the
current catalog, writes the revision and artwork links, updates the catalog head,
and marks the draft published in the same transaction. A database error rolls
back all publication changes. The published draft is a read-only receipt with
the same edit version, allowing an exact retry. Deleting that receipt does not
delete the published scenario or artwork still referenced by it.

No creator or transfer operation creates an adventure, invokes an AI provider,
or reads provider credentials. All functions are usable offline with local data.

## One publication validator

`ScenarioValidator.inspect` returns an immutable report containing at most 32
issues with bounded paths, codes and fixed messages. `requireValid` throws a
`ScenarioValidationException` if the definition cannot be published. Rejected
document values are not echoed in diagnostics.

Validation happens before recursive immutable conversion and checks finite JSON,
valid Unicode, nesting, node count, string size and document size. The scenario
document is limited to 2 MiB of canonical UTF-8 JSON, individual strings to
64 KiB, IDs to 128 characters (entity IDs to 512), and each actor/location list
to 256 entries. Scenario nesting is limited to depth 32 and 100,000 nodes,
counting containers, values and object keys. Title and structured fields have
additional limits.

Exact wrapper/entity fields, field types, unique IDs and known references are
checked before the existing character, experience, social, world simulation,
narrative and RPG validators run. Structured character and narrative fields that
historical runtime parsers tolerated or ignored are validated eagerly at this
authoring boundary. Social traits, ages and counterpart declarations are checked
even when romance is disabled or age is unknown.

Audience rating and individual ages remain separate. Importing or copying a
mature scenario preserves minors and ambiguous biographies exactly. It does not
turn an age into an adult age or opt a player into a mature adventure; starting
such an adventure still requires the existing explicit opt-in.

Provider settings, credentials and adventure envelopes are rejected at transport
positions. Authored fictional secrets, private NPC knowledge, arc conditions,
RPG outcomes and lore remain part of the creator's scenario. A scenario export
is an authoring document, so it is not a spoiler-free reader handout. M10 does
not reinterpret legacy prose into new public/private story content.

These checks apply to new authoring/publication/import operations. Historical
timeline replay retains its existing validation contract, so adding M10 does
not retroactively invalidate recorded adventures.

## Portable package and explicit import

The exact version-one envelope is:

```json
{
  "format": "storyloom.scenario",
  "version": 1,
  "scenario": {
    "schema": 1,
    "id": "custom:my-scenario",
    "revision": 1,
    "title": "My scenario",
    "rating": "general",
    "rpgEnabled": false,
    "actors": [],
    "locations": [],
    "source": {}
  },
  "assets": []
}
```

This is a minimal valid schema example. An attached image has exactly `id`,
`mimeType` and canonical-base64 `data` fields and must be referenced by the
scenario.

`ScenarioPackageCodec` produces deterministic canonical JSON. Text decoding
rejects malformed JSON, duplicate decoded object keys (including escaped-key
duplicates), invalid UTF-8/Unicode, non-finite or out-of-range numeric tokens,
oversized input and excessive nesting before freezing. Direct `fromJson` callers
receive a separate bounded walk. Packages are limited to 16 MiB total.
Their depth-33 and 100,512-node budgets reserve space for the envelope and all
64 attachments around a scenario at its own limits. Standalone legacy import
retains the scenario's smaller depth/node budget.

`ScenarioTransferService.preview` and `previewBytes` decode without writing.
`export` requires an explicit scenario revision and exports only that revision
and its assets. `importPackage` is the explicit mutation and takes the expected
current revision. An explicit `copyToScenarioId` starts revision one with a new
custom identity; ordinary import preserves the supplied identity and revision.
There is no title-based matching, silent replacement, or fallback to another
story. The package does not include player messages, world snapshots, memory,
request journals, provider profiles or settings.

`LegacyScenarioImporter` separately accepts one standalone legacy Scenario JSON
document and requires a caller-chosen custom identity. It assigns stable entity
IDs once from normalized names and rejects resulting collisions. It preserves
accepted prose, source fields, rating, ages and raw legacy forks. Only old database
bookkeeping (`id`, `is_sample`, `play_count`, `seed_version`) is removed from the
new custom copy. An adventure backup is not a legacy scenario import. The frozen
sixteen-story adapter remains unchanged.

## Artwork and portability

The explicit artwork positions are root `cover_art` and `background_art`,
canonical actor/location `source.image`, and retained legacy NPC/location image
fields. They accept an empty reference, a known bundled path, or
`scenario-asset:<id>`. Absolute paths, traversal, `file:`, `content:`, `data:` and
remote URLs are rejected. Neither decoding nor validation reads a local image or
downloads one. A nonportable legacy image requires an explicit authoring copy
with supplied bytes and a portable reference; it is not silently stripped.

Known bundled images remain references. Nine original stories use unpadded
`scenario1.jpg` through `scenario9.jpg` spellings, while the files are zero-padded.
`ScenarioArtwork.resolveBundled` resolves those aliases for future display without
changing the stored/exported source or any artwork file.

Attachments are immutable PNG, JPEG or WebP bytes, copied on construction. Header
and container checks reject mismatched types, invalid dimensions and animation.
Each is at most 2 MiB and 4096 pixels per dimension; a package permits at most 64
attachments and 8 MiB of binary image data. The bytes remain opaque to the
scenario engine. Header checks are not full pixel decoding or PNG CRC validation;
the presentation layer must handle platform decoder failures gracefully.

Every referenced attachment must be present, with no duplicate or unused entries.
Draft validation and publication enforce the same exact attachment set. Passing
`assets: null` when saving preserves attachments; an explicit empty list detaches
them. Artwork IDs are scoped to a scenario in SQLite, so unrelated imports may
both use `cover`. Within that scenario an ID's bytes are immutable: replacement
artwork uses a new ID, preserving earlier revisions. Copies retain their portable
IDs under the new scenario identity. Orphaned draft-only assets are pruned after
save/deletion; assets referenced by a published revision are retained.

## Storage upgrade and composition

The v2 database advances from schema 2 to 3. It adds catalog heads, scoped assets,
revision-asset links, versioned drafts and draft-asset links. Existing immutable
definitions are backfilled into catalog heads using their maximum stored revision.
The version-one upgrade still creates the request journal before adding the
catalog. Foreign keys remain enabled. No existing timeline, turn, snapshot or
pending request is rewritten, and the legacy `storyloom.db` remains untouched.

`StoryloomRuntime` installs the frozen catalog and exposes `scenarios`, `creator`,
`transfers` and `legacyImporter` beside its existing engine. Startup recovery and
single-owner shutdown behavior remain intact. M11 can build its UI against these
ports without reaching through the domain layer to Flutter, an AI SDK, the old
singleton database or the filesystem.

## Verification and remaining work

Focused tests cover authoring validation, all sixteen legacy round trips, creator
identity/version handling, package parsing and artwork bounds. Real SQLite tests
exercise persistence/reopen, stale and competing writers, publication/import
rollback through injected triggers, scenario-scoped artwork, exact retries,
immutable historical export, unchanged live adventures/forks, mature opt-in,
attachment cleanup, export isolation and the schema-two upgrade. The existing
schema-one migration and engine regression suite remain part of the full gate.

Local verification passed all **245 tests**, including **71 new M10 tests**:
20 validator, 19 package/importer, 18 creator/transfer and 14 real SQLite
integration tests. Strict analysis of `lib/v2` and `test/v2` reported no issues.
Repository analysis retained only its 11 pre-existing legacy informational lints.
The preservation check against `157a7e899e88e97a0d7e00441cafb315eeecbd26`
passed for seed scenarios, theme, covers, branding and fonts.

The branch workflow repeats analysis, tests and preservation checks, then builds
the Android debug APK. Commit-specific CI results are reported with the delivery.
There is no signed release or main-branch merge in this milestone.

Next: M11 connects these services to functional scenario browsing, creator/import
screens, adventure selection and the v2 reader using the existing visual assets.
