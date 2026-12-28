# Milestone 13 — Android beta and native acceptance

M13 makes the v2 branch available as a clearly identified Android beta and adds
repeatable native acceptance gates. It also fixes two compatibility problems
found while reviewing the installed Android plugins. Main merge and a signed
distribution release remain M14 after acceptance; recreating all sixteen
built-in stories remains M15. Existing story content and visual assets stay frozen.

This report describes the acceptance contract and implementation. Remote results
belong to the exact delivered commit's Actions run. Physical-phone behavior and
real-provider quality require the device report in
[M13-DEVICE-CHECKLIST.md](M13-DEVICE-CHECKLIST.md); source code or an APK build alone
cannot stand in for those observations.

## Beta identity and delivery

| Field | M13 beta |
| --- | --- |
| Version in pubspec | `2.0.0-beta.13+13` |
| Android version name | `2.0.0-beta.13-v2` |
| Android version code | `13` |
| Application ID | `io.storyloom.storyloom.v2` |
| Launcher label | `Storyloom v2` |
| Minimum Android API | `24`, from the pinned Flutter toolchain |
| Compile/target API | `36` |
| Build and signing | Debug beta; not the M14 distribution release |

The v2 application ID remains separate from v1. The default app does not open or
migrate v1 adventures or credentials. Beta installation must not require
uninstalling v1 or clearing either application's data.

The Gradle namespace also matches v2. Flutter's integration runner can cache the
namespace before an APK exists and later use that cached identity for teardown.
Aligning it prevents a fresh native-test build from targeting v1 during cleanup;
the manifest explicitly names the existing Kotlin activity class. Every native
suite additionally requires an emulator with no v1 app or normal v2 database.

After the baseline analysis/test/build/privacy gates pass,
`tool/prepare_beta_apk.py` inspects the actual compiled APK with `aapt` and
`apksigner`. It verifies identity, version, minimum API, launcher label, signature
verification and ARM64 inclusion, then produces:

- `Storyloom_v2_M13_beta.apk`
- `Storyloom_v2_M13_build.json` with exact commit, bytes, ABIs, APK digest and
  certificate fingerprint
- `Storyloom_v2_M13_SHA256.txt`
- `Storyloom_v2_M13_device_checklist.md`

The workflow's beta artifact is retained for fourteen days. The delivered copy
can be retained separately for phone testing. No private signing key is copied
into the artifact. Debug certificates can differ between CI runs and from the
future production certificate; an in-place upgrade is not promised. Export
adventure backups privately before changing builds. Report signature conflicts
without clearing data as a workaround.

The receipt hashes the DER bytes of the public certificate emitted by a
successful `apksigner verify --print-certs-pem` operation, avoiding assumptions
about human-readable signer labels. Unsupported output or more than one distinct
certificate fails packaging. A bounded diagnostic and the failed build are
retained for investigation; failed packaging is not a successful beta delivery.

## Native compatibility corrections

### Documents saved by the app must remain selectable

The pinned native document-picker implementation recognizes MIME types for only
some filename extensions. A custom filter containing `json` and
`storyloom-backup` could collapse to JSON-only while a previously exported
`.storyloom-backup` file had generic MIME metadata. That made a valid app-produced
backup unavailable in the import chooser. Scenario `.storyloom` files had the
same mismatch.

Both document import adapters now use `FileType.any`. The existing bounded byte
reader, strict UTF-8/JSON envelopes, asset checks and replay validation remain the
authority over file contents. Artwork selection retains its image extension
filter and image validation. Exported filenames and formats are unchanged. The
native UI test exercises the actual save-to-provider and reopen path, including
the nonstandard extensions; a Dart assertion about the enum value would not prove
that behavior.

### Secure storage must preserve data when an operation fails

The pinned secure-storage plugin's Android defaults permit resetting stored data
after an error. Production `SecureAiSecretStore` now explicitly uses
`AndroidOptions(resetOnError: false)`. Existing credential names and scopes remain
unchanged. Read/write/delete failures produce the redacted `credentialStore`
failure and do not request automatic reset or retry.

Four unit regressions inspect the actual method-channel options and simulate
native read/write/delete failures. They verify one requested operation, explicit
no-reset configuration and fixed safe diagnostics. The native storage target
separately exercises the real plugin with a test-only storage namespace.

## Automated Android acceptance

The existing workflow retains the story/art preservation check, repository
analysis, strict v2 analysis, full unit/widget suite, Android debug build and
compiled privacy-policy verification. It also strictly analyzes
`integration_test/` and runs the required native job on a fresh Google APIs
x86_64 **API 35** emulator. The Android emulator action and artifact-upload action
are pinned to reviewed commit IDs. The native job has a finite timeout and
retains its synthetic test evidence. A failing native target fails its job.
Native jobs can proceed after analysis, tests, Android compilation and compiled
privacy checks pass even if the later receipt step fails. The workflow as a whole
still fails when packaging or signature verification fails.

