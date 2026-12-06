#!/usr/bin/env bash
# ==============================================================================
# Script:      build-macos.sh
# Version:     1.0.0
# Author:      Gemini.appPkuzsNOv27&catara
# Target:      macOS (Apple Silicon / arm64, tested on macOS 27.2)
# Description: Restores, compiles, publishes, and optionally launches
#              Rocksmith2014.NET (DLC Builder) natively on Apple Silicon Macs.
# ==============================================================================

set -euo pipefail

SCRIPT_NAME="$(basename "${BASH_SOURCE[0]}")"
SCRIPT_VERSION="1.0.0"
SCRIPT_AUTHOR="Gemini.appPkuzsNOv27&catara"

# Resolve the repository root directory regardless of where the script is called from
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$REPO_DIR"

RUNTIME_ID="osx-arm64"
CONFIGURATION="Release"
RUN_APP=false

show_help() {
  cat << USAGE
$SCRIPT_NAME v$SCRIPT_VERSION (Author:$SCRIPT_AUTHOR)

Usage:
  ./$SCRIPT_NAME [OPTIONS]

Options:
  Release | Debug   Set the .NET build configuration (default: Release)
  --run, -r         Launch DLCBuilder immediately after publishing
  --version, -v     Display script version and author metadata
  --help, -h        Show this help message
USAGE
}

# Parse command-line arguments
for arg in "$@"; do
  case "$arg" in
    --run|-r)
      RUN_APP=true
      ;;
    Release|Debug)
      CONFIGURATION="$arg"
      ;;
    --version|-v)
      echo "$SCRIPT_NAME v$SCRIPT_VERSION — Author:$SCRIPT_AUTHOR"
      exit 0
      ;;
    --help|-h)
      show_help
      exit 0
      ;;
    *)
      echo "Error: Unknown argument '$arg'"
      show_help
      exit 1
      ;;
  esac
done

echo "=================================================================="
echo " Rocksmith2014.NET macOS Build Script v$SCRIPT_VERSION"
echo " Author: $SCRIPT_AUTHOR"
echo "=================================================================="

# Detect and display host CPU architecture and macOS version
HOST_ARCH="$(uname -m)"
HOST_OS_VER="$(sw_vers -productVersion 2>/dev/null || uname -r)"
echo "Host OS:       macOS $HOST_OS_VER"
echo "Host CPU Arch: $HOST_ARCH (Target RID:$RUNTIME_ID)"
echo "Configuration: $CONFIGURATION"

if [[ "$HOST_ARCH" != "arm64" ]]; then
  echo "Warning: Expected Apple Silicon (arm64), detected '$HOST_ARCH'."
fi

# Verify that the .NET SDK is available
if ! command -v dotnet >/dev/null 2>&1; then
  echo "Error: 'dotnet' is not installed or not in PATH."
  echo "Install the .NET SDK via Homebrew: brew install --cask dotnet-sdk"
  exit 1
fi

echo ".NET SDK:      $(dotnet --version)"
echo "------------------------------------------------------------------"

# Step 1: Restore NuGet dependencies across the workspace for osx-arm64
echo "[1/4] Restoring workspace NuGet packages for $RUNTIME_ID..."
dotnet restore -r "$RUNTIME_ID"

# Step 2: Build core Rocksmith2014 libraries explicitly in dependency order
  # Auto-increment fork build counter (b0.1.<buildcounter>.<date&time>) and stamp About + toolkit.version
  LOG_FILE="$REPO_DIR/MACOS_BUILD_AND_WORKFLOW.md"
  LAST_COUNTER=0
  if [[ -f "$LOG_FILE" ]]; then
    LAST_COUNTER=$(grep -Eo '^\| `b0\.1\.[0-9]+' "$LOG_FILE" | grep -Eo '[0-9]+$' | sort -n | tail -n 1 || true)
  fi
  NEXT_COUNTER=$(( ${LAST_COUNTER:-0} + 1 ))
  STAMP=$(date "+%Y-%m-%d_%H:%M:%S")
  BUILD_TAG="b0.1.${NEXT_COUNTER}.${STAMP}"
  echo "  -> Fork Build Tag: $BUILD_TAG"

  python3 - "$BUILD_TAG" << 'STAMP_PY'
