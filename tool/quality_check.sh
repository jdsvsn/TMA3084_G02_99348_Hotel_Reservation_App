#!/usr/bin/env bash
# Five-point quality check, the same steps the test workflow runs.
set -e
echo "1/5 Format";   dart format --output=none --set-exit-if-changed lib test integration_test tool
echo "2/5 Analyze";  flutter analyze
echo "3/5 Tests";    flutter test --coverage
echo "4/5 Coverage"; dart run tool/coverage_check.dart 60
echo "5/5 Secrets";  bash tool/secret_check.sh
echo "Quality check passed: 5/5"
