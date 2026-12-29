"""Verify the exact beta artifact and publication before promotion."""
import argparse
import hashlib
import json
import os
import re
from pathlib import Path
import zipfile

def sha(data):
    return hashlib.sha256(data).hexdigest()

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("payload", type=Path)
    parser.add_argument("--published", action="store_true")
    args = parser.parse_args()
    payload = args.payload
    root = Path(__file__).resolve().parents[1]
    apk = payload / "StoryYou_M15_beta.apk"
    receipt = json.loads((payload / "StoryYou_M15_build.json").read_text())
    expected = {
        "commit": os.environ["GITHUB_SHA"], "application_id": "io.storyyou.app",
        "launcher_label": "StoryYou", "version_name": "2.0.0-beta.15-v2",
        "version_code": 15, "minimum_android_api": 24,
        "build_type": "release-mode beta", "apk": apk.name,
    }
    for key, value in expected.items():
        assert receipt[key] == value, f"Receipt mismatch: {key}"
    assert receipt["signing_mode"] in ("debug", "distribution")
    assert re.fullmatch(r"[0-9a-f]{64}", receipt["signer_certificate_sha256"])
    assert apk.stat().st_size == receipt["bytes"]
    with apk.open("rb") as file:
        assert hashlib.file_digest(file, "sha256").hexdigest() == receipt["sha256"]
    assert (payload / "StoryYou_M15_SHA256.txt").read_text().split() == [receipt["sha256"], apk.name]
    assert (payload / "StoryYou_M15_device_checklist.md").stat().st_size > 0
    manifest = json.loads((root / "tool/storyyou_art_manifest.json").read_text())["files"]
    assert len(manifest) == 191
    with zipfile.ZipFile(apk) as archive:
        assert archive.testzip() is None
        assert "AndroidManifest.xml" in archive.namelist()
        assert "lib/arm64-v8a/libflutter.so" in archive.namelist()
        prefix = "assets/flutter_assets/"
        expected_paths = {prefix + item["path"] for item in manifest}
        actual_paths = {p for p in archive.namelist() if p.startswith(prefix + "assets/storyloom_v2/") and p.endswith(".webp")}
        assert actual_paths == expected_paths, "Missing or unexpected bundled runtime images"
        for item in manifest:
            data = archive.read(prefix + item["path"])
            assert len(data) == item["bytes"] and sha(data) == item["sha256"], item["path"]
        for name, digest in {
            "logo.png": "6cb2142f04bda8a7752885f028c18a365bf539b7ecb746088fe4cb5a1af1a83c",
            "app_icon.png": "26dee0e84891484ecdba0d92cfbf66786e96b76020731dba1425f444dd50040f",
        }.items():
            assert sha(archive.read(prefix + "assets/branding/" + name)) == digest, name
    print("Verified APK receipt, ZIP integrity, 191 runtime WebPs, and both exact approved branding PNGs.")
    if args.published:
        published = json.loads((payload / "published.json").read_text())
        assert published["isPrerelease"] and not published["isDraft"]
        expected_names = [apk.name, "StoryYou_M15_SHA256.txt", "StoryYou_M15_build.json", "StoryYou_M15_device_checklist.md"]
        actual = {item["name"]: item["size"] for item in published["assets"]}
        assert actual == {name: (payload / name).stat().st_size for name in expected_names}
        print("Verified published assets:", published["url"])
        return
    notes = f"""## StoryYou Beta 15 — artwork and rebrand preview

- 191 integrated WebP images across all 14 launch stories.
- New StoryYou launcher icon, compact library branding, and centered logo-only splash screen.
- Full StoryYou application and Dart package identity, with a fresh Android sandbox.
- Existing reading-first interface, dynamic artwork and Focus Mode preserved.

### Verification
- Flutter analysis, unit/widget tests, Android release build and native API 35 acceptance passed for this commit.
- APK receipt, signing certificate and all packaged image hashes verified.
- [Exact CI run](https://github.com/{os.environ['GH_REPO']}/actions/runs/{os.environ['GITHUB_RUN_ID']}).
- Physical-device and live-provider testing remain outstanding. Some artwork is provisional; Summoned Together retains its cover fallback.

### Install
Download **StoryYou_M15_beta.apk** ({receipt['bytes']/1_000_000:.1f} MB, Android 7.0 / API 24 or newer).
The application ID is now io.storyyou.app, so this installs separately from earlier Storyloom/StoryYou betas. Export your adventures before uninstalling any old app; API keys and private app data do not migrate automatically.
Signing mode: {receipt['signing_mode']}. This is a testing prerelease, not a stable distribution release.
"""
    (payload / "release-notes.md").write_text(notes, encoding="utf-8")

if __name__ == "__main__":
    main()
