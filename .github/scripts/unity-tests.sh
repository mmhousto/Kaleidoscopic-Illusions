#!/usr/bin/env bash
# Activates Unity, runs the tests, the iOS build or the App Store captures, and always returns the licence.
# Runs inside the unityci/editor image. Never enable `set -x` here.
set -uo pipefail

# A Personal .ulf carries its serial in DeveloperData: base64 with a 4-byte prefix.
serial=$(printf '%s' "$UNITY_LICENSE" \
  | sed -n 's/.*<DeveloperData Value="\([^"]*\)".*/\1/p' | head -n1 \
  | base64 -d 2>/dev/null | tail -c +5)
if [ -z "$serial" ]; then
  echo "::error::UNITY_LICENSE is not the contents of a Unity_lic.ulf file"
  exit 1
fi
echo "::add-mask::$serial"

# Job logs of this repo are public. Unity prints most of the serial and part of
# an access token, so licensing lines never reach the log. pipefail keeps the
# Editor's exit code.
unity() {
  unity-editor -batchmode -logFile - "$@" 2>&1 \
    | { grep --line-buffered -viE 'licensing::|serial number|access token|\[Performance\]|##utp:' || true; }
}

if ! unity -nographics -quit -serial "$serial" -username "$UNITY_EMAIL" -password "$UNITY_PASSWORD"; then
  echo "::error::Unity licence activation failed"
  exit 1
fi
trap 'unity -nographics -quit -returnlicense -username "$UNITY_EMAIL" -password "$UNITY_PASSWORD" || true' EXIT

if [ "$1" = iOS ]; then
  unity -nographics -quit -projectPath /project -buildTarget iOS -executeMethod KI.EditorTools.CiBuild.Ios
  exit $?
fi

if [ "$1" = Setup ]; then
  unity -quit -projectPath /project -executeMethod UrpSetup.Run
  exit $?
fi

status=0
run_tests() {
  local platform=$1
  results="/project/test-results/$platform.xml"
  unity -projectPath /project -runTests -testPlatform "$platform" -testResults "$results" "${@:2}" || status=1
  if [ -f "$results" ]; then
    echo "== SUMMARY $platform"
    grep -m1 -o '<test-run [^>]*>' "$results"
    python3 - "$results" <<'PY' || true
import sys, xml.etree.ElementTree as ET
for c in ET.parse(sys.argv[1]).iter('test-case'):
    if c.get('result') == 'Failed':
        print('FAILED', c.get('fullname'), '\n  ', (c.findtext('failure/message') or '').strip()[:800])
PY
  else
    echo "::error::$platform produced no results (compile error?)"
    status=1
  fi
}
if [ "$1" = Listing ]; then
  KI_LISTING=1 run_tests PlayMode -testFilter 'KI.Tests.AppTests.Listing.*'
  exit $status
fi
run_tests EditMode
run_tests PlayMode

# Screenshots, readable from the job log: base64 between markers.
for shot in /project/test-results/shots/*.jpg /project/test-results/store/*.jpg; do
  [ -f "$shot" ] && echo "== SHOT $(basename "$shot") $(base64 -w0 "$shot")"
done
echo "== LOCK $(base64 -w0 /project/Packages/packages-lock.json)"
exit $status
