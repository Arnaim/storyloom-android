#!/usr/bin/env python3
"""Observe and operate DocumentsUI for M13 on a disposable Android emulator.

The integration target owns synthetic fixtures and a bounded private-file
command protocol. This helper owns only its Flutter child and observed native
UI actions. It never uses guessed coordinates, a real provider, a user's
database, a physical device, or a fixed delay as proof that a step succeeded.

Run from the repository (Flutter/adb on PATH):
  python3 tool/m13_android_acceptance.py --serial emulator-5554

Keyboard, rotation, a physical phone and live-provider behavior remain manual
acceptance items. Saved synthetic files stay in the emulator's Downloads folder
until that disposable emulator is discarded.
"""

from __future__ import annotations

import argparse
import json
import os
from pathlib import Path
import re
import signal
import subprocess
import sys
import time
import xml.etree.ElementTree as ET


APP = "io.storyloom.storyloom.v2"
LEGACY_APP = "io.storyloom.storyloom"
DOCUMENT_APPS = {"com.android.documentsui", "com.google.android.documentsui"}
COMMAND_PATH = "files/m13-ui-command.json"
RESPONSE_PATH = "files/m13-ui-response.json"
DEVICE_XML = "/data/local/tmp/storyloom-m13-native-ui.xml"
EXPECTED_STEPS = [
    ("save", "backup"),
    ("open", "backup"),
    ("cancel", "backup"),
    ("save", "scenario"),
    ("open", "scenario"),
]
EXTENSIONS = {"backup": ".storyloom-backup", "scenario": ".storyloom"}
ROOT = Path(__file__).resolve().parents[1]
ARTIFACTS = ROOT / "build" / "m13-native-ui"


class AcceptanceError(RuntimeError):
    """A bounded, safe diagnostic; never includes file contents or secrets."""


class UiNotReady(AcceptanceError):
    pass


def focus_fields(text: str) -> dict[str, list[str]]:
    fields: dict[str, list[str]] = {"mCurrentFocus": [], "mFocusedApp": []}
    for line in text.splitlines():
        for field, values in fields.items():
            if f"{field}=" in line and len(values) < 8:
                match = re.search(r"([A-Za-z0-9_.]+)/[A-Za-z0-9_.$]+", line)
                values.append(match.group(0) if match else "null-or-unparsed")
    return fields


def focused_package(fields: dict[str, list[str]]) -> str | None:
    values = fields["mCurrentFocus"] or fields["mFocusedApp"]
    return next((value.split("/", 1)[0] for value in values if "/" in value), None)


def resumed_components(text: str) -> list[str]:
    result = []
    for line in text.splitlines():
        if "mResumedActivity" in line or "topResumedActivity" in line:
            match = re.search(r"([A-Za-z0-9_.]+)/[A-Za-z0-9_.$]+", line)
            if match and match.group(0) not in result:
                result.append(match.group(0))
                if len(result) == 8:
                    break
    return result


def checked_bounds(value: str) -> tuple[int, int, int, int]:
    match = re.fullmatch(r"\[(\d+),(\d+)\]\[(\d+),(\d+)\]", value)
    if match is None:
        raise AcceptanceError("A selected native node has invalid bounds")
    left, top, right, bottom = (int(part) for part in match.groups())
    if not (0 <= left < right <= 10000 and 0 <= top < bottom <= 10000):
        raise AcceptanceError("A selected native node has empty or unsafe bounds")
    return left, top, right, bottom


