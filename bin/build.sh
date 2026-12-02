#!/usr/bin/env bash
# Build nofutur3/php-tests:<version> locally. Extra arguments go to docker build.
# Usage: bin/build.sh <version> [docker build args...]
set -euo pipefail
cd "$(dirname "$0")/.."

version=${1:?usage: bin/build.sh <version> [docker build args...]}
shift

if ! grep -qxF "$version" versions; then
    echo "Unknown version: $version" >&2
    exit 1
fi

docker build --pull --build-arg PHP_VERSION="$version" -t "nofutur3/php-tests:$version" "$@" .
