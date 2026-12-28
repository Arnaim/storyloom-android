"""Inspect a compiled beta and write a download plus exact build receipt.

This does not imply native/physical acceptance. The delivered commit's Actions
jobs record those results separately. No signing key is copied into the output.
"""

import argparse
import base64
import binascii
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
    # Keep all labels visible. Escape control characters and bound the CI message;
    # the complete public verifier output is saved separately before parsing.
    sample = json.dumps(output, ensure_ascii=True)
    if len(sample) > 4000:
        sample = sample[:4000] + "... [truncated; see saved apksigner output]"
    return ValueError(
        f"The APK signing certificate could not be inspected: {reason}. "
        f"apksigner output: {len(output.splitlines())} lines; output={sample}"
    )


def parse_signer_certificate_sha256(output):
    """Hash the sole distinct DER certificate from successful PEM verification."""
    # AOSP --print-certs-pem prints cert.getEncoded() as base64 between these
    # delimiters. Verification belongs to apksigner, not to this text parser.
    certificates = set()
    body = None
    for line in output.splitlines():
        line = line.strip()
        if line == "-----BEGIN CERTIFICATE-----":
            if body is not None:
                raise _certificate_error("nested PEM certificate", output)
            body = []
        elif line == "-----END CERTIFICATE-----":
            if body is None:
                raise _certificate_error("unmatched PEM certificate end", output)
            encoded = "".join(body)
            try:
                certificate = base64.b64decode(encoded, validate=True)
            except (binascii.Error, ValueError):
                raise _certificate_error("invalid certificate base64", output) from None
            if not certificate or base64.b64encode(certificate).decode("ascii") != encoded:
                raise _certificate_error("empty or noncanonical certificate base64", output)
            certificates.add(certificate)
            body = None
        elif "-----BEGIN" in line or "-----END" in line:
            raise _certificate_error("unsupported or malformed PEM delimiter", output)
        elif body is not None:
            if re.fullmatch(r"[A-Za-z0-9+/]+={0,2}", line) is None:
                raise _certificate_error("invalid certificate base64 line", output)
            body.append(line)
    if body is not None:
        raise _certificate_error("unterminated PEM certificate", output)
    if not certificates:
        raise _certificate_error("no PEM certificate in verifier output", output)
    if len(certificates) != 1:
        raise _certificate_error("multiple distinct certificates in verifier output", output)
    return hashlib.sha256(next(iter(certificates))).hexdigest()


def verified_signer_certificate_sha256(apksigner, apk, *, public_output_path=None):
    # check_output must succeed before any parsed metadata can enter the receipt.
    # --print-certs-pem also enables --print-certs in the official CLI parser.
    arguments = [str(apksigner), "verify", "--verbose", "--print-certs-pem", str(apk)]

    def save_output(output):
        if public_output_path is not None:
            if isinstance(output, bytes):
                output = output.decode("utf-8", errors="replace")
            public_output_path.parent.mkdir(parents=True, exist_ok=True)
            public_output_path.write_text(output or "", encoding="utf-8")

    try:
        signature = subprocess.check_output(
            arguments, text=True, encoding="utf-8", errors="replace",
            stderr=subprocess.STDOUT, timeout=60,
        )
    except (subprocess.CalledProcessError, subprocess.TimeoutExpired) as error:
        save_output(error.output)
        raise
    save_output(signature)
    return parse_signer_certificate_sha256(signature)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apk", type=Path, required=True)
    parser.add_argument("--destination", type=Path, required=True)
    parser.add_argument("--commit", required=True)
    parser.add_argument("--signing-mode", choices=("debug", "distribution"), required=True)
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
        "io.storyloom.storyloom.v2", "14", "2.0.0-beta.14-v2"
    ):
        raise SystemExit("The beta identity/version does not match M14.")
    if minimum.group(1) != "24" or "application-label:'Storyloom v2'" not in badging:
        raise SystemExit("The beta label or minimum Android version changed.")
    try:
        certificate = verified_signer_certificate_sha256(
            aapt.with_name("apksigner"), args.apk,
            public_output_path=args.destination / "Storyloom_v2_M14_apksigner.txt",
        )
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
    apk_name = "Storyloom_v2_M14_beta.apk"
    delivered = args.destination / apk_name
    shutil.copyfile(args.apk, delivered)
    receipt = {
        "commit": args.commit,
        "application_id": application_id,
        "launcher_label": "Storyloom v2",
        "version_name": version_name,
        "version_code": int(version_code),
        "minimum_android_api": int(minimum.group(1)),
        "build_type": "release-mode beta",
        "signing_mode": args.signing_mode,
        "apk": apk_name,
        "bytes": delivered.stat().st_size,
        "sha256": digest,
        "native_abis": abis,
        "signer_certificate_sha256": certificate,
        "acceptance": "Check the native jobs for this exact commit; packaging alone is not device acceptance.",
        "upgrade_note": "Android requires the same application ID and signing certificate for an in-place upgrade. Debug-signed CI betas may differ. Back up adventures before changing builds; do not clear data to bypass an installation error.",
    }
    (args.destination / "Storyloom_v2_M14_build.json").write_text(
        json.dumps(receipt, indent=2) + "\n", encoding="utf-8"
    )
    (args.destination / "Storyloom_v2_M14_SHA256.txt").write_text(
        f"{digest}  {apk_name}\n", encoding="utf-8"
    )
    shutil.copyfile(
        "docs/storyloom-v2/M14-DEVICE-CHECKLIST.md",
        args.destination / "Storyloom_v2_M14_device_checklist.md",
    )
    print(json.dumps(receipt, indent=2))


if __name__ == "__main__":
    main()
