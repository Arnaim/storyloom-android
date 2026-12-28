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


def _certificate_error(reason, output):
    lines = [line.strip() for line in output.splitlines() if line.strip()]
    metadata = [line for line in lines if re.match(r"(?:Signer\b|Number of signers:)", line)]
    # Escape control characters and bound diagnostics; never dump the full output.
    sample = json.dumps([line[:160] for line in (metadata or lines)[:3]])[:600]
    return ValueError(
        f"The APK signing certificate could not be inspected: {reason}. "
        f"apksigner output: {len(lines)} lines; sample={sample}"
    )


def parse_signer_certificate_sha256(output):
    """Read one distinct certificate from already-successful apksigner output."""
    # AOSP ApkSignerTool.verify uses SDK-range labels for v3.1 and #N otherwise.
    # A source-stamp certificate and the public-key digest are different records.
    label = (
        r"Signer (?:#[1-9][0-9]*|\(minSdkVersion=[0-9]+"
        r"(?: \(dev release=true\))?, maxSdkVersion=[0-9]+\))"
    )
    certificate_line = re.compile(label + r" certificate SHA-256 digest:[ \t]*(.*)")
    digest_format = re.compile(r"(?:[0-9a-fA-F]{64}|(?:[0-9a-fA-F]{2}:){31}[0-9a-fA-F]{2})")
    digests = set()
    for line in output.splitlines():
        line = line.strip()
        if not re.match(r"Signer\b.*\bcertificate\b.*\bSHA-?256\b", line, re.IGNORECASE):
            continue
        match = certificate_line.fullmatch(line)
        if match is None:
            raise _certificate_error("unsupported signer certificate label", output)
        digest = match.group(1).strip(" \t")
        if digest_format.fullmatch(digest) is None:
            raise _certificate_error("signer SHA-256 must contain exactly 32 hex bytes", output)
        digests.add(digest.replace(":", "").lower())
    if not digests:
        raise _certificate_error("no supported signer SHA-256 certificate record", output)
    if len(digests) != 1:
        raise _certificate_error("multiple distinct signer certificates", output)
    return next(iter(digests))


def verified_signer_certificate_sha256(apksigner, apk):
    # check_output must succeed before any parsed metadata can enter the receipt.
    signature = checked_output([
        str(apksigner), "verify", "--verbose", "--print-certs", str(apk),
    ])
    return parse_signer_certificate_sha256(signature)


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
    try:
        certificate = verified_signer_certificate_sha256(aapt.with_name("apksigner"), args.apk)
    except ValueError as error:
        raise SystemExit(str(error)) from None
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
        "signer_certificate_sha256": certificate,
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
