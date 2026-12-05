#!/bin/bash
# Personal build for a free Apple ID: Rust core + the Xcode project from
# project-personal.yml (model-free, no oura.db or .ptl files needed), then opens it.
# Plain `xcodegen generate` would pick project.yml, the full local-model build.
# See PERSONAL_INSTALL.md.
set -euo pipefail
cd "$(dirname "$0")/../.."
# Optional: without it, pick your Personal Team once in Xcode (Signing & Capabilities).
export OURA_TEAM_ID="${OURA_TEAM_ID:-}"

./apps/ios/build-xcframework.sh
cd apps/ios/OuraApp
xcodegen generate --spec project-personal.yml
open OuraApp.xcodeproj
if [ -z "$OURA_TEAM_ID" ]; then
  echo "In Xcode: target OuraApp > Signing & Capabilities > Team > choose \"(Personal Team)\"."
fi
echo "Pick your iPhone as the run destination in Xcode and press Run (Cmd-R)."
