#!/bin/sh
# Install or update PadCoach from its GitHub releases.
#
#   curl -fsSL https://raw.githubusercontent.com/alexgorbatchev/padcoach/main/install.sh | sh
#
# Environment:
#   PADCOACH_VERSION  release to install, e.g. 0.1.0 (default: latest)
#   PADCOACH_APP_DIR  where PadCoach.app goes (default: ~/Applications)
#   PADCOACH_BIN_DIR  where the padcoach command is linked (default: ~/.local/bin)
set -eu

repo="alexgorbatchev/padcoach"
asset="PadCoach_darwin_arm64.tar.gz"
version="${PADCOACH_VERSION:-latest}"
app_dir="${PADCOACH_APP_DIR:-$HOME/Applications}"
bin_dir="${PADCOACH_BIN_DIR:-$HOME/.local/bin}"

if [ "$(uname -s)" != "Darwin" ] || [ "$(uname -m)" != "arm64" ]; then
  echo "error: PadCoach releases are built for macOS on Apple silicon" >&2
  exit 1
fi

if [ "$version" = "latest" ]; then
  base="https://github.com/$repo/releases/latest/download"
else
  base="https://github.com/$repo/releases/download/v${version#v}"
fi

tmp="$(mktemp -d)"
staged=""
# However the script ends, an app that was moved aside but not replaced goes back.
cleanup() {
  if [ -n "$staged" ] && [ -e "$staged/previous.app" ] && [ ! -e "$app" ]; then
    mv "$staged/previous.app" "$app" || {
      echo "error: the previous app is kept at $staged/previous.app" >&2
      staged=""
    }
  fi
  rm -rf "$tmp"
  if [ -n "$staged" ]; then rm -rf "$staged"; fi
}
trap cleanup EXIT
trap 'exit 1' INT TERM

echo "Downloading $asset ($version)"
curl -fsSL -o "$tmp/$asset" "$base/$asset"
curl -fsSL -o "$tmp/checksums.txt" "$base/checksums.txt"
(cd "$tmp" && grep " $asset\$" checksums.txt | shasum -a 256 -c - >/dev/null) || {
  echo "error: checksum mismatch for $asset" >&2
  exit 1
}
tar -xzf "$tmp/$asset" -C "$tmp"

mkdir -p "$app_dir" "$bin_dir"
# Absolute paths keep the command link working from any folder.
app_dir="$(cd "$app_dir" && pwd)"
bin_dir="$(cd "$bin_dir" && pwd)"
app="$app_dir/PadCoach.app"

# Copy next to the target and check it runs, so the installed app is replaced only by a working one.
staged="$app_dir/.PadCoach.install.$$"
mkdir "$staged"
mv "$tmp/PadCoach.app" "$staged/PadCoach.app"
installed="$("$staged/PadCoach.app/Contents/MacOS/padcoach" --version)" || {
  echo "error: the downloaded PadCoach does not run on this Mac" >&2
  exit 1
}
if [ -e "$app" ]; then
  mv "$app" "$staged/previous.app"
fi
mv "$staged/PadCoach.app" "$app" || {
  echo "error: cannot install to $app" >&2
  exit 1
}
ln -sf "$app/Contents/MacOS/padcoach" "$bin_dir/padcoach"

echo "Installed $installed to $app"
echo "Command: $bin_dir/padcoach (restart a running PadCoach to use the new version)"
case ":$PATH:" in
  *":$bin_dir:"*) ;;
  *) echo "Add $bin_dir to your PATH to run padcoach by name." ;;
esac
