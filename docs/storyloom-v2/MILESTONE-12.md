# Milestone 12 — performance, quota, security and adventure backups

Delivered on `storyloom-v2` at
[`6b8f9dc`](https://github.com/Arnaim/storyloom-android/commit/6b8f9dcb142b92bb0a15e4d373f1c74955a1a76c).
[Actions run 52257894920](https://github.com/Arnaim/storyloom-android/actions/runs/52257894920)
passed analysis, unit/widget tests, the Android debug build, separate v2 identity,
and the compiled Android privacy-policy checks.

M12 adds bounded reader work, persistent local AI usage accounting, optional
daily limits, defensive transport/import validation and explicit adventure
backup/restore to the functional v2 app. The work remains on `storyloom-v2`.
M13 is native beta/device acceptance, M14 is acceptance plus main merge and a
signed release, and M15 recreates all sixteen built-in stories after that release.
The existing stories, theme, covers, branding and fonts remain preserved through M14.

## Reader performance

The reader keeps one checkpoint window of at most **40 turns**, with explicit
older, newer and latest controls. Its accepted scene and inspected historical
scene are separate from the paging window, so browsing checkpoint choices does
not replace the narration currently being read. A successful new turn installs
its accepted narration before any optional page refill; a later paging failure
cannot turn that committed success into a failed generation.

`TimelineRepository.related` returns immutable metadata for one adventure.
SQLite selects only identity, ancestry and revision columns and uses an additive
`(adventure_id, id)` index. The reader no longer loads and decodes every unrelated
adventure to find branches. Head/list queries omit unused base snapshots, and
history ancestry walks use metadata rather than repeatedly decoding full states.

Checkpoint inspection still runs the existing full `loadAt` integrity replay.
Only its displayed narration is fetched with a one-turn history query. The
optimization does not bypass replay checks. Revision mismatches disable stale
actions and prompt reload; delayed page reads cannot overwrite a newly selected
timeline. Local memory tokenization enforces its 256-term cap inside CJK bigram
expansion, and fallback observation ranking computes each candidate's terms once.

The regression fixture contains a 480-turn root, six nested forks and twelve
unrelated adventures. Its selected branch has 432 inherited/local turns. Tests
check page equivalence, a maximum 40-turn window, related-only metadata reads,
stale/error/race behavior, exact historical narration and narrow-screen controls.
Printed host timings are diagnostic and are not a phone-performance guarantee.
Loading the library itself and full historical replay still scale with the
stored adventures/state; this milestone does not claim a constant-cost database.

## Persistent usage and optional limits

Production bootstrap shares one `BudgetedAiGateway` across the turn engine,
Settings model discovery and connection testing. Its policy reads current saved
preferences, including when an old interrupted turn is explicitly retried.
Opening a screen or refreshing usage makes no provider request.

Both daily caps default to **0, meaning off**, and use UTC calendar days:

| Setting | Reservation before sending |
| --- | --- |
| Daily attempts | Maximum allowed generation attempts; model discovery reserves up to ten page attempts |
| Daily tokens | Estimated input plus the requested maximum output, multiplied by maximum attempts; discovery reserves no generation tokens |

Reservations are serialized and saved before delegate I/O, including concurrent
requests competing for the last available allowance. A cancelled, failed or
interrupted reservation is retained conservatively. The app cannot infer that a
provider did no billable work. A restart reports abandoned reservations without
resubmitting them; rollover starts a new UTC day's budget.

Settings display reserved attempts and token estimates separately from completed
operations, failed/interrupted reserved attempts, active reservations and
provider-reported input/output/total counts. Missing reported values remain
unknown. A partial total is never presented as a reliable provider bill.
Retry-After cooldowns persist by provider and endpoint, so changing a model or
profile ID on the same endpoint does not bypass the cooldown. This is local app
accounting, independent of a provider's own enforcement and billing.

The ledger contains bounded numeric counters, dates, reservation IDs and endpoint
cooldowns, with no prompts, stories, keys or model/profile objects. It retains at
most seven day records, eight pending reservations and thirty-two cooldowns in a
64 KiB preference value. Corrupt reads or ambiguous writes fail closed before
another AI request. A fresh app instance can retry a durable read; Settings offers
explicit confirmed repair that clears only the local ledger. Repair refuses while
a reservation is live and never resets provider usage, keys or adventures.

## Defensive boundaries and Android policy

Provider adapters retain credential scoping, TLS checks, redirect refusal and the
explicit unauthenticated loopback exception. New bounds cover message count,
encoded request size, aggregate responses, individual SSE frames, decoded output,
discovery results, pagination fields and reported token counters. Keys are bounded
printable header values. Provider JSON is checked for byte/depth/node limits,
duplicate keys, malformed Unicode and nonfinite values before recursive freezing.
Rejected input and provider error bodies do not enter product diagnostics.

The main hard ceilings are 128 messages, 2 MiB per message, 4 MiB serialized
requests, 8 MiB total response/discovery bytes, 1 MiB SSE frames, 1,048,576 decoded
output code units, ten discovery pages and 4,096 models. These are local safety
ceilings, not promises about any provider's available context or output budget.

Settings now cancels its active discovery/connection token when the app pauses
or detaches, as well as on disposal. Returning to the foreground never restarts
it automatically. Existing turn cancellation and canonical commit ownership
remain with the orchestrator and journal.

Android's manifest sets `allowBackup=false` and references explicit legacy backup
rules plus Android 12+ cloud/device-transfer exclusions for all nine documented
storage domains. Network security configuration denies cleartext by default and
allows only exact loopback hosts already permitted by the Dart adapter. No custom
certificate trust or validation bypass is added.

The workflow checks the compiled manifest, separate v2 ID/label and presence of
compiled policy XML, and checks the exact source exclusion/loopback sets. Physical
device/OEM behavior remains part of M13. Platform references:
[Android Auto Backup rules](https://developer.android.com/identity/data/autobackup)
and [Android network security configuration](https://developer.android.com/privacy-and-security/security-config).

## Adventure backup format and user flow

**Adventure backups** is available from the library. Selecting any saved branch
exports its whole adventure: exact immutable scenario revision, attached artwork,
all branches, base/head snapshots, accepted actions/narration, versioned events,
world state and local memory. The format is `storyloom.adventure`, version 1,
saved as `.storyloom-backup` JSON with a maximum file size of 32 MiB.

Files are **unencrypted** and can contain private story text and spoilers. The UI
asks the user to choose a private destination. Provider settings, credentials,
usage, request journals, unfinished drafts and creator drafts are excluded.
This is v2 adventure transfer; v1 storage is neither opened nor migrated.

Choosing a file only validates and previews it. The preview shows the scenario,
player, revision, mode, timeline/turn counts and selected checkpoint. A separate
**Confirm restore as new adventure** action performs the write. Mature adventures
require fresh adult-audience consent. A cancelled chooser preserves an existing
preview; a newly selected invalid file clears it so an older preview cannot be
restored accidentally. File-save cancellation is reported honestly.

The parser rejects unsupported envelopes, unknown fields, duplicate JSON keys,
malformed UTF-8, excessive nesting and oversized streamed input. Limits also
include 256 timelines, 10,000 local turns, 100,000 events, 4,096 events per turn,
depth 40, one million JSON values and cumulative replay-work budgets. Work limits
can reject an exceptionally complex file even when it fits within 32 MiB.

Validation requires one root, reachable acyclic ancestry, exact inherited fork
snapshots, contiguous local revisions, valid historical evidence and event order,
authored projection references/ranges, and exact replay equality with every saved
head. The scenario's genesis must match its saved root. These checks establish
internal consistency; an unsigned editable backup is not proof of authorship.
Validation uses stored versioned events and does not rerun current planners,
resimulate timing, reroll RPG dice or recapture memories.

Export reads one consistent SQLite snapshot, checks size/count preflights, then
validates outside the transaction in an isolate. UI file decoding/encoding and
restore preparation also run outside the UI isolate. Restore remaps only
adventure/timeline/parent identities and each turn's timeline envelope. Immutable
scenario identity, revision and historical request/evidence IDs are preserved.
Parent branches are inserted before children.

One transaction checks all target IDs, pending branch reservations, exact
scenario content and asset identities before writing. A conflicting immutable
revision or asset rejects the entire restore without overwriting local data.
Matching scenario/assets can be reused. The transaction includes missing catalog
records, assets, links, timelines and turns; a write failure rolls all of them
back. Existing and restored adventures can then advance independently.

## Verification and remaining device work

Local verification on **2026-12-28**:

| Check | Observed result |
| --- | --- |
| Full unit/widget suite | **380 tests passed**, including the corrected real-memory consolidation fixture |
| Strict v2 source and test analysis | No issues |
| Repository analysis | Passed; the same ten informational legacy notices remain |
| Original story and visual-asset comparison | Exact preservation passed |
| Whitespace/error diff check | Passed |

In the final full-suite host run, the long-history fixture loaded its initial
40-turn reader window in **28.868 ms**, with one selected head and seven related
metadata references; reading every older page took **84.442 ms** in total. These
measurements are not an on-device latency acceptance test. The structural bounds
and semantic assertions, rather than a fragile timing threshold, are the test gate.

The branch workflow independently repeated analysis and tests, built the Android
debug APK and verified compiled identity/privacy resources for the delivered M12
commit in the passing Actions run linked above. A later commit needs its own run.

The central suite covers codec round trips for all sixteen preserved seed
scenarios; rich nested branches with social, simulation, RPG and corrected/pinned
memory evidence; inverse-ID re-export equality; same-database independence;
invalid provenance, projection IDs and ancestry; transactional rollback and
concurrent export; quota concurrency, cancellation, persistence failures and UTC
rollover; hostile protocol inputs; native-isolate codecs; and narrow-screen UI.
Provider tests use controlled fixtures and do not spend live provider quota.

The M13 device pass must exercise Android file choosers/save locations, secure
storage, real provider streaming and cancellation, app restart/background behavior,
keyboard/accessibility controls, backup round trips on-device and representative
large-adventure latency. A headless widget test and a compiled debug APK do not
replace those checks. No stable-main merge or signed distribution release belongs
to this milestone.
