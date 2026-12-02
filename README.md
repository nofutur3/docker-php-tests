# PHP docker image for CI

This is a docker image for testing PHP apps, it's designed to be used in CI (e.g. Bitbucket pipeline). Composer is included, and so is Node with npm and Yarn (because you may want to build assets).

This image is meant to be as slim as possible. And fast. Because you don't want to waste time in your pipelines.

Works well with Symfony, Laravel and Nette. Other frameworks should work too.

**XDebug is not included**, this image is not designed for debugging PHP apps.

## Versions (tags)

| Tag   | PHP security support                |
|-------|-------------------------------------|
| `7.1` | ended 1 Dec 2019, **deprecated**    |
| `7.2` | ended 30 Nov 2020, **deprecated**   |
| `7.3` | ended 6 Dec 2021, **deprecated**    |
| `7.4` | ended 28 Nov 2022, **deprecated**   |
| `8.0` | ended 26 Nov 2023, **deprecated**   |
| `8.1` | ended 31 Dec 2025, **deprecated**   |
| `8.2` | until 31 Dec 2026                   |
| `8.3` | until 31 Dec 2027                   |
| `8.4` | until 31 Dec 2028                   |
| `8.5` | until 31 Dec 2029                   |
| `8.6` | until 31 Dec 2030                   |

## Tools

| Tag         | Node             | npm              | Composer                  | Phive |
|-------------|------------------|------------------|---------------------------|-------|
| `7.1`–`7.3` | 10.13.0          | 7.11.2           | latest, with prestissimo  | no    |
| `7.4`–`8.0` | 10.13.0          | 7.11.2           | latest                    | no    |
| `8.1`       | 14.18.2          | 7.11.2           | latest, v1 as `composer1` | no    |
| `8.2`       | 14.18.2          | 7.11.2           | latest                    | yes   |
| `8.3`       | LTS              | bundled with Node | 2.7                      | yes   |
| `8.4`–`8.6` | LTS              | bundled with Node | 2.8                      | yes   |

"latest" and "LTS" mean the version current when the image was built.

Yarn is included in all versions.

## Extensions

In addition to the extensions bundled with the official PHP images:

- All versions: `bcmath`, `gd`, `intl`, `mbstring`, `pdo`, `pdo_mysql`, `soap`, `zip`
- `sockets`: `7.3` and newer
- `sysvsem`: `7.4` and newer
- `calendar`: `8.1` and newer
- `pdo_pgsql`: `8.6` and newer
- `amqp`: `7.3` and `7.4` only

GNU libiconv with extra encodings is included instead of Alpine's default iconv.

## Building

Run from the repository root:

```sh
docker build -t nofutur3/php-tests:base-8.5 -f base-8.5/Dockerfile .
docker build -t nofutur3/php-tests:8.5 -f 8.5/Dockerfile .
```

`bin/build.sh 8.5` runs both builds and **pushes** the final image to Docker Hub.
