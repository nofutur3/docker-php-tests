# PHP docker image for CI

This is a docker image for testing PHP apps, it's designed to be used in CI (e.g. Bitbucket pipeline). Composer is included, and so is Node with npm and Yarn (because you may want to build assets).

This image is meant to be as slim as possible. And fast. Because you don't want to waste time in your pipelines.

Works well with Symfony, Laravel and Nette. Other frameworks should work too.

**XDebug is not included**, this image is not designed for debugging PHP apps.

## Versions (tags)

| Tag             | PHP security support |
|-----------------|----------------------|
| `8.2`           | until 31 Dec 2026    |
| `8.3`           | until 31 Dec 2027    |
| `8.4`           | until 31 Dec 2028    |
| `8.5`           | until 31 Dec 2029    |
| `8.6`, `latest` | until 31 Dec 2030    |

All tags are available for `amd64` and `arm64`. Older tags on Docker Hub are no longer maintained.

## Tools

- Composer 2
- Node (LTS) with npm and Yarn 1
- Phive
- git, OpenSSH client, GnuPG, patch, aria2

## Extensions

In addition to the extensions bundled with the official PHP images:

`bcmath`, `calendar`, `gd` (PNG, JPEG, WebP, FreeType), `intl` (all locales), `mbstring`, `pdo_mysql`, `pdo_pgsql`, `soap`, `sockets`, `sysvsem`, `zip`

`iconv` uses GNU libiconv, with extra encodings.

## Building

```sh
bin/build.sh 8.5
bin/test.sh 8.5
```

All versions share one `Dockerfile`; to add a version, add it to the `versions` file. Changes on `master` are built, tested and pushed to Docker Hub by GitHub Actions. The highest version is also published as `latest`.
