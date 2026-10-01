#!/usr/bin/env bash
# Captures README screenshots of the example app on an Apple Watch simulator.
# Usage: scripts/screenshots.sh <Scheme> <bundle id> <scene> [<scene> ...]
# Writes docs/screenshots/<scene>.png, and fails instead of saving a blank or broken capture.
set -euo pipefail

SCHEME="$1"; BUNDLE_ID="$2"; shift 2
OUT="docs/screenshots"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$OUT"

# Watch captures are small and mostly black, so a file size threshold cannot tell a blank frame from a real one.
# A small checker looks at the image size and colour variety instead.
xcrun swiftc -O scripts/check-screenshot.swift -o "$TMP/check-screenshot"

# A watchOS simulator runtime is needed to build and run; download it if the runner has none.
if ! xcrun simctl list runtimes available -j | jq -e '[.runtimes[] | select(.name | test("watchOS"))] | length > 0' > /dev/null; then
  echo "No watchOS simulator runtime installed, downloading one"
  xcodebuild -downloadPlatform watchOS
fi

# Ranks Apple Watch names: the newest "Series", then the newest "Ultra", then any other model; bigger cases first.
RANK='
  def model: [scan("(?:Series|Ultra|SE) ([0-9]+)")] | (.[0][0] // "0") | tonumber;
  def size: [scan("([0-9]+)mm")] | (.[0][0] // "0") | tonumber;
  def family: if test("Series") then 2 elif test("Ultra") then 1 else 0 end;
  def rank: [(.name | family), (.name | model), (.name | size)];
'

# The best available Apple Watch on the newest watchOS runtime.
pick_device() {
  xcrun simctl list devices available -j | jq -r "$RANK"'
    [.devices | to_entries[] | select(.key | test("watchOS"))
      | (.key | [scan("[0-9]+")] | map(tonumber)) as $version
      | .value[] | select(.name | test("^Apple Watch"))
      | . + {order: ([$version] + rank)}]
    | sort_by(.order) | last | .udid // empty'
}

UDID="$(pick_device)"
if [ -z "$UDID" ]; then
  # No Apple Watch simulator exists yet: create one from the newest watchOS runtime, trying device types from best to worst.
  RUNTIME="$(xcrun simctl list runtimes available -j | jq -r '
    [.runtimes[] | select(.name | test("watchOS"))] | sort_by(.version | split(".") | map(tonumber)) | last | .identifier // empty')"
  if [ -z "$RUNTIME" ]; then
    echo "No watchOS simulator runtime available" >&2
    exit 1
  fi
  for DEVICE_TYPE in $(xcrun simctl list devicetypes -j | jq -r "$RANK"'
    [.devicetypes[] | select(.name | test("^Apple Watch")) | . + {order: rank}] | sort_by(.order) | reverse | .[].identifier'); do
    echo "Trying to create an Apple Watch simulator ($DEVICE_TYPE, $RUNTIME)"
    if UDID="$(xcrun simctl create "Apple Watch" "$DEVICE_TYPE" "$RUNTIME" 2>/dev/null)"; then
      break
    fi
    UDID=""
  done
  if [ -z "$UDID" ]; then
    echo "Could not create an Apple Watch simulator" >&2
    exit 1
  fi
fi
echo "Using simulator $UDID"
xcrun simctl list devices -j | jq -r --arg udid "$UDID" '.devices[][] | select(.udid == $udid) | "Device: \(.name)"'

xcodebuild build \
  -project "Example/$SCHEME.xcodeproj" \
  -scheme "$SCHEME" \
  -destination "id=$UDID" \
  -derivedDataPath build \
  CODE_SIGN_IDENTITY=- CODE_SIGNING_REQUIRED=NO DEVELOPMENT_TEAM= | tail -n 5

APP="$(find build/Build/Products -maxdepth 2 -name "$SCHEME.app" | head -n 1)"
if [ -z "$APP" ]; then
  echo "Could not find $SCHEME.app in build/Build/Products" >&2
  exit 1
fi

xcrun simctl boot "$UDID" || true
xcrun simctl bootstatus "$UDID" -b
xcrun simctl install "$UDID" "$APP"

# A frame captured while the app is still launching (or after it crashed back to the watch face)
# is useless. A launching frame is flat black, and a crashed app has no process:
# retry until the app is running and the checker accepts the capture.
for scene in "$@"; do
  capture="$TMP/$scene.png"
  ok=0
  for attempt in 1 2 3; do
    xcrun simctl terminate "$UDID" "$BUNDLE_ID" 2>/dev/null || true
    sleep 1
    # Prints "<bundle id>: <pid>". Simulator apps are ordinary host processes, so kill -0 can check them.
    if ! launch_output="$(xcrun simctl launch "$UDID" "$BUNDLE_ID" -screenshot "$scene")"; then
      echo "Could not launch the app for $scene (attempt $attempt), retrying"
      continue
    fi
    pid="${launch_output##*: }"
    # The first launch on a freshly booted watch simulator is slow; give later attempts more time.
    sleep $((6 + attempt * 3))
    if ! kill -0 "$pid" 2>/dev/null; then
      echo "The app is not running for $scene (attempt $attempt), retrying"
      continue
    fi
    rm -f "$capture"
    xcrun simctl io "$UDID" screenshot "$capture"
    if "$TMP/check-screenshot" "$capture"; then
      ok=1
      break
    fi
    echo "Blank or broken capture for $scene (attempt $attempt), retrying"
  done
  if [ "$ok" -ne 1 ]; then
    echo "Capture for $scene is still blank or the app is not running; refusing to commit a broken screenshot." >&2
    exit 1
  fi
  mv "$capture" "$OUT/$scene.png"
  echo "Captured $scene"
done
