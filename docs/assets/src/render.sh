#!/bin/sh
# Renders the catalog images with headless Chrome (macOS). Run from anywhere:
#   sh docs/assets/src/render.sh
# banner.png  1200x600 (2:1, the catalog card and page hero), saved at 2x
# logo.png    512x512, the AIR mark on black, saved at 2x
# screenshots 1280x800, saved at 2x
set -eu
src=$(cd "$(dirname "$0")" && pwd)
assets=$(dirname "$src")
shots=$(dirname "$assets")/screenshots
chrome="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"

shot() { # shot <width> <height> <input> <output.png>
  "$chrome" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=2 \
    --default-background-color=000000ff --window-size="$1,$2" --screenshot="$4" "file://$3" >/dev/null 2>&1
  echo "$4"
}

mkdir -p "$shots"
shot 1200 600 "$assets/banner.svg" "$assets/banner.png"
shot 512 512 "$src/logo.html" "$assets/logo.png"
for page in 01-what-you-can-ask 02-your-approval 03-connect 04-validate; do
  shot 1280 800 "$src/$page.html" "$shots/$page.png"
done