class View:
    def __init__(self, raw: bytes):
        if not raw or len(raw) > 1024 * 1024:
            raise UiNotReady("Native UI XML is absent or exceeds its bound")
        try:
            self.root = ET.fromstring(raw)
        except ET.ParseError as error:
            raise UiNotReady("Native UI XML is not complete") from error
        if self.root.tag != "hierarchy":
            raise UiNotReady("Native UI hierarchy is unavailable")
        self.raw = raw
        self.nodes = list(self.root.iter("node"))
        self.parents = {
            child: parent for parent in self.root.iter() for child in parent
        }

    def ancestors(self, node: ET.Element):
        parent = self.parents.get(node)
        while parent is not None:
            yield parent
            parent = self.parents.get(parent)

    def enabled(self, node: ET.Element) -> bool:
        return all(
            item.get("enabled", "true") != "false"
            and item.get("visible-to-user", "true") != "false"
            for item in (node, *self.ancestors(node))
        )

    def in_roots(self, node: ET.Element) -> bool:
        return any(
            item.get("resource-id", "").rsplit("/", 1)[-1]
            in {"roots_list", "roots_toolbar", "roots_layout"}
            for item in (node, *self.ancestors(node))
        )

    def open_roots_drawer(self) -> bool:
        # In the API24 failure hierarchy this drawer covers the current folder
        # even after Downloads is selected. A permanent side pane must not be
        # treated as a dismissible overlay merely because it has a roots list.
        return any(
            node.get("resource-id", "").endswith(":id/drawer_roots")
            and self.enabled(node)
            and any(
                "DrawerLayout" in ancestor.get("class", "")
                for ancestor in self.ancestors(node)
            )
            for node in self.documents_nodes()
        )

    def documents_nodes(self):
        return [node for node in self.nodes if node.get("package") in DOCUMENT_APPS]

    def unique(self, candidates: list[ET.Element], purpose: str) -> ET.Element:
        if not candidates:
            raise UiNotReady(f"The observed {purpose} is not available")
        enabled = [node for node in candidates if self.enabled(node)]
        if not enabled:
            raise AcceptanceError(f"The observed {purpose} is disabled")
        if len(enabled) != 1:
            raise AcceptanceError(f"The observed {purpose} is ambiguous")
        checked_bounds(enabled[0].get("bounds", ""))
        return enabled[0]

    def file_node(self, name: str) -> ET.Element:
        candidates = [
            node
            for node in self.documents_nodes()
            if node.get("text") == name and not self.in_roots(node)
        ]
        if not candidates:
            candidates = [
                node
                for node in self.documents_nodes()
                if node.get("content-desc") == name and not self.in_roots(node)
            ]
        return self.unique(candidates, "saved file")


def validate_command(value: object, expected_step: int, run_id: str | None) -> dict:
    fields = {"version", "runId", "step", "operation", "slot"}
    if not isinstance(value, dict) or set(value) != fields:
        raise AcceptanceError("Unexpected native UI command fields")
    if type(value["version"]) is not int or value["version"] != 1 or type(value["step"]) is not int:
        raise AcceptanceError("Unsupported native UI command version")
    if value["step"] != expected_step or expected_step > len(EXPECTED_STEPS):
        raise AcceptanceError("Native UI commands are not in the expected order")
    identity = value["runId"]
    if not isinstance(identity, str) or not re.fullmatch(r"[a-z0-9]{1,32}", identity):
        raise AcceptanceError("Invalid native UI run identity")
    if run_id is not None and identity != run_id:
        raise AcceptanceError("Native UI run identity changed")
    if (value["operation"], value["slot"]) != EXPECTED_STEPS[expected_step - 1]:
        raise AcceptanceError("Unexpected native UI operation")
    return value


def validate_filename(name: str, slot: str) -> str:
    if (
        not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9 ._()\-]{0,199}", name)
        or name != name.strip()
        or ".." in name
        or not name.endswith(EXTENSIONS[slot])
    ):
        raise AcceptanceError("The observed filename is not the expected synthetic extension")
    if not name.startswith("storyloom-"):
        raise AcceptanceError("Refusing to select a non-fixture filename")
    return name


