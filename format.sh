#!/bin/bash

set -euo pipefail

cd "$(dirname "$0")"

echo "🎨 SwiftFormat"
swiftformat .

echo ""
echo "🔍 SwiftLint"
swiftlint lint

echo ""
echo "✅ TripSplit is okay."
