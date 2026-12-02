#!/usr/bin/env bash
# Build nofutur3/php-tests:<version> locally. Extra arguments go to docker build.
# Usage: bin/build.sh <version> [docker build args...]
set -euo pipefail
cd "$(dirname "$0")/.."

version=${1:?usage: bin/build.sh <version> [docker build args...]}
shift
image=nofutur3/php-tests

if grep -qxF "$version" versions; then
    docker build --pull --build-arg PHP_VERSION="$version" -t "$image:$version" "$@" .
elif [[ -f $version/Dockerfile ]]; then
    # Older versions: separate base image, which must be the one built here
    docker build --pull -t "$image:base-$version" -f "base-$version/Dockerfile" "$@" .
    docker build -t "$image:$version" -f "$version/Dockerfile" "$@" .
else
    echo "Unknown version: $version" >&2
    exit 1
fi
