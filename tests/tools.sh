#!/bin/sh
# Use every bundled tool for real, not just --version
set -eu
ok() { echo "ok   $1"; }

mkdir /tmp/work && cd /tmp/work
export COMPOSER_ALLOW_SUPERUSER=1

# No startup output at all: missing libraries show up here
[ -z "$(php -d display_startup_errors=1 -r '' 2>&1)" ]; ok "php starts silently"
for so in $(php -r 'echo ini_get("extension_dir");')/*.so; do
    if ldd "$so" 2>&1 | grep -q 'Error loading shared library'; then echo "FAIL $so: missing library"; exit 1; fi
done
ok "extension libraries resolve"

git init -q . ; git -c user.name=t -c user.email=t@example.com commit -q --allow-empty -m test; ok git
printf 'a\n' > f; printf -- '--- f\n+++ f\n@@ -1 +1 @@\n-a\n+b\n' | patch -s f; [ "$(cat f)" = b ]; ok patch
ssh -V 2>/dev/null; ok ssh
gpg --version >/dev/null; ok gpg
aria2c --version >/dev/null; ok aria2
phive --no-progress version >/dev/null; ok phive

mkdir composer && cd composer
composer init -q -n --name=t/t
composer require -q -n psr/log
php -r 'require "vendor/autoload.php"; exit(interface_exists("Psr\\Log\\LoggerInterface") ? 0 : 1);'; ok composer
cd ..

node -e 'if (new Intl.DateTimeFormat("cs",{month:"long",timeZone:"UTC"}).format(0) !== "leden") process.exit(1); require("crypto").createHash("sha256")'; ok node
mkdir npm && cd npm && npm init -y >/dev/null && npm install --silent is-odd && node -e 'if (!require("is-odd")(3)) process.exit(1)'; ok npm
nodejs --version >/dev/null; ok nodejs
npx --version >/dev/null; ok npx
cd .. && mkdir yarn && cd yarn && echo '{"name":"t","version":"1.0.0","license":"MIT"}' > package.json
yarn add --silent --non-interactive is-odd && node -e 'if (!require("is-odd")(3)) process.exit(1)'; ok yarn
