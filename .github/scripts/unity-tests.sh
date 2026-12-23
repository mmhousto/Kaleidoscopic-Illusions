#!/usr/bin/env bash
# Activates Unity, runs both test platforms, and always returns the licence.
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

unity() { unity-editor -batchmode -logFile - "$@"; }

if ! unity -nographics -quit -serial "$serial" -username "$UNITY_EMAIL" -password "$UNITY_PASSWORD"; then
  echo "::error::Unity licence activation failed"
  exit 1
fi
trap 'unity -nographics -quit -returnlicense -username "$UNITY_EMAIL" -password "$UNITY_PASSWORD" || true' EXIT

status=0
for platform in EditMode PlayMode; do
  echo "== $platform tests"
  results="/project/test-results/$platform.xml"
  unity -projectPath /project -runTests -testPlatform "$platform" -testResults "$results" || status=1
  if [ -f "$results" ]; then
    grep -m1 -o '<test-run [^>]*>' "$results"
  else
    echo "::error::$platform produced no results (compile error?)"
    status=1
  fi
done
exit $status
