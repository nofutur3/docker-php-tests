#!/usr/bin/env bash

PHP_VERSION=${1:-8.4}

docker build -t nofutur3/php-tests:base-${PHP_VERSION} -f ./base-${PHP_VERSION}/Dockerfile .
docker build -t nofutur3/php-tests:${PHP_VERSION} -f ./${PHP_VERSION}/Dockerfile .
docker push nofutur3/php-tests:${PHP_VERSION}