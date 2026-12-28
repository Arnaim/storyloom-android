# M13 — Android beta device checklist

Use this checklist with the downloadable **Storyloom v2 beta APK** identified in
the delivery note. Record the APK version and commit before testing. These checks
cover the installed app; the M12 unit/widget result does not establish that a
phone, Android document provider, or live AI provider works.

## Evidence status

| Evidence | Status for this checklist |
| --- | --- |
| Historical M12 verification | 380 local tests and Android CI passed at delivered `6b8f9dc`; see [M12](MILESTONE-12.md) |
| M13 emulator integration tests, API/image and exact commit | Record the delivered commit's Actions result; do not infer success from test source or APK compilation |
| Native chooser open/cancel and saved-document round trip | Record the native UI target's result for that exact emulator/phone run |
| Physical phone, keyboard, accessibility, restart and OEM storage behavior | Requires the tester's device report |
| Live provider/model streaming, cancellation and provider quota behavior | Requires the tester's own provider account and explicit requests |

For every item, record **Pass**, **Fail**, **Not run**, or **Not observed**. A fast
request that finished before Cancel was pressed is not a cancellation pass.
Emulator results must name the Android API/image and tested commit. A controlled
loopback response verifies the native transport path, not a public provider.

## 1. Install and verify isolation

1. Keep the existing v1 app installed. Privately note one v1 adventure/checkpoint
   before installing the beta. Do not clear storage or uninstall either app to
   make an installation error disappear.
2. Install the APK from the delivery note. If Android requests permission to
   install from that browser/file app, grant it only for this chosen installation.
   If Android reports an incompatible update or signature conflict, stop and
   report it; removing an older beta would remove its local saves and keys.
3. Verify a separate launcher entry named **Storyloom v2**. The beta application
   ID is **`io.storyloom.storyloom.v2`**; its v2 database is `storyloom_v2.db`.
   V1 adventures and keys are not imported. A fresh v2 library starts without
   them. The current Flutter configuration has a minimum Android API of 24;
   record any installation incompatibility against the delivered APK.
4. Reopen v1 and check the noted adventure is unchanged. In v2, inspect Discover:
   the original sixteen stories, ratings, character descriptions, covers,
   branding and theme should remain intact.

Back up any existing beta adventure before testing an upgrade. Use a private
destination: adventure backup files contain unencrypted story text and spoilers.
An APK in this milestone is a beta; main-branch merge and the signed distribution
release remain M14. Rebuilding the sixteen stories remains M15.

## 2. Local browsing and fresh adventures — no AI required

- Search Discover, open a scenario and inspect its public synopsis/cast. Browse
  without enabling spoiler controls. Navigation must not generate text or advance
  world time.
- Create a general-rated adventure with a test player name. Review the available
  Character, Story and Living World explanations; authored restrictions may limit
  the choices. Starting an adventure must stop at checkpoint 0 until **Begin
  story** is explicitly pressed.
- Open a mature-rated scenario. Starting it must require explicit adult-audience
  consent. The wording must preserve individual character ages and explain that
  provider content rules still apply. No mature-content prompt is needed to test
  this control.
- Return to Adventures and resume the new save. It must resume that adventure
  rather than create another one. Airplane mode must still allow browsing and
  reading already saved scenes.

## 3. Provider settings and key persistence

Use a provider/model you already intend to use. A live connection test or story
request can consume that provider's quota. Keep **Extract observed details** off
for the initial checks, so a normal story turn requests one narration call.

1. Enter the provider, model and API key, then save. The key should remain masked;
   reopening Settings must show a saved-key indicator without filling the key
   field with the stored value. Saving settings alone must make no AI request.
2. Close and reopen the app, then verify the profile and saved-key indicator
   persist. Check again after a normal device restart if practical.
3. If testing a custom endpoint, confirm the trust prompt. Changing the endpoint
   must not reuse a key saved for another endpoint. Use only endpoints you control
   or already trust; do not send a real key to a demonstration address.
4. Explicitly run **Test connection** once. Record the provider/model, outcome and
   safe error text only. The test must not change an adventure. Model discovery
   is separate and reserves up to ten local attempts for pagination.
5. If checking removal, use **Remove saved key**, review the displayed provider
   and endpoint, and cancel once before confirming deliberately. Removal should
   affect that endpoint's key and preserve adventures.

Report a key unexpectedly disappearing after a normal read/restart. Do not send
the key, a secure-storage dump, or a screenshot with its value visible.

## 4. Streaming, cancellation, failure and local limits

| Action | Expected result |
| --- | --- |
| Press **Begin story**, then submit one short action | Text streams as a draft; a completed accepted scene advances the checkpoint once |
| Start another action and cancel while it is visibly streaming | The prior accepted checkpoint remains; incomplete text is not saved; returning to the page does not retry automatically |
| Background the app during a story stream, then return | The unfinished request stops; no automatic continuation or extra committed turn |
| Background Settings during discovery/connection testing | That request stops; returning does not restart it |
| Interrupt connectivity during a new request | A safe failure/cancellation result; the prior accepted scene remains unless commit had already completed |
| Reopen after an interrupted request and choose an offered exact retry | Retry is explicit and identifies its original action/provider; it must not duplicate an already committed turn |
| Set the daily attempt cap to today's nonzero reserved-attempt count, save, then request another scene | Local limit blocks the request before another provider call; the checkpoint stays unchanged |

