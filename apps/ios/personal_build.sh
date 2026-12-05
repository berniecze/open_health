#!/bin/bash
# Personal build for a free Apple ID: Rust core + the Xcode project from
# project-personal.yml (model-free, no oura.db or .ptl files needed), then opens it.
# Plain `xcodegen generate` would pick project.yml, the full local-model build.
# See PERSONAL_INSTALL.md.
set -euo pipefail
cd "$(dirname "$0")/../.."
: "${OURA_TEAM_ID:?set OURA_TEAM_ID to your Personal Team id (see apps/ios/PERSONAL_INSTALL.md)}"

./apps/ios/build-xcframework.sh
cd apps/ios/OuraApp
xcodegen generate --spec project-personal.yml
open OuraApp.xcodeproj
echo "Pick your iPhone as the run destination in Xcode and press Run (Cmd-R)."
