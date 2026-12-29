# StoryYou artwork integration (M15 staging)

The registry is presentation-only, keyed by exact canonical scenario, actor and
location IDs. It does not edit scenario revisions, game state, API prompts, or
save formats. Existing assets and reader sizing remain unchanged.

## Audited payload
- 14 launch stories, 191 runtime WebPs (86 portraits, 92 backgrounds, 13 covers).
- Story 1's existing 16 files recovered byte-for-byte from the verified beta.
- Summoned Together's recovered v2 working pack has nine portraits and five
  backgrounds; no new cover. Keep its existing discovery fallback.
- Provisional crops/composites and documented character design discrepancies
  remain candidate artwork, not proof of a story event or canon changes.
- No expression variants, rejected promotional sheets, source PNGs or review
  images are included in the Android asset folders.
- Manifest SHA-256: dcfaea4078a2dcf1e636c90b36d56343f3fe2aa9a15b3f1df86703496f63ae14.
- Payload bytes: 34158758. Source manifests in the archive preserve limitations.

## Install (requires the separately delivered master runtime ZIP)

From a clean checkout of storyloom-v2, with the ZIP available locally:

    python3 tool/install_storyyou_art.py --install /path/to/StoryYou_Master_Runtime_Art.zip
    python3 tool/install_storyyou_art.py --verify
    git status --short

The installer checks the pinned manifest, every file's hash and size, and
rejects unexpected paths or conflicts before writing files. It never extracts
arbitrary ZIP entries. Commit the asset directories and tool/storyyou_art_manifest.json
together after verifying. Do not commit the source archive itself.

This initial staging commit contains the mapping, pubspec directories and tests,
not the 175 additional binary files. The GitHub connector cannot transfer the
local archive directly; a repository-side import is required before a real
artwork build. CI reports staging explicitly and rejects partial installation.
Do not treat staging CI's ordinary beta-14 artifact as the artwork update.

## Acceptance
- Run existing strict v2 analysis, unit/widget tests and Android acceptance.
- New tests prove all mapped IDs exist and paths are distinct across stories.
- After import, decode all 191 installed runtime images.
- On phone, verify cover and cast, speaker/location switching, missing art
  fallback, history navigation, compact preview expansion, and Focus Mode.
- ELLEN represents an on-screen digital avatar, not a physical person aboard.
- No gameplay or existing saves need to be migrated for this presentation update.
- Increment and publish a new preview version only after the payload is installed
  and the artwork build has passed verification; do not replace beta 14.