import sys, re
from pathlib import Path

tag = sys.argv[1]

pkg = Path("src/Rocksmith2014.DLCProject/PackageBuilder.fs")
if pkg.exists():
    t = pkg.read_text(encoding="utf-8-sig")
    t = re.sub(
        r'Toolkit version: %s{buildData.BuilderVersion}(?:\s+(?:cataras? fork\b[^\n\\"]*|b0\.\d+\.[^\s\n\\"]+))*(?: cataras fork [^\n\\"]+)?',
        f'Toolkit version: %s{{buildData.BuilderVersion}} cataras fork {tag}',
        t,
    )
    pkg.write_text(t, encoding="utf-8")

en_json = Path("samples/DLCBuilder/i18n/en.json")
if en_json.exists():
    j = en_json.read_text(encoding="utf-8-sig")
    # Remove any prior escaped \nBuild: entries so only the single latest build is shown
    j = re.sub(r'(?:\\nBuild: [^"\\]+)+', '', j)
    j = re.sub(
        r'(Fork based on latest Nov 2027, includes minor improvements from catara\.)(?: \\(Build: [^"\\]+\\))?',
        rf'\1\\nBuild: {tag}',
        j,
    )
    en_json.write_text(j, encoding="utf-8")
STAMP_PY

  if [[ -f "$LOG_FILE" ]]; then
    echo "| \`${BUILD_TAG}\` | $(date "+%Y-%m-%d %H:%M") | ${RUNTIME_ID:-osx-arm64} (${CONFIGURATION:-Release}) | Automated build via build-macos.sh |" >> "$LOG_FILE"
  fi

echo "[2/4] Building core Rocksmith2014.NET libraries..."
CORE_PROJECTS=(
  "src/Rocksmith2014.Common/Rocksmith2014.Common.fsproj"
  "src/Rocksmith2014.PSARC/Rocksmith2014.PSARC.fsproj"
  "src/Rocksmith2014.DLCProject/Rocksmith2014.DLCProject.fsproj"
  "src/Rocksmith2014.Audio/Rocksmith2014.Audio.fsproj"
)

for proj in "${CORE_PROJECTS[@]}"; do
  if [[ -f "$proj" ]]; then
    echo "  -> Building $proj"
    dotnet build "$proj" -c "$CONFIGURATION" --no-restore
  else
    echo "  -> Warning: Expected project not found: $proj"
  fi
done

# Step 3: Locate, restore, and publish DLCBuilder
DLC_BUILDER_PROJ="$(find ./samples -maxdepth 2 \( -name "DLCBuilder.fsproj" -o -name "DLCBuilder.csproj" \) 2>/dev/null | head -n 1 || true)"

