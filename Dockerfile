# Shared by every version listed in the versions file
ARG PHP_VERSION

# --> verified phive
FROM alpine:3 AS phive
ARG PHIVE_VERSION=0.16.0
RUN apk add --no-cache gnupg \
    && url=https://github.com/phar-io/phive/releases/download/${PHIVE_VERSION}/phive-${PHIVE_VERSION}.phar \
    && wget -q -O phive.phar "$url" \
    && wget -q -O phive.phar.asc "$url.asc" \
    && gpg --batch --keyserver hkps://keys.openpgp.org --recv-keys 0x6AF725270AB81E04D79442549D8A98B29B2D5D79 \
    && gpg --batch --verify phive.phar.asc phive.phar \
    && chmod 755 phive.phar

# --> node, npm and yarn, collected with their symlinks
FROM node:lts-alpine AS node
RUN npm install -g yarn@1 \
    && mkdir -p /out/bin /out/lib \
    && cd /usr/local \
    && cp -a bin/node bin/npm bin/npx bin/yarn bin/yarnpkg /out/bin/ \
    && ln -s node /out/bin/nodejs \
    && cp -a lib/node_modules /out/lib/

FROM php:${PHP_VERSION}-alpine

LABEL org.opencontainers.image.authors="jakub@vyvazil.cz"
LABEL org.opencontainers.image.source="https://github.com/nofutur3/docker-php-tests"

# --> tools, and libraries node needs
RUN apk upgrade --no-cache \
    && apk add --no-cache aria2 git gnupg openssh-client patch libatomic libstdc++

# --> extensions
#     - build dependencies must be removed in the same layer, or they stay in the image
#     - runtime libraries are read from the compiled extensions
#     - mbstring is compiled into some official images and missing in others
#     - without icu-data-full intl knows only English
RUN set -eux \
    && apk add --no-cache icu-data-full \
    && apk add --no-cache --virtual .deps $PHPIZE_DEPS scanelf \
        freetype-dev libjpeg-turbo-dev libpng-dev libwebp-dev \
        icu-dev libpq-dev libxml2-dev libzip-dev linux-headers oniguruma-dev \
    && docker-php-ext-configure gd --with-freetype --with-jpeg --with-webp \
    && docker-php-ext-install -j"$(nproc)" \
        bcmath calendar gd intl pdo_mysql pdo_pgsql soap sockets sysvsem zip \
        $(php -m | grep -qx mbstring || echo mbstring) \
    && apk add --no-cache --virtual .ext-libs $( \
        scanelf --needed --nobanner --recursive --format '%n#p' "$(php-config --extension-dir)" \
            | tr ',' '\n' | sort -u | sed 's/^/so:/' \
    ) \
    && apk del --no-cache .deps

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer
COPY --from=phive /phive.phar /usr/local/bin/phive
COPY --from=node /out/ /usr/local/
