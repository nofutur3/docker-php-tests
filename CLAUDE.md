# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

Dockerfiles for `nofutur3/php-tests`, slim and fast Alpine PHP images for CI pipelines (Symfony, Laravel, Nette). XDebug is deliberately not included. Tags are PHP versions.

## Commands

```sh
bin/build.sh 8.5                  # build locally, never pushes
bin/build.sh 8.5 --network=host   # extra arguments go to docker build
bin/test.sh 8.5                   # functional tests of the built image (current versions only)
bin/changed-versions.sh HEAD^     # what CI would build
```

## Architecture

- Versions listed in `versions` are built from the root `Dockerfile` with `PHP_VERSION` as build argument. Add a version by adding a line there and updating `README.md`.
- Older versions (7.1–8.1) keep separate copies: `base-X.Y/Dockerfile` for tooling, then `X.Y/Dockerfile` for extensions, built on the local base image.
- CI: `.github/workflows/images.yml` finds the affected versions (all current ones when a shared file changes) and calls `image.yml` for each. That builds and tests on native amd64 and arm64 runners (older versions: amd64 only), pushes them untagged (by digest), and joins them into `X.Y` once every architecture passed. Only `master` pushes; pull requests never do.

## Tests

A successful build proves little: missing runtime libraries or locale data only show up when used. `tests/php.php` calls into every extension (databases against real MariaDB and PostgreSQL containers) and `tests/tools.sh` uses every bundled tool. Add a functional test with every new extension or tool.

## Non-obvious details

- Build dependencies must be removed in the layer that installs them. Runtime libraries of extensions are detected with `scanelf`, not listed.
- `icu-data-full` is needed, otherwise `intl` silently falls back to English.
- `mbstring` is compiled into the official 8.2–8.5 images but not 8.6, which is also thread safe (ZTS) unlike the others.
- Phive comes from GitHub releases because phar.io is not always reachable.
- Older versions compile GNU libiconv and preload it with `LD_PRELOAD`; the current images use the one the official PHP images are built with.
