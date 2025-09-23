#!/bin/sh

set -ex

exec "$@" "${STPADSERVER_ADDRESS}" "${STPADSERVER_PORT}"
