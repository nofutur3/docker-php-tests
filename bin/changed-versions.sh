#!/usr/bin/env bash
# Print a JSON array of PHP versions whose image is affected by the changes
# between two commits. Usage: bin/changed-versions.sh <from> [to]
set -euo pipefail
cd "$(dirname "$0")/.."

from=$1
to=${2:-HEAD}

# New branch (all-zero SHA) or rewritten history: fall back to the last commit
git cat-file -e "${from}^{commit}" 2>/dev/null || from="${to}^"

changed=$(git diff --name-only "$from" "$to")
{
    # Shared files affect every current version
    if grep -qE '^(Dockerfile|\.dockerignore|versions|tests/.*|bin/(build|test)\.sh)$' <<< "$changed"; then
        cat versions
    fi
    # Older versions have their own directories; skip removed ones
    sed -nE 's#^(base-)?([0-9]+\.[0-9]+)/.*#\2#p' <<< "$changed" | sort -u | while read -r version; do
        if [[ -f $version/Dockerfile ]]; then echo "$version"; fi
    done
} | sort -uV | jq -Rnc '[inputs]'
