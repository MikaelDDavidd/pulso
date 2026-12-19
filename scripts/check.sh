#!/bin/sh
set -e
cd "$(dirname "$0")/.."
swiftlint lint --strict --quiet
swift build
swift test
