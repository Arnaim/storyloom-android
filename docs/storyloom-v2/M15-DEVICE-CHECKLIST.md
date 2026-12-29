# StoryYou M15 beta device verification

- Confirm Android launcher label StoryYou, app ID io.storyyou.app and both legacy and adaptive icons.
- Cold-launch on Android 7–11 and Android 12+. Show the standalone logo on a midnight background, without the unused vertical artwork or artificial delay.
- Confirm the Flutter loading screen and compact home header, all 14 story mappings and 191 runtime images.
- Check actual location/speaker switching, compact reader expansion, Focus Mode and art fallbacks; record provisional art discrepancies.
- This is a new app identity. Keep earlier installations until adventures have been exported and imported; API keys and private storage do not migrate automatically.
- Confirm the release receipt, signature, build number, automated acceptance and physical device behavior.

## Previous regression checklist

# Storyloom v2 — M14 beta device checklist

Version: 2.0.0-beta.14-v2 (Android build 14).
Application ID: io.storyloom.storyloom.v2. Minimum Android API: 24.
Read the included JSON receipt for the exact commit, APK checksum, signer
certificate and build mode. A release-mode beta signed with a temporary
debug certificate is for evaluation, not production distribution.

1. Back up any existing v2 adventures privately before installation. If
   Android reports a signature conflict, stop. Do not clear app data to
   bypass it. A future in-place update requires the same app ID and key.
2. Verify Discover shows 14 launch stories. New adventures use revision 2;
   existing adventures stay pinned to their saved revision. Unfinished
   artwork should show the existing cover or text, not a broken image.
3. Browse all story cards and create a new adventure. Confirm no AI request
   occurs until Begin story. Mature stories require the audience opt-in.
4. In one story, use a provider/model you already intend to use, save the
   credentials and start a scene. Verify streaming, cancellation, exact
   retry and restart. Never share credentials or private story text.
5. Try travel, wait and a legal RPG action. Check the action preview,
   inventory and earned progression. Availability depends on the story.
6. Open Reading appearance; change font, spacing and artwork visibility.
   Return to a previous scene, then latest. Verify reading does not advance
   the adventure. Try a narrow screen and the Android keyboard.
7. Save an adventure backup through the system picker, cancel a restore,
   then restore the backup as a separate adventure. Check both copies.
8. Record the device/Android version, APK receipt commit, pass/fail and
   safe error text for any issue. Physical-device and real-provider tests
   are distinct from offline automated tests and emulator acceptance.

The extended native and live-provider checklist is in
docs/storyloom-v2/M13-DEVICE-CHECKLIST.md in the repository. Its old catalog
count and version label are historical; use the M14 identity above.
