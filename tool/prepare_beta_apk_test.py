"""PEM receipt regressions; no Android SDK, network, or signing keys required.

The official --print-certs-pem parser enables certificate printing and emits the
base64 encoding of cert.getEncoded() between CERTIFICATE delimiters:
https://android.googlesource.com/platform/tools/apksig/+/refs/heads/main/src/apksigner/java/com/android/apksigner/ApkSignerTool.java
Fixtures are public test certificates, not the delivered APK's identity.
"""

from pathlib import Path
import subprocess
import tempfile
import textwrap
import unittest
from unittest.mock import patch

import prepare_beta_apk


CERTIFICATE = (
    "MIH2MIGpoAMCAQICAQEwBQYDK2VwMCUxIzAhBgNVBAMMGlN0b3J5bG9vbSBwYXJzZXIg"
    "dGVzdCBvbmx5MB4XDTIwMDEwMTAwMDAwMFoXDTMwMDEwMTAwMDAwMFowJTEjMCEGA1UE"
    "AwwaU3Rvcnlsb29tIHBhcnNlciB0ZXN0IG9ubHkwKjAFBgMrZXADIQADoQe/884Qvh1w"
    "3RjnS8CZZ+TWMJulDV8d3IZkElUxuDAFBgMrZXADQQCrfSU0rXH+GSn7TyE0ODuPtXcI"
    "tyOg9vML8WYOF/r3Tr9+U4yjYmBSt2bU4Pd0nJsJtSWTnnf0afWhPCgUdHEA"
)
OTHER_CERTIFICATE = (
    "MIH2MIGpoAMCAQICAQIwBQYDK2VwMCUxIzAhBgNVBAMMGlN0b3J5bG9vbSBwYXJzZXIg"
    "dGVzdCBvbmx5MB4XDTIwMDEwMTAwMDAwMFoXDTMwMDEwMTAwMDAwMFowJTEjMCEGA1UE"
    "AwwaU3Rvcnlsb29tIHBhcnNlciB0ZXN0IG9ubHkwKjAFBgMrZXADIQADoQe/884Qvh1w"
    "3RjnS8CZZ+TWMJulDV8d3IZkElUxuDAFBgMrZXADQQANhBMpP275i6NQvtOteDnpLo+g"
    "7/nnoX1+1/GxF3m13FHCxp9YS9wSJ4pba9FI6fcOPQkd51dd2CM8DybM6mwK"
)
DIGEST = "b4aeb0009ac3743285b0d85de06bd84d065c8793d47f5ccf34c4455d8b1e0a0f"
BEGIN = "-----BEGIN CERTIFICATE-----"
END = "-----END CERTIFICATE-----"


def pem(encoded=CERTIFICATE, width=64):
    return BEGIN + "\n" + "\n".join(textwrap.wrap(encoded, width)) + "\n" + END + "\n"