At the user's request, Android 7 / API 24 emulator acceptance is no longer an M13
requirement. API 35 remains the required emulator target. The APK's minimum API
stays at 24; this acceptance-scope change does not alter installation eligibility
for Android 7, 8 or 9. Full Android 7 native acceptance remains unverified.

The Flutter SDK remains pinned to **3.50.4**, with JDK **17**. The only new direct
development dependency is `integration_test` from that SDK; the lockfile records
its driver dependencies and SDK-compatible transitive versions. Tests use real
Android plugins and sockets, not the desktop SQLite FFI harness. Test databases,
preference prefixes and secure-storage namespaces are isolated from player data.

| Target | Native behavior established by a passing run |
| --- | --- |
| `m13_storage_test.dart` — 3 cases | SQLite close/reopen and exact branch history; real file/backup round trip and independent restore; native preferences reload; encrypted credential persistence, scoping and selective deletion; credential exclusion from exports |
| `m13_transport_test.dart` — 5 cases | Real HTTP/SSE streaming and usage; cancellation preserving the accepted SQLite checkpoint; HTTP 429 and persisted endpoint cooldown; loopback credential/cleartext boundaries; redirect refusal |
| `m13_ui_test.dart` with host helper | Actual Android DocumentsUI backup save, same-file selection, cancelled chooser, explicit separate restore; scenario-package save/reopen with its `.storyloom` extension |

The storage test's narration is an explicit local fixture. The transport target
uses a real on-device loopback server and the production HTTP adapter; it never
uses an external provider or real API key. Plugin/connection reopen tests do not
claim OS process-kill or crash durability. Keyboard, rotation, accessibility and
OEM behavior remain explicit physical-device items unless recorded separately.
Cooldown persistence is compared exactly at its documented UTC millisecond
precision, including endpoint scope, request blocking and the unchanged ledger.

## Native document-picker driver

`tool/m13_android_acceptance.py` starts the UI integration target and exchanges
bounded, allowlisted commands with the synthetic test through app-private marker
files. Before sending input it requires an emulator serial and verifies the
Android emulator property. It refuses to operate a physical phone.

The helper observes the foreground DocumentsUI activity and its UI Automator
hierarchy before clicking or cancelling. Tap coordinates come from the currently
observed XML node bounds. It reads the proposed filename from the native Save
dialog, selects Downloads using observed controls and reopens that exact saved
file. The Flutter target still must receive and decode the selected bytes, show
the backup preview and confirm an independent restore. A missing/disabled file,
picker timeout, Dart assertion or Flutter failure is an acceptance failure.

The helper has bounded waits, cleans up its child process and writes only
synthetic screenshots, native hierarchies and test output under
`build/m13-native-ui`. It does not use arbitrary user documents or provider keys.
Native controls are not replaced by a fake `AdventureBackupFiles` implementation.
`tool/m13_run_native.sh` performs the shared emulator/data preflight before any
Flutter suite, runs all three targets, and fails if any target or log capture
fails. One assertion failure therefore does not suppress the remaining evidence.

## Local verification and acceptance handoff

On 2026-12-28, the local full unit/widget suite passed **384 tests**, including the
four new secure-store regressions. Strict analysis passed for all v2 source/tests
and all three integration targets. Repository-wide Flutter analysis passed with
the same ten pre-existing informational lints in legacy v1 code. The native XML
selector safety fixtures and original story/art preservation check also passed.
Native target results are established only by Android execution in the delivered
commit's workflow, not by local host analysis.

The phone handoff should record the exact APK/build receipt, device model,
Android version and pass/fail/not-run outcomes. The shortest useful initial pass
is: install alongside v1, configure a chosen provider, generate and resume a
scene, cancel a new stream, save/reopen a backup and confirm the restored
adventure. The full checklist adds keyboard/text scaling/rotation, restart,
branches, limits, file-provider differences and failure handling. No API key,
private story transcript or secure-storage dump belongs in a test report.

The physical M14 handoff targets the user's **Redmi 9C**. Record its actual
installed Android version on the phone and run the device checklist against the
delivered APK; the model name alone does not establish that installed version.

M14 acceptance must use these observed results. A successful emulator run can
establish the native adapter path while leaving phone/OEM behavior and actual
provider response quality unverified. An unperformed check stays marked as such.

## Primary implementation references

- [Flutter integration tests](https://docs.flutter.dev/testing/integration-tests)
- [Pinned SDK integration-test package](https://github.com/flutter/flutter/tree/3.50.4/packages/integration_test)
- [Android emulator runner](https://github.com/ReactiveCircus/android-emulator-runner/tree/a421e43855164a8197daf9d8d40fe71c6996bb0d)
- [Android Debug Bridge](https://developer.android.com/tools/adb)
- [Android UI Automator](https://developer.android.com/training/testing/other-components/ui-automator)
- [Android application signing](https://developer.android.com/studio/publish/app-signing)
