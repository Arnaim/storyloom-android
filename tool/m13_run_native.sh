#!/usr/bin/env bash
# Run every isolated native suite and retain each failure without hiding it.
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."

native_serial="${1:-emulator-5554}"
python3 tool/m13_android_acceptance.py --serial "$native_serial" --preflight-only
mkdir -p build/m13-native-ui

native_status=0
flutter test integration_test/m13_storage_test.dart -d "$native_serial" --reporter expanded 2>&1 | tee build/m13-native-ui/storage.log || native_status=1
flutter test integration_test/m13_transport_test.dart -d "$native_serial" --reporter expanded 2>&1 | tee build/m13-native-ui/transport.log || native_status=1
python3 tool/m13_android_acceptance.py --serial "$native_serial" || native_status=1
exit "$native_status"
