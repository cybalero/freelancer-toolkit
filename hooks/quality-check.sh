#!/usr/bin/env bash
# PostToolUse quality check for content files written by Write or Edit.
# Reads the hook payload (JSON) from stdin, locates the touched file, and
# emits warnings for low word counts or common placeholder text.
#
# Exit codes:
#   0 — silent success or non-blocking warnings printed to stderr
#   2 — same as 0 here; we never want to block the tool call

set -u

# --- Read the hook payload from stdin ------------------------------------------------
payload="$(cat || true)"

# Helper: pull a string field out of the JSON payload. Prefers jq when available,
# falls back to a small Python one-liner, then to grep as a last resort.
extract_field() {
  local field="$1"
  if command -v jq >/dev/null 2>&1; then
    printf '%s' "$payload" | jq -r --arg f "$field" '.tool_input[$f] // empty' 2>/dev/null
  elif command -v python3 >/dev/null 2>&1; then
    printf '%s' "$payload" | python3 -c "
import json, sys
try:
    data = json.load(sys.stdin)
except Exception:
    sys.exit(0)
val = (data.get('tool_input') or {}).get('$field') or ''
sys.stdout.write(str(val))
" 2>/dev/null
  else
    printf '%s' "$payload" \
      | grep -oE "\"$field\"[[:space:]]*:[[:space:]]*\"[^\"]*\"" \
      | head -n1 \
      | sed -E "s/.*\"$field\"[[:space:]]*:[[:space:]]*\"([^\"]*)\".*/\1/"
  fi
}

file_path="$(extract_field file_path)"

# Nothing to check if we cannot identify the file.
if [ -z "${file_path:-}" ]; then
  exit 0
fi

# --- File-type filter ----------------------------------------------------------------
ext="${file_path##*.}"
ext="$(printf '%s' "$ext" | tr '[:upper:]' '[:lower:]')"

case "$ext" in
  md|txt|html) ;;
  *) exit 0 ;;
esac

# Only inspect files that actually exist on disk after the tool call.
if [ ! -f "$file_path" ]; then
  exit 0
fi

warnings=()

# --- Word count ----------------------------------------------------------------------
word_count=$(wc -w < "$file_path" 2>/dev/null | tr -d ' ')
word_count=${word_count:-0}

if [ "$word_count" -lt 200 ]; then
  warnings+=("Low word count: $word_count words (recommended minimum: 200).")
fi

# --- Placeholder text ----------------------------------------------------------------
if grep -qiE 'lorem[[:space:]]+ipsum' "$file_path" 2>/dev/null; then
  warnings+=("Placeholder copy detected: \"lorem ipsum\" is still present.")
fi

# Match TODO as a standalone token (any case) so we don't false-positive on words
# like "todoist" or "stodos".
if grep -qE '(^|[^[:alnum:]_])[Tt][Oo][Dd][Oo]([^[:alnum:]_]|$)' "$file_path" 2>/dev/null; then
  warnings+=("Unresolved \"TODO\" marker found.")
fi

# --- Report --------------------------------------------------------------------------
if [ "${#warnings[@]}" -gt 0 ]; then
  {
    echo "[quality-check] $file_path"
    for w in "${warnings[@]}"; do
      echo "  - $w"
    done
  } >&2
fi

exit 0
