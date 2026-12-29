#!/usr/bin/env bash
# Preserve real failures; retry only a failed DDS startup before tests run.
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
native_serial="${1:-emulator-5554}"
python3 tool/m13_android_acceptance.py --serial "$native_serial" --preflight-only
mkdir -p build/m13-native-ui

run_flutter_suite() {
    local test_file="$1" name="$2" log="build/m13-native-ui/$2.log"
    if flutter test "$test_file" -d "$native_serial" --reporter expanded 2>&1 | tee "$log"; then
        return 0
    fi
    if grep -q 'Failed to start Dart Development Service' "$log" && grep -q 'Failed to load' "$log"; then
        echo "Retrying once after an emulator DDS startup failure: $name"
        adb -s "$native_serial" wait-for-device
        flutter test "$test_file" -d "$native_serial" --reporter expanded 2>&1 | tee "build/m13-native-ui/$name-retry.log"
    else
        return 1
    fi
}

native_status=0
run_flutter_suite integration_test/m13_storage_test.dart storage || native_status=1
run_flutter_suite integration_test/m13_transport_test.dart transport || native_status=1
python3 tool/m13_android_acceptance.py --serial "$native_serial" || native_status=1
exit "$native_status"