if [[ -n "$DLC_BUILDER_PROJ" ]]; then
  OUT_DIR="$REPO_DIR/artifacts/$RUNTIME_ID"
  echo "[3/4] Restoring and publishing $DLC_BUILDER_PROJ..."
  dotnet restore "$DLC_BUILDER_PROJ" -r "$RUNTIME_ID"
  dotnet publish "$DLC_BUILDER_PROJ" \
    -c "$CONFIGURATION" \
    -r "$RUNTIME_ID" \
    --self-contained false \
    --no-restore \
    -o "$OUT_DIR"

  # Wrap published osx-arm64 output in a standard macOS .app bundle
  APP_BUNDLE="$OUT_DIR/DLCBuilder.app"
  echo "  -> Packaging macOS .app bundle at $APP_BUNDLE..."
  rm -rf "$APP_BUNDLE"
  mkdir -p "$APP_BUNDLE/Contents/MacOS" "$APP_BUNDLE/Contents/Resources"
  if [[ -f "samples/DLCBuilder/macOS/icon.icns" ]]; then
    cp "samples/DLCBuilder/macOS/icon.icns" "$APP_BUNDLE/Contents/Resources/DLCBuilder.icns"
  fi
  rsync -a --exclude="DLCBuilder.app" "$OUT_DIR/" "$APP_BUNDLE/Contents/MacOS/"
  if [[ -f "$APP_BUNDLE/Contents/MacOS/DLCBuilder" ]]; then
    chmod +x "$APP_BUNDLE/Contents/MacOS/DLCBuilder"
  fi
  cat << 'PLIST' > "$APP_BUNDLE/Contents/Info.plist"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key>
  <string>DLC Builder</string>
  <key>CFBundleDisplayName</key>
  <string>DLC Builder</string>
  <key>CFBundleIdentifier</key>
  <string>com.rocksmith2014net.dlcbuilder</string>
  <key>CFBundleVersion</key>
  <string>1.0.0</string>
  <key>CFBundleShortVersionString</key>
  <string>1.0.0</string>
  <key>CFBundleIconFile</key>
  <string>DLCBuilder.icns</string>
  <key>CFBundleExecutable</key>
  <string>DLCBuilder</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>LSMinimumSystemVersion</key>
  <string>11.0</string>
  <key>NSHighResolutionCapable</key>
  <true/>
  <key>LSEnvironment</key>
  <dict>
    <key>DOTNET_ROLL_FORWARD</key>
    <string>LatestMajor</string>
  </dict>
</dict>
</plist>
PLIST

  # Step 3c: Verify arm64-only Mach-O binaries (no x86_64/Rosetta) and ad-hoc sign DLCBuilder.app
  echo "  -> Verifying arm64-only architecture and ad-hoc signing $APP_BUNDLE..."
  xattr -dr com.apple.quarantine "$APP_BUNDLE" 2>/dev/null || true
  for bin in "$APP_BUNDLE/Contents/MacOS/DLCBuilder" "$APP_BUNDLE/Contents/MacOS/Tools/ww2ogg" "$APP_BUNDLE/Contents/MacOS/Tools/revorb"; do
    if [[ -f "$bin" ]]; then
      ARCH_INFO="$(file -b "$bin")"
      echo "     $(basename "$bin"): $ARCH_INFO"
      if [[ "$ARCH_INFO" == *"x86_64"* ]]; then
        echo "Error: $bin contains x86_64 code and would trigger Rosetta 2!"
        exit 1
      fi
    fi
  done
  codesign --force --deep --sign - "$APP_BUNDLE"

  echo "[4/4] Build complete! Artifacts published to:"
  echo "      $OUT_DIR"

  # Step 4 (Optional): Launch DLCBuilder if --run was passed
  if [[ "$RUN_APP" == true ]]; then
    echo "------------------------------------------------------------------"
    echo "Launching DLCBuilder from $OUT_DIR..."
    cd "$OUT_DIR"
    APP_BUNDLE="$(dirname "$OUT_DIR")/DLCBuilder.app"
    if [[ -d "$APP_BUNDLE" ]]; then
      echo "Opening macOS app bundle: $APP_BUNDLE"
      DOTNET_ROLL_FORWARD=LatestMajor open -a "$APP_BUNDLE"
    elif [[ -f "./DLCBuilder" ]]; then
      chmod +x "./DLCBuilder"
      DOTNET_ROLL_FORWARD=LatestMajor exec "./DLCBuilder" --roll-forward LatestMajor
    elif [[ -f "./DLCBuilder.dll" ]]; then
      DOTNET_ROLL_FORWARD=LatestMajor exec dotnet "./DLCBuilder.dll" --roll-forward LatestMajor
    else
      echo "Error: Could not find DLCBuilder or DLCBuilder.dll in $OUT_DIR"
      exit 1
    fi
  fi
else
  echo "Error: DLCBuilder project not found under ./samples."
  exit 1
fi
