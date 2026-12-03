#!/bin/bash
# Prints the Flatpak IDs (one per line) for a variant, e.g. "shadowos-gnome-steam-beta".
# Single source of truth for both the image recipes (generate-recipe.sh) and the ISOs (build-iso.yml).
#
# files/flatpaks/ holds one list per file (one ID per line, # for comments):
#   app, runtime        always included
#   <a>[,<b>...]        included when the variant name has one of them as a dash-separated word
#                       (e.g. "kde" matches shadowos-kde-steam, "lite" matches shadowos-lite-nvidia)
#   -<a>[,<b>...]       same match, but the IDs are excluded from the result
set -euo pipefail

NAME="${1:?usage: flatpak-list.sh <variant-name>}"
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../flatpaks" && pwd)"
IFS='-' read -ra WORDS <<<"$NAME"

matches() {
    local token word
    IFS=',' read -ra tokens <<<"$1"
    for token in "${tokens[@]}"; do
        for word in "${WORDS[@]}"; do
            [ "$word" = "$token" ] && return 0
        done
    done
    return 1
}

ids() { tr -d '\r' <"$1" | sed 's/#.*//' | awk 'NF {print $1}'; }

INCLUDE=$(mktemp)
EXCLUDE=$(mktemp)
trap 'rm -f "$INCLUDE" "$EXCLUDE"' EXIT

for file in "$DIR"/*; do
    [ -f "$file" ] || continue
    base=$(basename "$file")
    case "$base" in
    app | runtime) ids "$file" >>"$INCLUDE" ;;
    -*) matches "${base#-}" && ids "$file" >>"$EXCLUDE" || true ;;
    *) matches "$base" && ids "$file" >>"$INCLUDE" || true ;;
    esac
done

awk '!seen[$0]++' "$INCLUDE" | grep -vxFf "$EXCLUDE" || true
