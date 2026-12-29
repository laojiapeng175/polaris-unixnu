#!/usr/bin/env bash
# Select Xcode on the macos-26 runner and install Homebrew build tools.
# Extracted from the proven 7HE workflow step (macos-build.yml "Select Xcode and
# install Homebrew build tools"). Kept standalone so the workflow yml stays thin.
set -euo pipefail

if [ "${REQUESTED_XCODE:-auto}" != "auto" ] && [ -n "${REQUESTED_XCODE:-}" ]; then
  DEV_DIR="/Applications/Xcode_${REQUESTED_XCODE}.app/Contents/Developer"
  if [ ! -d "$DEV_DIR" ]; then
    echo "::error::Requested Xcode not found at $DEV_DIR. Installed: $(ls -d /Applications/Xcode*.app 2>/dev/null | tr '\n' ' ')"
    exit 1
  fi
else
  if [ -d "/Applications/Xcode_26.6.app/Contents/Developer" ]; then
    DEV_DIR="/Applications/Xcode_26.6.app/Contents/Developer"
  else
    CAND="$(ls -d /Applications/Xcode_*.app /Applications/Xcode.app 2>/dev/null | sort -V | tail -n 1 || true)"
    if [ -z "$CAND" ] || [ ! -d "$CAND/Contents/Developer" ]; then
      echo "::error::No Xcode installation found under /Applications"
      exit 1
    fi
    DEV_DIR="$CAND/Contents/Developer"
  fi
fi
echo "DEVELOPER_DIR=$DEV_DIR" >> "$GITHUB_ENV"
export DEVELOPER_DIR="$DEV_DIR"

# Homebrew toolchain used by the XNU archive recipes and the FAT/payload stages.
brew install llvm lld mtools dtc
if ! command -v unifdef >/dev/null 2>&1; then
  brew install unifdef
  echo "$(brew --prefix unifdef)/bin" >> "$GITHUB_PATH"
fi
if ! command -v lzfse >/dev/null 2>&1; then
  brew install lzfse || true
fi

# Probe: leave the runner image / toolchain versions in the log for later triage.
sw_vers
uname -m
xcodebuild -version
xcrun --sdk iphoneos --show-sdk-version
xcrun --sdk macosx --show-sdk-version || true
"$(brew --prefix llvm)/bin/clang" --version | head -n 1
python3 --version
df -h "$GITHUB_WORKSPACE"
