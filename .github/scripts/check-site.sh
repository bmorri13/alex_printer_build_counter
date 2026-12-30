#!/usr/bin/env bash
# Opens the running site and checks that it works, not only that it answers:
#   .github/scripts/check-site.sh http://127.0.0.1:3000
# CHROME names the browser (google-chrome on GitHub's runners).
set -euo pipefail

site="${1:?usage: check-site.sh http://127.0.0.1:3000}"
chrome="${CHROME:-google-chrome}"
fail() { echo "::error::$1"; exit 1; }
# Status and content type of an address.
kind() { curl -sS -o /dev/null -w '%{http_code} %{content_type}' "$site$1"; }

html=$(curl -fsS --retry 30 --retry-delay 1 --retry-all-errors "$site/")
grep -q "Days Since Alex Has Not Built His Printer" <<< "$html" || fail "the heading is missing"

# Every stylesheet and script the page links.
assets=$(grep -oE '/_next/static/[^"\\? ]+\.(css|js)' <<< "$html" | sort -u)
grep -q '\.css$' <<< "$assets" || fail "the page links no stylesheet"
grep -q '\.js$' <<< "$assets" || fail "the page links no script"
while read -r asset; do
  [[ "$(kind "$asset")" == "200 "* ]] || fail "$asset does not load"
done <<< "$assets"

# The photos go through Next.js's image service, which needs sharp in the image.
for photo in printer_boxes prusa_mk3s; do
  answer=$(kind "/_next/image?url=%2Fimages%2F$photo.jpg&w=640&q=75")
  [[ "$answer" == "200 image/"* ]] || fail "the photo $photo answered $answer"
done

# The scroll animation asks for these by number (TOTAL_FRAMES in ScrollAnimation.tsx).
for frame in $(seq -f '%04g' 1 76); do
  [[ "$(kind "/frames/frame-$frame.jpg")" == "200 image/jpeg" ]] || fail "animation frame $frame does not load"
done

# The counter and the animation exist only once the page's own code has run.
page=$(timeout 60 "$chrome" --headless --no-sandbox --disable-gpu \
  --virtual-time-budget=8000 --dump-dom "$site/" 2> /dev/null) || fail "the browser could not open the page"
counter=$(grep -oE '[0-9]+d [0-9]+h [0-9]+m [0-9]+s' <<< "$page" | head -1) || fail "the counter does not run"
grep -q '<canvas' <<< "$page" || fail "the scroll animation is missing"

echo "The site works: the counter says $counter, $(wc -l <<< "$assets") stylesheets and scripts, 2 photos, 76 frames."