class SignerCertificateTest(unittest.TestCase):
    def test_hashes_exact_der_without_any_label_or_printed_fingerprint_dependency(self):
        for metadata in (
            "", "Number of signers: 1\n",
            "New unknown certificate label: changed\nSHA256: ignored\n",
            "Signer #1 certificate SHA-256 digest: " + "a" * 64 + "\n",
        ):
            with self.subTest(metadata=metadata):
                self.assertEqual(
                    prepare_beta_apk.parse_signer_certificate_sha256(metadata + pem()), DIGEST
                )

    def test_standard_wrapping_crlf_and_indentation_preserve_exact_der(self):
        for width in (64, 76, len(CERTIFICATE)):
            for newline in ("\n", "\r\n"):
                with self.subTest(width=width, newline=newline):
                    output = newline.join("  " + line + "  " for line in pem(width=width).splitlines())
                    self.assertEqual(prepare_beta_apk.parse_signer_certificate_sha256(output), DIGEST)

    def test_identical_repeated_certificate_is_one_identity(self):
        self.assertEqual(
            prepare_beta_apk.parse_signer_certificate_sha256(pem() + pem(width=76)), DIGEST
        )

    def test_distinct_certificates_including_a_source_stamp_are_rejected(self):
        for separator in ("", "Source Stamp Signer\n"):
            with self.subTest(separator=separator):
                with self.assertRaisesRegex(ValueError, "multiple distinct certificates"):
                    prepare_beta_apk.parse_signer_certificate_sha256(
                        pem() + separator + pem(OTHER_CERTIFICATE)
                    )

    def test_malformed_pem_cannot_hide_alongside_valid_certificate(self):
        for invalid in (
            BEGIN + "\n" + CERTIFICATE,
            END,
            BEGIN + "\n" + BEGIN + "\n" + CERTIFICATE + "\n" + END,
            BEGIN + "\n" + CERTIFICATE + "\n" + END + " extra",
            "-----BEGIN PUBLIC KEY-----\nAAAA\n-----END PUBLIC KEY-----",
            BEGIN + "\n" + END,
        ):
            with self.subTest(invalid=invalid[:60]):
                with self.assertRaises(ValueError):
                    prepare_beta_apk.parse_signer_certificate_sha256(pem() + invalid)

    def test_invalid_or_noncanonical_base64_rejects(self):
        for invalid in ("A", "***", "YWJj$", "YWJj====", "YQ", "YR==", "YQ==YQ==", "AA AA"):
            with self.subTest(invalid=invalid):
                with self.assertRaisesRegex(ValueError, "base64"):
                    prepare_beta_apk.parse_signer_certificate_sha256(pem() + pem(invalid))

    def test_text_digest_cannot_substitute_for_missing_pem(self):
        output = "Number of signers: 1\n" + "\n".join(
            f"unknown verifier line {index}" for index in range(1, 18)
        )
        with self.assertRaisesRegex(ValueError, "no PEM certificate") as caught:
            prepare_beta_apk.parse_signer_certificate_sha256(output)
        diagnostic = str(caught.exception)
        self.assertIn("18 lines", diagnostic)
        self.assertIn("unknown verifier line 17", diagnostic)
        self.assertIn("Number of signers: 1", diagnostic)

    def test_diagnostic_is_bounded_and_control_escaped_without_filtering_lines(self):
        output = "Number of signers: 1\nActual unknown output\x1b[31m\n" + "X" * 10000
        with self.assertRaises(ValueError) as caught:
            prepare_beta_apk.parse_signer_certificate_sha256(output)
        diagnostic = str(caught.exception)
        self.assertIn("Actual unknown output", diagnostic)
        self.assertIn("truncated", diagnostic)
        self.assertNotIn("\x1b", diagnostic)
        self.assertLess(len(diagnostic), 4300)

    @patch("prepare_beta_apk.subprocess.check_output")
    def test_successful_verification_requests_pem_and_saves_complete_output(self, checked):
        output = "Verifies\nNumber of signers: 1\n" + pem()
        checked.return_value = output
        with tempfile.TemporaryDirectory() as temporary:
            report = Path(temporary) / "build" / "public-verifier.txt"
            self.assertEqual(
                prepare_beta_apk.verified_signer_certificate_sha256(
                    Path("/sdk/apksigner"), Path("/build/beta.apk"), public_output_path=report
                ), DIGEST,
            )
            self.assertEqual(report.read_text(encoding="utf-8"), output)
        checked.assert_called_once_with(
            ["/sdk/apksigner", "verify", "--verbose", "--print-certs-pem", "/build/beta.apk"],
            text=True, encoding="utf-8", errors="replace", stderr=subprocess.STDOUT, timeout=60,
        )

    @patch("prepare_beta_apk.subprocess.check_output")
    def test_unsupported_output_is_saved_in_full_before_parser_failure(self, checked):
        output = "Number of signers: 1\nUnknown output\n" + "Z" * 12000
        checked.return_value = output
        with tempfile.TemporaryDirectory() as temporary:
            report = Path(temporary) / "public-verifier.txt"
            with self.assertRaisesRegex(ValueError, "no PEM certificate"):
                prepare_beta_apk.verified_signer_certificate_sha256(
                    "/sdk/apksigner", "/build/beta.apk", public_output_path=report
                )
            self.assertEqual(report.read_text(encoding="utf-8"), output)

    @patch("prepare_beta_apk.parse_signer_certificate_sha256")
    @patch("prepare_beta_apk.subprocess.check_output")
    def test_failed_verifier_preserves_output_but_never_parses_plausible_pem(self, checked, parse):
        output = "DOES NOT VERIFY\n" + pem()
        checked.side_effect = subprocess.CalledProcessError(1, "apksigner", output=output)
        with tempfile.TemporaryDirectory() as temporary:
            report = Path(temporary) / "public-verifier.txt"
            with self.assertRaises(subprocess.CalledProcessError):
                prepare_beta_apk.verified_signer_certificate_sha256(
                    "/sdk/apksigner", "/build/beta.apk", public_output_path=report
                )
            self.assertEqual(report.read_text(encoding="utf-8"), output)
        parse.assert_not_called()

    @patch("prepare_beta_apk.parse_signer_certificate_sha256")
    @patch("prepare_beta_apk.subprocess.check_output")
    def test_timeout_preserves_partial_bytes_without_parsing(self, checked, parse):
        checked.side_effect = subprocess.TimeoutExpired("apksigner", 60, output=b"partial output\n")
        with tempfile.TemporaryDirectory() as temporary:
            report = Path(temporary) / "public-verifier.txt"
            with self.assertRaises(subprocess.TimeoutExpired):
                prepare_beta_apk.verified_signer_certificate_sha256(
                    "/sdk/apksigner", "/build/beta.apk", public_output_path=report
                )
            self.assertEqual(report.read_text(encoding="utf-8"), "partial output\n")
        parse.assert_not_called()


if __name__ == "__main__":
    unittest.main()
