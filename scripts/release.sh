#!/usr/bin/env bash
# Build, notarize and publish a PadCoach release from this Mac.
#
#   scripts/release.sh <version>      e.g. scripts/release.sh 0.1.0
#
# Releases run locally because notarization needs the Developer ID key in this Mac's
# keychain. The tag is created at the published main commit the app was built from. If publishing
# fails after the tag is pushed, run the same command again to finish; if main has moved on since,
# first check out the tag (git checkout --detach v<version>).
set -euo pipefail

version="${1:?usage: scripts/release.sh <version>}"
version="${version#v}"
tag="v$version"
repo="alexgorbatchev/padcoach"

[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$ ]] || { echo "error: $version is not semver" >&2; exit 1; }
[ -z "$(git status --porcelain)" ] || { echo "error: working tree is not clean" >&2; exit 1; }
git fetch -q origin main --tags
commit="$(git rev-parse HEAD)"
if gh release view "$tag" --repo "$repo" >/dev/null 2>&1; then
  echo "error: release $tag already exists" >&2
  exit 1
fi
tagged="$(git rev-parse -q --verify "refs/tags/$tag^{commit}" || true)"
if [ -n "$tagged" ]; then
  # An earlier run pushed the tag but did not publish: finish it from exactly that commit.
  [ "$tagged" = "$commit" ] || { echo "error: $tag exists without a release at another commit; to finish it, run: git checkout --detach $tag" >&2; exit 1; }
  git merge-base --is-ancestor "$commit" origin/main || { echo "error: $tag is not on origin/main" >&2; exit 1; }
else
  [ "$(git rev-parse --abbrev-ref HEAD)" = "main" ] || { echo "error: release from main" >&2; exit 1; }
  [ "$commit" = "$(git rev-parse origin/main)" ] || { echo "error: main differs from origin/main" >&2; exit 1; }
fi

just check
PADCOACH_SIGNING_IDENTITY="${PADCOACH_DEVELOPER_ID:-Developer ID Application: Alex Gorb (4XCZD8P4CJ)}" just bundle "$version"
# The scheduled workspace sync can move main while this runs; the tag must name what was built.
if [ "$(git rev-parse HEAD)" != "$commit" ] || [ -n "$(git status --porcelain)" ]; then
  echo "error: the checkout changed during the build; run the release again" >&2
  exit 1
fi
scripts/notarize.sh .build/PadCoach.app
just package "$version"

# Check the archive users download, not just the build folder.
check="$(mktemp -d)"
trap 'rm -rf "$check"' EXIT
tar -xzf dist/PadCoach_darwin_arm64.tar.gz -C "$check"
xcrun stapler validate "$check/PadCoach.app"
codesign --verify --deep --strict --verbose=2 "$check/PadCoach.app"
assessment="$(spctl --assess --type execute --verbose=4 "$check/PadCoach.app" 2>&1)"
grep -q "source=Notarized Developer ID" <<<"$assessment"
[ "$("$check/PadCoach.app/Contents/MacOS/padcoach" --version)" = "padcoach $version" ]

[ -n "$tagged" ] || git tag -a "$tag" "$commit" -m "PadCoach $tag"
git push origin "$tag"
gh release create "$tag" dist/PadCoach_darwin_arm64.tar.gz dist/checksums.txt \
  --repo "$repo" --verify-tag --title "$tag" --generate-notes
gh release view "$tag" --repo "$repo" --json url,assets -q '.url, (.assets[] | "\(.name) \(.size)")'
