"""APK receipt parsing regressions; no Android SDK or signing keys are required.

Label fixtures follow ApkSignerTool.verify/printCertificate in these AOSP sources:
https://android.googlesource.com/platform/tools/apksig/+/refs/heads/main/src/apksigner/java/com/android/apksigner/ApkSignerTool.java
https://android.googlesource.com/platform/tools/apksig/+/o-preview/src/apksigner/java/com/android/apksigner/ApkSignerTool.java
The fingerprints below are synthetic, not a claim about the delivered APK.
"""

from pathlib import Path
import subprocess
import unittest
from unittest.mock import patch

import prepare_beta_apk


DIGEST = "0123456789abcdef" * 4
OTHER_DIGEST = "fedcba9876543210" * 4


def certificate(label="Signer #1", digest=DIGEST):
    return f"{label} certificate SHA-256 digest: {digest}"


class SignerCertificateTest(unittest.TestCase):
    def test_aosp_numbered_and_sdk_targeted_labels(self):
        for label in (
            "Signer #1",
            "Signer #12",
            "Signer (minSdkVersion=28, maxSdkVersion=32)",
            "Signer (minSdkVersion=33, maxSdkVersion=2147483647)",
            "Signer (minSdkVersion=33 (dev release=true), maxSdkVersion=2147483647)",
        ):
            with self.subTest(label=label):
                output = f"Verifies\r\nNumber of signers: 1\r\n  {certificate(label)} \r\n"
                self.assertEqual(prepare_beta_apk.parse_signer_certificate_sha256(output), DIGEST)

    def test_hex_case_and_colon_separated_bytes_normalize(self):
        colon_digest = ":".join(DIGEST[index:index + 2] for index in range(0, 64, 2))
        for value in (DIGEST, DIGEST.upper(), colon_digest, colon_digest.upper()):
            with self.subTest(value=value):
                self.assertEqual(
                    prepare_beta_apk.parse_signer_certificate_sha256(certificate(digest=value)),
                    DIGEST,
                )

    def test_repeated_certificate_is_one_identity_and_other_metadata_is_ignored(self):
        output = "\n".join((
            certificate("Signer (minSdkVersion=28, maxSdkVersion=32)"),
            certificate("Signer (minSdkVersion=33, maxSdkVersion=2147483647)", DIGEST.upper()),
            certificate("Source Stamp Signer", OTHER_DIGEST),
            f"Signer #1 public key SHA-256 digest: {OTHER_DIGEST}",
            "Signer #1 certificate SHA-1 digest: " + "a" * 40,
        ))
        self.assertEqual(prepare_beta_apk.parse_signer_certificate_sha256(output), DIGEST)

    def test_distinct_signer_certificates_are_rejected(self):
        for second_label in ("Signer #2", "Signer (minSdkVersion=33, maxSdkVersion=2147483647)"):
            with self.subTest(second_label=second_label):
                output = certificate() + "\n" + certificate(second_label, OTHER_DIGEST)
                with self.assertRaisesRegex(ValueError, "multiple distinct signer certificates"):
                    prepare_beta_apk.parse_signer_certificate_sha256(output)

    def test_invalid_digest_is_rejected_even_alongside_a_valid_record(self):
        for invalid in (
            "", DIGEST[:-1], DIGEST + "0", "g" + DIGEST[1:],
            DIGEST + " trailing text", "0x" + DIGEST,
            "a:" * 63 + "a", "aa:" * 32, "aa:" * 30 + "aaaa",
            DIGEST[:32] + " " + DIGEST[32:],
        ):
            with self.subTest(invalid=invalid):
                with self.assertRaisesRegex(ValueError, "exactly 32 hex bytes"):
                    prepare_beta_apk.parse_signer_certificate_sha256(
                        certificate() + "\n" + certificate("Signer #2", invalid)
                    )

    def test_unsupported_signer_label_is_rejected_even_with_a_valid_record(self):
        for label in ("Signer (SDK 35)", "Signer #0", "Signer #2 extra"):
            with self.subTest(label=label):
                with self.assertRaisesRegex(ValueError, "unsupported signer certificate label"):
                    prepare_beta_apk.parse_signer_certificate_sha256(
                        certificate() + "\n" + certificate(label)
                    )

    def test_missing_certificate_public_key_and_source_stamp_cannot_supply_identity(self):
        for output in (
            "", "Verifies\nNumber of signers: 1\n",
            certificate("Source Stamp Signer"),
            f"Signer #1 public key SHA-256 digest: {DIGEST}",
        ):
            with self.subTest(output=output):
                with self.assertRaisesRegex(ValueError, "no supported signer SHA-256"):
                    prepare_beta_apk.parse_signer_certificate_sha256(output)

    def test_unsupported_output_diagnostic_is_bounded_and_control_escaped(self):
        output = "Signer unexpected\x1b[31m " + "X" * 10000
        with self.assertRaises(ValueError) as caught:
            prepare_beta_apk.parse_signer_certificate_sha256(output)
        diagnostic = str(caught.exception)
        self.assertIn("apksigner output: 1 lines", diagnostic)
        self.assertIn("Signer unexpected", diagnostic)
        self.assertNotIn("\x1b", diagnostic)
        self.assertLess(len(diagnostic), 900)

    @patch("prepare_beta_apk.checked_output")
    def test_successful_verification_is_required_with_unchanged_arguments(self, checked):
        checked.return_value = certificate()
        self.assertEqual(
            prepare_beta_apk.verified_signer_certificate_sha256(
                Path("/sdk/apksigner"), Path("/build/beta.apk")
            ),
            DIGEST,
        )
        checked.assert_called_once_with([
            "/sdk/apksigner", "verify", "--verbose", "--print-certs", "/build/beta.apk",
        ])

    @patch("prepare_beta_apk.parse_signer_certificate_sha256")
    @patch("prepare_beta_apk.subprocess.check_output")
    def test_failed_verifier_cannot_accept_plausible_certificate_output(self, checked, parse):
        checked.side_effect = subprocess.CalledProcessError(1, "apksigner", output=certificate())
        with self.assertRaises(subprocess.CalledProcessError):
            prepare_beta_apk.verified_signer_certificate_sha256("/sdk/apksigner", "/build/beta.apk")
        parse.assert_not_called()


if __name__ == "__main__":
    unittest.main()
