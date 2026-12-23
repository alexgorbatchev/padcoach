#!/usr/bin/env bash
# Notarize and staple a Developer ID signed PadCoach.app, then verify it with Gatekeeper.
#
#   scripts/notarize.sh <path/to/PadCoach.app>
#
# Environment:
#   PADCOACH_NOTARY_PROFILE        notarytool Keychain profile (default: AppleNotarization)
#   PADCOACH_NOTARY_RETRY_SECONDS  pause after a failed status check (default: 15)
set -euo pipefail

app="${1:?usage: scripts/notarize.sh <path/to/PadCoach.app>}"
profile="${PADCOACH_NOTARY_PROFILE:-AppleNotarization}"
work=".tmp/notary"
mkdir -p "$work"
zip="$work/PadCoach-submission.zip"

codesign --verify --deep --strict --verbose=2 "$app"
# Capture first: grep -q exits early, and under pipefail codesign's broken pipe would fail the check.
signature="$(codesign -d --verbose=4 "$app" 2>&1)"
grep -q "^Authority=Developer ID Application" <<<"$signature" || {
  echo "error: $app is not signed with a Developer ID Application identity" >&2
  exit 1
}
grep -q "flags=.*runtime" <<<"$signature" || {
  echo "error: $app is not signed with the hardened runtime" >&2
  exit 1
}

rm -f "$zip"
ditto -c -k --sequesterRsrc --keepParent "$app" "$zip"
shasum -a 256 "$zip" | tee "$work/submission.sha256"

xcrun notarytool submit "$zip" --keychain-profile "$profile" --output-format json > "$work/submit.json"
id="$(plutil -extract id raw "$work/submit.json")"
echo "$id" > "$work/submission-id"
echo "Submitted $id; waiting for Apple"

# A wait that times out is normal. Failing to read the status is not (network, credentials), so
# those errors are shown and give up after several in a row.
failures=0
until xcrun notarytool wait "$id" --keychain-profile "$profile" --timeout 60s --output-format json > "$work/wait.json" 2>/dev/null; do
  if xcrun notarytool info "$id" --keychain-profile "$profile" --output-format json > "$work/info.json" 2> "$work/info-error.txt"; then
    failures=0
    status="$(plutil -extract status raw "$work/info.json" 2>/dev/null || echo unknown)"
    [ "$status" = "In Progress" ] || break
    echo "still waiting ($status)"
  else
    failures=$((failures + 1))
    cat "$work/info-error.txt" >&2
    if [ "$failures" -ge 5 ]; then
      echo "error: cannot read the status of notarization $id" >&2
      exit 1
    fi
    sleep "${PADCOACH_NOTARY_RETRY_SECONDS:-15}"
  fi
done

xcrun notarytool info "$id" --keychain-profile "$profile" --output-format json > "$work/info.json"
xcrun notarytool log "$id" --keychain-profile "$profile" "$work/log.json" >/dev/null
status="$(plutil -extract status raw "$work/info.json")"
if [ "$status" != "Accepted" ]; then
  echo "error: notarization $id finished as $status; see $work/log.json" >&2
  exit 1
fi
issues="$(plutil -extract issues json -o - "$work/log.json" 2>/dev/null || echo null)"
case "$issues" in
  null|"[]") ;;
  *) echo "warning: notarization log lists issues; see $work/log.json" ;;
esac

xcrun stapler staple "$app"
xcrun stapler validate "$app"
codesign --verify --deep --strict --verbose=2 "$app"
spctl --assess --type execute --verbose=4 "$app" 2>&1 | tee "$work/spctl.txt"
grep -q "source=Notarized Developer ID" "$work/spctl.txt"
echo "Notarized and stapled $app ($id)"
