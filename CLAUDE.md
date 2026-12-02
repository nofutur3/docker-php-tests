# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

Dockerfiles for `nofutur3/php-tests`, slim and fast Alpine PHP images for CI pipelines (Symfony, Laravel, Nette). XDebug is deliberately not included. Tags are PHP versions. There is no application code, test suite or linter.

## Commands

Run from the repository root.

```sh
# Build only (base first, then final)
docker build -t nofutur3/php-tests:base-8.5 -f base-8.5/Dockerfile .
docker build -t nofutur3/php-tests:8.5 -f 8.5/Dockerfile .

# Check the result
docker run --rm nofutur3/php-tests:8.5 php -m

# Build AND push the final tag to Docker Hub (defaults to 8.4)
./bin/build.sh 8.5
```

`bin/build.sh` has no `set -e`, so a failed build does not stop the push. It pushes only the final tag, not `base-*`.

CI (`.github/workflows/images.yml`) uses `bin/changed-versions.sh` to find changed versions, builds base and final, and pushes the final tag from `master`; pull requests only build.

## Architecture

Each PHP version has two layers:

- `base-X.Y/Dockerfile` (`FROM php:X.Y-alpine`): tooling such as git, Composer and Node/npm; newer versions also have Phive. In 8.4 and 8.5, Composer and Node are copied from the `composer:2.8` and `node:lts-alpine` images.
- `X.Y/Dockerfile` (`FROM nofutur3/php-tests:base-X.Y`): PHP extensions and their build dependencies. If the base is not built locally, Docker looks for it on Docker Hub, so rebuild the base after changing it.

Versions are independent copies with no templating; a change for several versions must be made in each file. The root `Dockerfile` is a legacy PHP 7 image on `alpine:edge`, unrelated to this layering.

To add a version, copy the newest `base-X.Y/` and `X.Y/` pair, update both `FROM` lines, and update the tables in `README.md`.

## Non-obvious details

- GNU libiconv is compiled from source and preloaded with `LD_PRELOAD=/usr/lib/preloadable_libiconv.so` for extra encodings (workaround for Alpine's iconv). 8.2 and newer use libiconv 1.19 (1.15 does not compile with the GCC in Alpine 3.24), the others 1.15; the version appears in the URL, tar path and `WORKDIR`. Download from `ftp.gnu.org`; the `ftp.wrz.de` mirror was replaced.
- In the final images, build dependencies go in the `.deps` / `.iconv-deps` virtual packages and are removed at the end. Runtime libraries must be installed separately (e.g. `icu-libs`, `libzip`) or extensions will fail to load.
- In 8.3 and newer, Yarn needs `npm install -g --force yarn` in the base image: the `/usr/local/bin/yarn` link copied from the Node image points to `/opt`, which is not copied. Node also needs `libatomic`.
