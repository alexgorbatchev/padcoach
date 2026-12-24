#!/usr/bin/env bash
# Renders named HUD scenes without a desktop session, for `refresh.mjs`.
# Usage: scenes.sh capture <directory> <scene>... [--manifest]
# Needs macOS. Elsewhere, set GLOSSARY_MAC to the SSH host of a Mac: the working tree is copied to
# ~/.cache/padcoach-glossary there and rendered, and the pictures are copied back.
set -euo pipefail
[[ ${1:-} == capture && $# -ge 3 ]] || { sed -n 2,5p "$0" >&2; exit 2; }
mkdir -p "$2"
output=$(cd "$2" && pwd)
shift 2
names=()
for name in "$@"; do
  [[ $name == --manifest ]] || names+=("$name")
done
cd "$(dirname "$0")/.."

if [[ $(uname) != Darwin ]]; then
  mac=${GLOSSARY_MAC:?the HUD renders on macOS only. Set GLOSSARY_MAC to the SSH host of a Mac}
  copy=.cache/padcoach-glossary
  rendered=$copy/.state/scenes
  ssh "$mac" "mkdir -p $copy && rm -rf $rendered && mkdir -p $rendered/frames"
  rsync -a --delete --exclude .git --exclude .build --exclude .state --exclude .cache --exclude .tmp ./ "$mac:$copy/"
  frames=${GLOSSARY_FRAMES:+"GLOSSARY_FRAMES=\$HOME/$rendered/frames"}
  ssh "$mac" "env $frames GLOSSARY_FPS=${GLOSSARY_FPS:-20} $copy/glossary/scenes.sh capture $rendered ${names[*]}" >&2
  rsync -a --exclude frames "$mac:$rendered/" "$output/"
  if [[ -n ${GLOSSARY_FRAMES:-} ]]; then
    mkdir -p "$GLOSSARY_FRAMES"
    rsync -a "$mac:$rendered/frames/" "$GLOSSARY_FRAMES/"
  fi
  # The manifest names files on the Mac.
  node -e '
    const fs = require("fs"), path = require("path"), [file] = process.argv.slice(1);
    const pictures = JSON.parse(fs.readFileSync(file, "utf8"));
    for (const picture of pictures) picture.path = path.join(path.dirname(file), path.basename(picture.path));
    fs.writeFileSync(file, JSON.stringify(pictures));
  ' "$output/manifest.json"
  exit
fi

PADCOACH_SCENES_DIR=$output PADCOACH_SCENES=$(IFS=,; echo "${names[*]}") \
  swift test --filter testRenderGlossaryScenesWhenRequested >&2