class AndroidDriver:
    def __init__(self, serial: str, step_timeout: float):
        if not re.fullmatch(r"emulator-[0-9]+", serial):
            raise AcceptanceError("Only an explicit emulator serial is permitted")
        self.serial = serial
        self.step_timeout = step_timeout
        self.child: subprocess.Popen | None = None
        self.saved_names: dict[str, str] = {}
        self.api = "unknown"

    def adb(self, *arguments: str, timeout: float = 15, check: bool = True,
            data: bytes | None = None) -> subprocess.CompletedProcess:
        try:
            result = subprocess.run(
                ["adb", "-s", self.serial, *arguments],
                input=data,
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
                timeout=timeout,
                check=False,
            )
        except (OSError, subprocess.TimeoutExpired) as error:
            raise UiNotReady("An Android observation or action did not finish in time") from error
        if check and result.returncode != 0:
            raise UiNotReady("An Android observation or action was rejected")
        return result

    def preflight(self) -> None:
        state = self.adb("get-state").stdout.decode().strip()
        emulator = self.adb("shell", "getprop", "ro.kernel.qemu").stdout.decode().strip()
        if state != "device" or emulator != "1":
            raise AcceptanceError("This gate requires a booted Android emulator; physical devices are refused")
        self.api = self.adb("shell", "getprop", "ro.build.version.sdk").stdout.decode().strip()
        if not self.api.isdigit():
            raise AcceptanceError("The emulator did not report an Android API level")
        # Existence checks only. Never read, migrate, delete or open normal data.
        package_bytes = self.adb("shell", "pm", "list", "packages").stdout
        if len(package_bytes) > 2 * 1024 * 1024:
            raise AcceptanceError("The emulator package inventory exceeds its bound")
        package_lines = package_bytes.decode("utf-8", errors="replace").splitlines()
        if not package_lines or any(
            re.fullmatch(r"package:[A-Za-z0-9_.]+", line.strip()) is None
            for line in package_lines
        ):
            raise AcceptanceError("The emulator package inventory could not be established")
        packages = {line.strip().removeprefix("package:") for line in package_lines}
        if LEGACY_APP in packages:
            raise AcceptanceError("Use a fresh emulator without the original Storyloom app")
        if APP in packages:
            absent = self.adb(
                "shell", "run-as", APP, "sh", "-c",
                "'test ! -e databases/storyloom_v2.db && test ! -e databases/storyloom.db'",
                check=False,
            )
            if absent.returncode != 0:
                raise AcceptanceError("Use a fresh emulator without a normal Storyloom database")
            self.adb(
                "shell", "run-as", APP, "rm", "-f", COMMAND_PATH, RESPONSE_PATH,
                COMMAND_PATH + ".tmp", RESPONSE_PATH + ".tmp",
            )

    def ensure_running(self) -> None:
        if self.child is not None and self.child.poll() is not None:
            raise AcceptanceError("Flutter ended before the native UI step completed")

    def window_state(self) -> dict[str, list[str]]:
        # API24 prints focus in the windows section. Android15 moved these
        # fields into the display section, so the windows-only subcommand loses
        # the foreground identity. The bounded full dump includes both layouts.
        raw = self.adb("shell", "dumpsys", "window").stdout
        if len(raw) > 2 * 1024 * 1024:
            raise UiNotReady("The foreground observation exceeds its bound")
        return focus_fields(raw.decode("utf-8", errors="replace"))

    def foreground(self) -> str | None:
        return focused_package(self.window_state())

    def until(self, predicate, deadline: float, description: str):
        while time.monotonic() < deadline:
            self.ensure_running()
            try:
                result = predicate()
                if result is not None and result is not False:
                    return result
            except UiNotReady:
                pass
            time.sleep(0.25)
        raise AcceptanceError(f"Timed out while observing {description}")

    def wait_documents(self, deadline: float) -> None:
        self.until(lambda: self.foreground() in DOCUMENT_APPS, deadline, "Android DocumentsUI")

    def _dump_view(self) -> View:
        # Some Android versions report a dump failure without a useful exit
        # code. A previous hierarchy must never supply coordinates for this UI.
        self.adb("shell", "rm", "-f", DEVICE_XML)
        self.adb("shell", "uiautomator", "dump", "--compressed", DEVICE_XML, timeout=12)
        raw = self.adb("exec-out", "cat", DEVICE_XML).stdout
        return View(raw)

    def view(self) -> View:
        if self.foreground() not in DOCUMENT_APPS:
            raise UiNotReady("DocumentsUI is not the foreground app")
        return self._dump_view()

    def tap(self, view: View, node: ET.Element) -> None:
        self.ensure_running()
        if self.foreground() not in DOCUMENT_APPS or node.get("package") not in DOCUMENT_APPS:
            raise AcceptanceError("Refusing input outside the observed DocumentsUI")
        if not view.enabled(node):
            raise AcceptanceError("Refusing to tap a disabled native node")
        left, top, right, bottom = checked_bounds(node.get("bounds", ""))
        self.adb("shell", "input", "tap", str((left + right) // 2), str((top + bottom) // 2))

    def dismiss_roots_drawer(self, view: View) -> None:
        drawer = view.unique([
            node for node in view.documents_nodes()
            if node.get("resource-id", "").endswith(":id/drawer_roots")
        ], "open roots drawer")
        layout = next((
            node for node in view.ancestors(drawer)
            if "DrawerLayout" in node.get("class", "")
        ), None)
        if layout is None or layout.get("package") not in DOCUMENT_APPS or not view.enabled(layout):
            raise AcceptanceError("The roots drawer has no observed enabled layout")
        left, top, right, bottom = checked_bounds(layout.get("bounds", ""))
        drawer_left, drawer_top, drawer_right, drawer_bottom = checked_bounds(drawer.get("bounds", ""))
        if not (drawer_left == left and left < drawer_right < right
                and top <= drawer_top < drawer_bottom <= bottom):
            raise AcceptanceError("The roots drawer has no unambiguous observed scrim")
        self.ensure_running()
        if self.foreground() not in DOCUMENT_APPS:
            raise UiNotReady("DocumentsUI changed before drawer dismissal")
        # The recorded API24 hierarchy/screenshot exposes this dimmed content
        # to the right of drawer_roots. Tap that DrawerLayout scrim once; Back
        # cancels this picker instead of reliably closing its drawer.
        self.adb("shell", "input", "tap",
                 str((drawer_right + right) // 2), str((drawer_top + drawer_bottom) // 2))

    def capture(self, label: str) -> None:
        # No global logcat, arbitrary page dump, provider text or normal database.
        # Always record parsed focus/activity components, including a failure
        # before wait_documents succeeds. Raw dumps may contain unrelated data.
        state: dict[str, object] = {"window": {}, "resumedActivities": []}
        foreground = None
        resumed = []
        try:
            window = self.window_state()
            state["window"] = window
            foreground = focused_package(window)
        except AcceptanceError:
            state["windowError"] = "unavailable"
        try:
            raw = self.adb("shell", "dumpsys", "activity", "activities").stdout
            if len(raw) <= 2 * 1024 * 1024:
                resumed = resumed_components(raw.decode("utf-8", errors="replace"))
                state["resumedActivities"] = resumed
            else:
                state["activityError"] = "size-bound"
        except AcceptanceError:
            state["activityError"] = "unavailable"
        try:
            (ARTIFACTS / f"{label}-state.json").write_text(
                json.dumps(state, indent=2) + "\n", encoding="utf-8"
            )
            allowed = DOCUMENT_APPS | {APP}
            observed = {value.split("/", 1)[0] for value in resumed}
            safe_surface = foreground in allowed or (
                foreground is None and bool(observed) and observed <= allowed
            )
            if not safe_surface:
                return
            view = self._dump_view()
            packages = {node.get("package") for node in view.nodes if node.get("package")}
            if not packages or not packages <= allowed:
                return
            (ARTIFACTS / f"{label}.xml").write_bytes(view.raw)
            png = self.adb("exec-out", "screencap", "-p").stdout
            if png.startswith(b"\x89PNG\r\n\x1a\n") and len(png) <= 8 * 1024 * 1024:
                (ARTIFACTS / f"{label}.png").write_bytes(png)
        except (AcceptanceError, OSError):
            # Diagnostic capture must not hide the original acceptance failure.
            pass

    def downloads(self, deadline: float) -> View:
        def find_roots():
            view = self.view()
            roots = [
                node for node in view.documents_nodes()
                if node.get("text", "").casefold() == "downloads" and view.in_roots(node)
            ]
            if roots:
                return view, view.unique(roots, "Downloads root")
            buttons = [
                node for node in view.documents_nodes()
                if node.get("content-desc", "").casefold()
                in {"show roots", "open navigation drawer", "show navigation drawer"}
            ]
            if buttons:
                self.tap(view, view.unique(buttons, "document-provider drawer"))
            return None

        view, root = self.until(find_roots, deadline, "the Downloads drawer entry")
        self.tap(view, root)
        drawer_dismissed = False

        def opened_downloads():
            nonlocal drawer_dismissed
            view = self.view()
            roots = [
                node for node in view.documents_nodes()
                if node.get("text", "").casefold() == "downloads" and view.in_roots(node)
            ]
            current = [
                node for node in view.documents_nodes()
                if node.get("text", "").casefold() == "downloads" and not view.in_roots(node)
            ]
            if roots and view.open_roots_drawer() and not drawer_dismissed:
                self.dismiss_roots_drawer(view)
                drawer_dismissed = True
                return None
            return view if current and not roots else None

        return self.until(opened_downloads, deadline, "the Downloads directory")

    def wait_app(self, deadline: float) -> None:
        self.until(lambda: self.foreground() == APP, deadline, "the test app returning from DocumentsUI")

    def save(self, slot: str, deadline: float) -> str:
        self.downloads(deadline)

        def filename_and_button():
            view = self.view()
            editors = [
                node for node in view.documents_nodes()
                if node.get("class") == "android.widget.EditText" and node.get("text")
            ]
            editor = view.unique(editors, "save filename field")
            name = validate_filename(editor.get("text", ""), slot)
            buttons = [
                node for node in view.documents_nodes()
                if node.get("text", "").casefold() == "save"
                or node.get("content-desc", "").casefold() == "save"
            ]
            button = view.unique(buttons, "Save button")
            return view, button, name

        view, button, name = self.until(filename_and_button, deadline, "the actual save filename and button")
        (ARTIFACTS / f"{slot}-save-selected.xml").write_bytes(view.raw)
        self.saved_names[slot] = name
        self.tap(view, button)
        self.wait_app(deadline)
        return name

    def open_saved(self, slot: str, deadline: float) -> str:
        if slot not in self.saved_names:
            raise AcceptanceError("No filename was observed for this round trip")
        name = self.saved_names[slot]
        self.downloads(deadline)

        def selected_file():
            view = self.view()
            return view, view.file_node(name)

        view, node = self.until(selected_file, deadline, "the exact file just saved")
        (ARTIFACTS / f"{slot}-open-selected.xml").write_bytes(view.raw)
        self.tap(view, node)

        def returned_or_confirm():
            foreground = self.foreground()
            if foreground == APP:
                return True
            if foreground in DOCUMENT_APPS:
                view = self.view()
                buttons = [
                    item for item in view.documents_nodes()
                    if item.get("text", "").casefold() == "open"
                    and view.enabled(item)
                ]
                if buttons:
                    self.tap(view, view.unique(buttons, "Open button"))
            return None

        self.until(returned_or_confirm, deadline, "the selected file returning to Flutter")
        return name

    def cancel(self, deadline: float) -> None:
        # A first Back can hide an active IME; every retry must still observe
        # DocumentsUI. Never send Back after the Flutter app regains focus.
        for _ in range(3):
            self.wait_documents(deadline)
            self.view()
            if self.foreground() not in DOCUMENT_APPS:
                raise UiNotReady("DocumentsUI changed before cancellation")
            self.adb("shell", "input", "keyevent", "KEYCODE_BACK")
            try:
                self.wait_app(min(deadline, time.monotonic() + 3))
                return
            except AcceptanceError:
                if self.foreground() == APP:
                    return
                if self.foreground() not in DOCUMENT_APPS:
                    raise
        raise AcceptanceError("The observed chooser did not cancel back to the app")

    def command(self) -> object | None:
        result = self.adb("shell", "run-as", APP, "cat", COMMAND_PATH, check=False)
        if result.returncode != 0 or not result.stdout.strip():
            return None
        if len(result.stdout) > 2048:
            raise AcceptanceError("The native UI command exceeds its bound")
        try:
            return json.loads(result.stdout)
        except (UnicodeError, json.JSONDecodeError) as error:
            raise AcceptanceError("The native UI command is not valid JSON") from error

    def acknowledge(self, command: dict, name: str | None = None, failed: bool = False) -> None:
        reply = {
            "version": 1,
            "runId": command["runId"],
            "step": command["step"],
            "result": "error" if failed else "ok",
            "name": name,
        }
        data = json.dumps(reply, separators=(",", ":")).encode("utf-8")
        # All shell tokens are fixed; command fields are stdin data, never code.
        script = f"'cat > {RESPONSE_PATH}.tmp && mv {RESPONSE_PATH}.tmp {RESPONSE_PATH}'"
        self.adb("shell", "run-as", APP, "sh", "-c", script, data=data)

    def perform(self, command: dict) -> str | None:
        deadline = time.monotonic() + self.step_timeout
        label = f"{command['step']:02d}-{command['slot']}-{command['operation']}"
        try:
            self.wait_documents(deadline)
            self.capture(label + "-before")
            operation = command["operation"]
            slot = command["slot"]
            if operation == "save":
                name = self.save(slot, deadline)
            elif operation == "open":
                name = self.open_saved(slot, deadline)
            else:
                self.cancel(deadline)
                name = None
            self.capture(label + "-returned")
            return name
        except BaseException:
            self.capture(label + "-failed")
            raise


def stop_child(child: subprocess.Popen | None) -> None:
    if child is None or child.poll() is not None:
        return
    try:
        os.killpg(child.pid, signal.SIGTERM)
        child.wait(timeout=10)
    except (ProcessLookupError, subprocess.TimeoutExpired):
        if child.poll() is None:
            os.killpg(child.pid, signal.SIGKILL)
            child.wait(timeout=10)


def parser_self_test() -> None:
    # Concrete selector risks: disabled parent rows, ambiguous equal filenames,
    # and empty bounds must never become input coordinates.
    filename = "storyloom-fixture.storyloom-backup"
    raw = f'''<hierarchy>
      <node package="com.android.documentsui" enabled="true" bounds="[0,0][600,900]">
        <node resource-id="com.android.documentsui:id/roots_list" enabled="true" bounds="[0,0][200,700]">
          <node package="com.android.documentsui" text="Downloads" enabled="true" bounds="[10,100][150,150]" />
        </node>
        <node package="com.android.documentsui" enabled="false" bounds="[200,100][590,200]">
          <node package="com.android.documentsui" text="{filename}" enabled="true" bounds="[220,120][580,180]" />
        </node>
      </node>
    </hierarchy>'''.encode()
    view = View(raw)
    downloads = next(node for node in view.nodes if node.get("text") == "Downloads")
    assert view.in_roots(downloads)
    try:
        view.file_node(filename)
    except AcceptanceError as error:
        assert "disabled" in str(error)
    else:
        raise AssertionError("A disabled parent must block file selection")
    for bounds in ("[1,1][1,9]", "[-1,0][9,9]", "[8,8][2,9]", "[0,0][20000,2]"):
        try:
            checked_bounds(bounds)
        except AcceptanceError:
            pass
        else:
            raise AssertionError("Invalid native bounds were accepted")
    duplicate = View(f'''<hierarchy>
      <node package="com.android.documentsui" text="{filename}" enabled="true" bounds="[0,0][50,20]" />
      <node package="com.android.documentsui" text="{filename}" enabled="true" bounds="[0,20][50,40]" />
    </hierarchy>'''.encode())
    try:
        duplicate.file_node(filename)
    except AcceptanceError as error:
        assert "ambiguous" in str(error)
    else:
        raise AssertionError("Ambiguous file rows must not select a coordinate")

    # API35 puts focus under DISPLAY CONTENTS, outside the windows-only dump.
    # A window merely appearing in the inventory must not become foreground.
    inventory = "Window #0 Window{12 u0 com.android.documentsui/.picker.PickActivity}"
    display = (
        "WINDOW MANAGER DISPLAY CONTENTS (dumpsys window displays)\n"
        "  mCurrentFocus=Window{12 u0 com.android.documentsui/.picker.PickActivity}\n"
        "  mFocusedApp=ActivityRecord{34 u0 com.android.documentsui/.picker.PickActivity t8}\n"
    )
    assert focused_package(focus_fields(inventory)) is None
    assert focused_package(focus_fields(display + inventory)) == "com.android.documentsui"
    assert focused_package(focus_fields(
        "mCurrentFocus=null\nmFocusedApp=ActivityRecord{34 u0 com.android.documentsui/.picker.PickActivity}"
    )) is None
    assert resumed_components(
        "mResumedActivity: ActivityRecord{34 u0 com.android.documentsui/.picker.PickActivity t8}\n"
        "other content must not enter diagnostics"
    ) == ["com.android.documentsui/.picker.PickActivity"]

    # Reproduce the recorded API24 overlay structure. Dismiss only its observed
    # scrim; Back returned to Storyloom in the failed c805969 native run.
    drawer = View(b'''<hierarchy><node package="com.android.documentsui"
      class="android.support.v4.widget.DrawerLayout" bounds="[0,63][1080,1019]">
      <node package="com.android.documentsui" resource-id="com.android.documentsui:id/drawer_roots"
        bounds="[0,63][735,1019]">
        <node package="com.android.documentsui" resource-id="com.android.documentsui:id/roots_list"
          bounds="[0,210][735,1019]">
          <node package="com.android.documentsui" text="Downloads" enabled="true"
            bounds="[147,436][693,493]" />
        </node>
      </node>
    </node></hierarchy>''')
    folder = View(b'''<hierarchy><node package="com.android.documentsui"
      class="android.support.v4.widget.DrawerLayout" bounds="[0,63][1080,1019]">
      <node package="com.android.documentsui" text="Downloads" enabled="true"
        bounds="[189,101][500,172]" />
    </node></hierarchy>''')
    assert drawer.open_roots_drawer()
    assert not view.open_roots_drawer()  # Roots list alone is not an overlay.
    assert not folder.open_roots_drawer()

    class RecordedDrawerDriver(AndroidDriver):
        def __init__(self):
            super().__init__("emulator-5554", 10)
            self.observations = iter([drawer, drawer, folder])
            self.actions = []

        def foreground(self):
            return "com.android.documentsui"

        def view(self):
            return next(self.observations)

        def adb(self, *arguments, **kwargs):
            if arguments[:3] != ("shell", "input", "tap"):
                raise AssertionError("Directory navigation must only tap observed targets")
            self.actions.append(arguments)
            return subprocess.CompletedProcess([], 0, b"", b"")

    recorded = RecordedDrawerDriver()
    assert recorded.downloads(time.monotonic() + 5) is folder
    assert recorded.actions == [
        ("shell", "input", "tap", "420", "464"),
        ("shell", "input", "tap", "907", "541"),
    ]
    print("Native XML selector safety fixtures passed; no emulator or Flutter was started.")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--serial", default="emulator-5554")
    parser.add_argument("--flutter", default="flutter")
    parser.add_argument("--timeout", type=float, default=1200)
    parser.add_argument("--step-timeout", type=float, default=90)
    parser.add_argument("--self-test", action="store_true")
    parser.add_argument("--preflight-only", action="store_true")
    args = parser.parse_args()
    if args.self_test:
        parser_self_test()
        return 0
    if not 60 <= args.timeout <= 3600 or not 15 <= args.step_timeout <= 120:
        parser.error("Use bounded timeouts: total 60..3600 seconds, each step 15..120 seconds")
    child = None
    current = None
    driver = None
    completed = []
    ARTIFACTS.mkdir(parents=True, exist_ok=True)
    try:
        driver = AndroidDriver(args.serial, args.step_timeout)
        driver.preflight()
        if args.preflight_only:
            print(f"M13 native preflight passed: emulator {args.serial}, Android API {driver.api}", flush=True)
            return 0
        print(f"M13 native UI gate: emulator {args.serial}, Android API {driver.api}", flush=True)
        with (ARTIFACTS / "flutter-ui.log").open("wb") as log:
            child = subprocess.Popen(
                [
                    args.flutter, "test", "integration_test/m13_ui_test.dart",
                    "-d", args.serial, "--dart-define=M13_NATIVE_AUTOMATION=true",
                    "--reporter", "expanded",
                ],
                cwd=ROOT,
                stdout=log,
                stderr=subprocess.STDOUT,
                start_new_session=True,
            )
            driver.child = child
            deadline = time.monotonic() + args.timeout
            run_id = None
            while child.poll() is None:
                if time.monotonic() >= deadline:
                    raise AcceptanceError("The bounded Flutter/native UI run timed out")
                value = driver.command()
                if value is not None:
                    # The last completed marker may remain until Dart publishes
                    # its next step. Only an identical completed step is ignored.
                    if current is not None and value == current and len(completed) == current["step"]:
                        time.sleep(0.25)
                        continue
                    current = validate_command(value, len(completed) + 1, run_id)
                    run_id = current["runId"]
                    name = driver.perform(current)
                    driver.acknowledge(current, name)
                    completed.append({"step": current["step"], "operation": current["operation"], "slot": current["slot"], "name": name})
                    print(f"Passed native step {current['step']}: {current['slot']} {current['operation']}", flush=True)
                time.sleep(0.25)
            if child.returncode != 0:
                raise AcceptanceError("Flutter native UI assertions failed; inspect the synthetic test log")
            if len(completed) != len(EXPECTED_STEPS):
                raise AcceptanceError("Flutter exited without completing every native UI step")
        (ARTIFACTS / "result.json").write_text(json.dumps({
            "result": "passed", "androidApi": driver.api, "serial": args.serial,
            "applicationId": APP, "steps": completed,
            "keyboardRotation": "manual-not-run", "physicalDevice": "not-run",
            "liveProvider": "not-run",
        }, indent=2) + "\n", encoding="utf-8")
        print("Native backup/scenario round trips passed. Phone, keyboard/rotation and live-provider checks remain separate.")
        return 0
    except (AcceptanceError, OSError, KeyboardInterrupt) as error:
        if driver is not None and current is not None:
            try:
                driver.acknowledge(current, failed=True)
            except AcceptanceError:
                pass
        message = "Interrupted" if isinstance(error, KeyboardInterrupt) else str(error)
        (ARTIFACTS / "result.json").write_text(json.dumps({
            "result": "failed", "error": message, "completedSteps": completed,
        }, indent=2) + "\n", encoding="utf-8")
        print(f"M13 native UI gate failed: {message}", file=sys.stderr, flush=True)
        return 1
    finally:
        stop_child(child)
        if driver is not None and driver.api != "unknown":
            try:
                driver.adb("shell", "rm", "-f", DEVICE_XML, check=False)
            except AcceptanceError:
                pass


if __name__ == "__main__":
    sys.exit(main())