Record the checkpoint before and after each check. Restore your intended daily
limits afterward; **0 means no app limit**. Limits reset at midnight **UTC**.
Failed/cancelled attempts retain conservative reservations; those estimates are
not the provider's bill. Missing provider usage must say unknown. Do not force a
provider rate limit by repeatedly sending requests; if one occurs naturally,
record the cooldown/error and whether an immediate retry is blocked.

## 5. Branches, keyboard, rotation and restart

- With at least two accepted scenes, open **Timeline & branches**, select an
  earlier checkpoint and use **Fork here** or **Fork checkpoint**. Confirm the
  original remains unchanged, and resume both branches from Adventures.
- Enter multiline text with the phone's keyboard. The action field, send/cancel
  controls and validation messages must remain reachable. Back should dismiss
  the keyboard predictably. Check the creator's text/JSON editor too.
- Rotate portrait/landscape while reading and while editing unsent text. Check
  for clipped controls, lost text, duplicate requests or a changed checkpoint.
- Increase Android font/display size, then inspect Settings, scenario details,
  Timeline and backup preview. Scroll to the bottom and operate the primary
  buttons. If using TalkBack, check meaningful labels and focus order.
- Force-stop **Storyloom v2** while idle, then reopen. Saved adventures, settings,
  and the accepted scene should persist. Reopening must not advance time or send
  AI requests. Do not use **Clear storage** for this check.
- For a long adventure, try **Older checkpoints**, **Newer checkpoints** and
  **Latest checkpoints**. Note visible delay/jank and approximate turn/branch
  counts. Paging must not replace the scene currently being read.

## 6. Native backup choose/save/restore — no AI required

1. From the library, open **Adventure backups**. Select an adventure with a branch.
   Press **Save adventure backup**, then cancel Android's save chooser. Confirm
   the app reports cancellation and both adventures/branches remain unchanged.
2. Save again to a private local folder with a new filename. Note the actual name
   Android used. Locate the `.storyloom-backup` file in the Files app.
3. Press **Choose backup to review** and cancel. Nothing should be restored. Open
   the chooser again and select the **same file just saved**, without renaming it.
   Report a file that is missing, greyed out, or cannot be selected.
4. Review the player, scenario revision, mode, timeline/turn counts and checkpoint.
   The preview alone must not add an adventure. Cancel another file selection:
   an existing preview may remain, but still requires its own confirmation.
5. Press **Confirm restore as new adventure**; mature backups require fresh
   adult-audience consent. Open the restored adventure and compare its accepted
   scene and branch checkpoints with the original. Original saves must remain
   available and unchanged; restore must make no AI request.
6. Close/reopen v2 and resume both copies. Optionally choose a harmless invalid
   file: the app should reject it with a safe message and clear any older preview.
7. Repeat a scenario export/import using `.storyloom` through the native chooser.
   Review before confirming an import/copy. This transfers a scenario, not its
   adventure history. Check artwork selection separately if using the creator.

Start with on-device storage. If you also test a document provider such as a
cloud drive or removable storage, record its app/provider name separately. That
is a different compatibility result. Do not attach private backup files to a
public issue. Android/OEM automatic backup or device-transfer behavior remains a
separate acceptance item; no phone reset or migration is required for this pass.

## Report template

```text
APK filename / version / build number:
Delivered commit or Actions-run link:
Phone manufacturer/model / Android version:
Fresh v2 install or update from which beta:
Keyboard / font-display setting / TalkBack (if tested):
Document provider used (local Files, drive app, removable storage):
AI provider/model (no key or account identifier):

Install + v1 preservation: Pass / Fail / Not run
Local browsing + fresh/resume: Pass / Fail / Not run
Key save/restart/endpoint isolation: Pass / Fail / Not run
Streaming: Pass / Fail / Not run
Cancel/background/interruption: Pass / Fail / Not observed / Not run
Local quota block: Pass / Fail / Not run
Branch isolation + restart: Pass / Fail / Not run
Keyboard/rotation/large text: Pass / Fail / Not run
Backup save -> same-file choose -> preview -> restore: Pass / Fail / Not run
Scenario export/import + artwork: Pass / Fail / Not run

Failure: smallest numbered steps to reproduce
Expected / observed:
Checkpoint before / after (numbers only):
Safe error text / approximate delay:
Redacted screenshot or recording, if useful:
```

Report loss of an accepted save, changes to v1, automatic provider requests,
unexpected credential deletion, or restore overwriting the original as blockers.
Omit API keys, private endpoint tokens, full prompts, hidden lore, and raw backups
from reports. A partial pass stays partial until the untested items have evidence.

## Maintainer references and automation boundary

The implementation contracts are [M11](MILESTONE-11.md), [M12](MILESTONE-12.md)
and the [architecture charter](ARCHITECTURE.md). Record emulator results beside
the delivery commit; keep the phone/provider rows separate.

- [Flutter integration testing](https://docs.flutter.dev/testing/integration-tests)
  documents SDK `integration_test` setup and Android execution.
- [Flutter test overview](https://docs.flutter.dev/testing/overview) distinguishes
  in-app integration tests from native system UI interaction.
- [Android UI Automator](https://developer.android.com/training/testing/other-components/ui-automator)
  supports observing and operating system-app UI with bounded waits.
- [Android Emulator Runner](https://github.com/ReactiveCircus/android-emulator-runner/blob/main/README.md)
  documents KVM, emulator configuration and CI execution.
- [Android document access](https://developer.android.com/training/data-storage/shared/documents-files)
  explains user-selected open/save operations and document-provider behavior.
- [Android app signing](https://developer.android.com/studio/publish/app-signing)
  explains installation/update certificate requirements.
