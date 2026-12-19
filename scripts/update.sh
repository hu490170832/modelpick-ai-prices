#!/usr/bin/env bash
# Pull the public JSON files from modelpick.dev and replace the copies in this repo
# only when their content changed. Timestamps that move on every 6-hourly check
# (updatedAt, checkedAt) are ignored when comparing, so the git history only records
# real changes: a price, a model, a plan or a spec.
#
# Usage: scripts/update.sh            (run from the repository root)
# Env:   MODELPICK_ORIGIN             defaults to https://modelpick.dev
set -euo pipefail

ORIGIN="${MODELPICK_ORIGIN:-https://modelpick.dev}"
UA="modelpick-ai-prices-sync (+https://github.com/hu490170832/modelpick-ai-prices)"
FILES=(prices coding-plans media-prices)
# A sudden drop in entries means the site published something broken; stop instead of committing it.
MIN_KEEP_PERCENT=80

# The array that holds the entries of each file
list_key() {
  case "$1" in
    coding-plans) echo plans ;;
    *) echo models ;;
  esac
}

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

normalize() {
  jq -S 'walk(if type == "object" then del(.updatedAt, .checkedAt) else . end)' "$1"
}

changed=()
for name in "${FILES[@]}"; do
  url="$ORIGIN/data/$name.json"
  new="$tmp/$name.json"
  curl -fsS --retry 3 --retry-delay 10 --max-time 60 -A "$UA" "$url" -o "$new"

  key="$(list_key "$name")"
  if ! jq -e --arg key "$key" '.license.name == "CC BY 4.0" and (.[$key] | type == "array" and length > 0)' "$new" > /dev/null; then
    echo "::error::$url is not the expected JSON (license or .$key missing)" >&2
    exit 1
  fi

  old="$name.json"
  if [[ -f "$old" ]]; then
    before="$(jq --arg key "$key" '.[$key] | length' "$old")"
    after="$(jq --arg key "$key" '.[$key] | length' "$new")"
    if (( after * 100 < before * MIN_KEEP_PERCENT )); then
      echo "::error::$name.json would shrink from $before to $after entries; not updating" >&2
      exit 1
    fi
    if [[ "$(normalize "$old")" == "$(normalize "$new")" ]]; then
      echo "$name.json: no content change"
      continue
    fi
  fi

  # Pretty-print so diffs show one line per changed field (key order is the site's, which is stable)
  jq --indent 2 . "$new" > "$old"
  changed+=("$name.json")
  echo "$name.json: updated"
done

if (( ${#changed[@]} > 0 )); then
  echo "changed=${changed[*]}"
  if [[ -n "${GITHUB_OUTPUT:-}" ]]; then
    echo "changed=${changed[*]}" >> "$GITHUB_OUTPUT"
    echo "content_date=$(jq -r '.contentUpdatedAt // empty' prices.json)" >> "$GITHUB_OUTPUT"
  fi
fi
