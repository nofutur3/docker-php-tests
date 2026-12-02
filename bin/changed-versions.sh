#!/usr/bin/env bash
# Print a JSON array of PHP versions whose X.Y/ or base-X.Y/ directory
# differs between two commits. Usage: changed-versions.sh <from> [to]
set -euo pipefail

from=$1
to=${2:-HEAD}

# New branch (all-zero SHA) or rewritten history: fall back to the last commit
if ! git cat-file -e "${from}^{commit}" 2>/dev/null; then
    from="${to}^"
fi

changed=$(git diff --name-only "$from" "$to")
sep=""
printf '['
while read -r version; do
    # Skip removed versions
    if [[ -n $version && -f $version/Dockerfile && -f base-$version/Dockerfile ]]; then
        printf '%s"%s"' "$sep" "$version"
        sep=","
    fi
done < <(sed -nE 's#^(base-)?([0-9]+\.[0-9]+)/.*#\2#p' <<< "$changed" | sort -uV)
printf ']\n'
