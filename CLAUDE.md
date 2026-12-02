# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

Dockerfile for `nofutur3/php-tests`, slim and fast Alpine PHP images for CI pipelines (Symfony, Laravel, Nette). XDebug is deliberately not included. Tags are PHP versions.

## Commands

```sh
bin/build.sh 8.5                  # build locally, never pushes
bin/build.sh 8.5 --network=host   # extra arguments go to docker build
bin/test.sh 8.5                   # functional tests of the built image
```

## Architecture

- Every version in `versions` is built from the one `Dockerfile`, with `PHP_VERSION` as build argument. To add or remove a version, edit `versions` and `README.md`. The highest version also becomes `latest`.
- CI: `.github/workflows/images.yml` calls `image.yml` for every version. That builds and tests on native amd64 and arm64 runners, pushes both untagged (by digest), and joins them into the `X.Y` tag once both passed. Only `master` pushes; pull requests never do.

## Tests

A successful build proves little: missing runtime libraries or locale data only show up when used. `tests/php.php` calls into every extension (databases against real MariaDB and PostgreSQL containers) and `tests/tools.sh` uses every bundled tool. Add a functional test with every new extension or tool.

## Non-obvious details

- Build dependencies must be removed in the layer that installs them. Runtime libraries of extensions are detected with `scanelf`, not listed.
- `icu-data-full` is needed, otherwise `intl` silently falls back to English.
- `mbstring` is compiled into the official 8.2–8.5 images but not 8.6, which is also thread safe (ZTS) unlike the others.
- Phive comes from GitHub releases because phar.io is not always reachable.
