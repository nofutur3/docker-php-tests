#!/usr/bin/env bash
# Run the functional tests against a locally built image.
# Usage: bin/test.sh <version>      (needs internet access)
set -euo pipefail
cd "$(dirname "$0")/.."

version=${1:?usage: bin/test.sh <version>}
image=nofutur3/php-tests:$version
id=php-tests-$$

cleanup() {
    docker rm -fv "$id-mysql" "$id-pgsql" >/dev/null 2>&1 || true
    docker network rm "$id" >/dev/null 2>&1 || true
}
trap cleanup EXIT

docker network create "$id" >/dev/null
docker run -d --name "$id-mysql" --network "$id" -e MARIADB_ROOT_PASSWORD=test -e MARIADB_DATABASE=test mariadb:lts >/dev/null
docker run -d --name "$id-pgsql" --network "$id" -e POSTGRES_PASSWORD=test postgres:alpine >/dev/null

echo "== PHP $version"
docker run --rm --network "$id" -v "$PWD/tests:/tests:ro" \
    -e PHP_EXPECTED="$version" -e MYSQL_HOST="$id-mysql" -e PGSQL_HOST="$id-pgsql" \
    "$image" php -d display_errors=stderr /tests/php.php

echo "== Tools"
docker run --rm -v "$PWD/tests:/tests:ro" "$image" sh /tests/tools.sh
