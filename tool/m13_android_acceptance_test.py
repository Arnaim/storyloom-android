"""Preflight must establish a disposable device before any native mutation.

Only subprocess observations are mocked. The real AndroidDriver/preflight code
runs; no adb, Flutter, device, or app data is accessed.
"""

import subprocess
import unittest
from unittest.mock import patch

import m13_android_acceptance as acceptance


OBSERVATIONS = [
    ("get-state",),
    ("shell", "getprop", "ro.kernel.qemu"),
    ("shell", "getprop", "ro.build.version.sdk"),
    ("shell", "pm", "list", "packages"),
]
DATABASE_CHECK = (
    "shell", "run-as", "io.storyloom.storyloom.v2", "sh", "-c",
    "'test ! -e databases/storyloom_v2.db && test ! -e databases/storyloom.db'",
)
FIXTURE_CLEANUP = (
    "shell", "run-as", "io.storyloom.storyloom.v2", "rm", "-f",
    "files/m13-ui-command.json", "files/m13-ui-response.json",
    "files/m13-ui-command.json.tmp", "files/m13-ui-response.json.tmp",
)
CLEAN_PACKAGES = b"package:android\npackage:com.android.documentsui\n"
V2_PACKAGES = CLEAN_PACKAGES + b"package:io.storyloom.storyloom.v2\n"


class NativePreflightTest(unittest.TestCase):
    def observe_preflight(self, inventory, *, inventory_code=0, database_code=0, error=None):
        calls = []
        replies = {
            OBSERVATIONS[0]: (0, b"device\n"),
            OBSERVATIONS[1]: (0, b"1\n"),
            OBSERVATIONS[2]: (0, b"35\n"),
            OBSERVATIONS[3]: (inventory_code, inventory),
            DATABASE_CHECK: (database_code, b""),
            FIXTURE_CLEANUP: (0, b""),
        }

        def observed_run(arguments, **_kwargs):
            self.assertEqual(arguments[:3], ["adb", "-s", "emulator-5554"])
            command = tuple(arguments[3:])
            calls.append(command)
            self.assertIn(command, replies, "Unexpected external command or mutation")
            code, output = replies[command]
            return subprocess.CompletedProcess(arguments, code, output, b"observed error" if code else b"")

        driver = acceptance.AndroidDriver("emulator-5554", 90)
        with patch.object(acceptance.subprocess, "run", side_effect=observed_run), patch.object(
            acceptance.subprocess, "Popen", side_effect=AssertionError("Preflight must not launch Flutter")
        ):
            if error is None:
                driver.preflight()
                self.assertEqual(driver.api, "35")
            else:
                with self.assertRaisesRegex(acceptance.AcceptanceError, error):
                    driver.preflight()
        return calls

    def test_failed_package_inventory_stops_before_database_access_or_mutation(self):
        for output in (b"", V2_PACKAGES):
            with self.subTest(output=output):
                calls = self.observe_preflight(output, inventory_code=1, error="rejected")
                self.assertEqual(calls, OBSERVATIONS)

    def test_malformed_or_unbounded_inventory_stops_before_any_mutation(self):
        for output in (
            b"", b"\n", b"Error: package manager unavailable\n",
            V2_PACKAGES + b"unexpected output\n",
            b"package:\xff\n", b"x" * (2 * 1024 * 1024 + 1),
        ):
            with self.subTest(size=len(output), prefix=output[:40]):
                calls = self.observe_preflight(output, error="inventory")
                self.assertEqual(calls, OBSERVATIONS)

    def test_existing_v1_refuses_before_v2_database_access_or_mutation(self):
        calls = self.observe_preflight(
            V2_PACKAGES + b"package:io.storyloom.storyloom\n", error="original Storyloom app"
        )
        self.assertEqual(calls, OBSERVATIONS)

    def test_existing_default_v2_database_refuses_before_fixture_cleanup(self):
        calls = self.observe_preflight(
            V2_PACKAGES, database_code=1, error="normal Storyloom database"
        )
        self.assertEqual(calls, OBSERVATIONS + [DATABASE_CHECK])

    def test_clean_emulator_passes_and_only_proven_fixture_files_may_be_cleaned(self):
        self.assertEqual(self.observe_preflight(CLEAN_PACKAGES), OBSERVATIONS)
        self.assertEqual(
            self.observe_preflight(V2_PACKAGES),
            OBSERVATIONS + [DATABASE_CHECK, FIXTURE_CLEANUP],
        )


if __name__ == "__main__":
    unittest.main()
