"""Inspect a compiled beta and write a download plus exact build receipt.

This does not imply native/physical acceptance. The delivered commit's Actions
jobs record those results separately. No signing key is copied into the output.
"""

import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import zipfile


def checked_output(arguments):
    return subprocess.check_output(arguments, text=True, timeout=60)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apk", type=Path, required=True)
    parser.add_argument("--destination", type=Path, required=True)
    parser.add_argument("--commit", required=True)
    args = parser.parse_args()
    if not re.fullmatch(r"[0-9a-f]{40}", args.commit):
        raise SystemExit("An exact Git commit is required.")
    sdk = Path(os.environ.get("ANDROID_HOME") or os.environ["ANDROID_SDK_ROOT"])
    tools = sorted(sdk.glob("build-tools/*/aapt"))
    if not tools:
        raise SystemExit("Android package inspection tools are missing.")
    aapt = tools[-1]
    badging = checked_output([str(aapt), "dump", "badging", str(args.apk)])
    package = re.search(
        r"package: name='([^']+)' versionCode='([^']+)' versionName='([^']+)'",
        badging,
    )
    minimum = re.search(r"^sdkVersion:'(\d+)'", badging, re.MULTILINE)
    if package is None or minimum is None:
        raise SystemExit("Cannot identify the beta package.")
    application_id, version_code, version_name = package.groups()
    if (application_id, version_code, version_name) != (
        "io.storyloom.storyloom.v2", "13", "2.0.0-beta.13-v2"
    ):
        raise SystemExit("The beta identity/version does not match M13.")
    if minimum.group(1) != "24" or "application-label:'Storyloom v2'" not in badging:
        raise SystemExit("The beta label or minimum Android version changed.")
    signature = checked_output([
        str(aapt.with_name("apksigner")), "verify", "--verbose", "--print-certs",
        str(args.apk),
    ])
    certificate = re.search(r"Signer #1 certificate SHA-256 digest: ([0-9a-f]+)", signature)
    if certificate is None:
        raise SystemExit("The APK signing certificate could not be inspected.")
    with zipfile.ZipFile(args.apk) as archive:
        abis = sorted({
            name.split("/")[1] for name in archive.namelist()
            if re.fullmatch(r"lib/[^/]+/libflutter\.so", name)
        })
    if "arm64-v8a" not in abis:
        raise SystemExit("The beta APK does not include ARM64 phone support.")
    with args.apk.open("rb") as source:
        digest = hashlib.file_digest(source, "sha256").hexdigest()
    args.destination.mkdir(parents=True, exist_ok=True)
    apk_name = "Storyloom_v2_M13_beta.apk"
    delivered = args.destination / apk_name
    shutil.copyfile(args.apk, delivered)
    receipt = {
        "commit": args.commit,
        "application_id": application_id,
        "launcher_label": "Storyloom v2",
        "version_name": version_name,
        "version_code": int(version_code),
        "minimum_android_api": int(minimum.group(1)),
        "build_type": "debug beta",
        "apk": apk_name,
        "bytes": delivered.stat().st_size,
        "sha256": digest,
        "native_abis": abis,
        "signer_certificate_sha256": certificate.group(1),
        "acceptance": "Check the native jobs for this exact commit; packaging alone is not device acceptance.",
        "upgrade_note": "A later beta or production release may use a different certificate. Back up adventures before changing builds; do not clear data to bypass an installation error.",
    }
    (args.destination / "Storyloom_v2_M13_build.json").write_text(
        json.dumps(receipt, indent=2) + "\n", encoding="utf-8"
    )
    (args.destination / "Storyloom_v2_M13_SHA256.txt").write_text(
        f"{digest}  {apk_name}\n", encoding="utf-8"
    )
    shutil.copyfile(
        "docs/storyloom-v2/M13-DEVICE-CHECKLIST.md",
        args.destination / "Storyloom_v2_M13_device_checklist.md",
    )
    print(json.dumps(receipt, indent=2))


if __name__ == "__main__":
    main()
